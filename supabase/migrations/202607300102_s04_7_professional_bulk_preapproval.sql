create table public.professional_preapprovals (
  id uuid primary key default gen_random_uuid(),
  invitation_id uuid not null unique references public.person_invitations(id) on delete cascade,
  email text not null,
  profile_type text not null check (profile_type in ('MENTOR', 'NHA_DAU_TU')),
  profile_data jsonb not null,
  status text not null default 'PREAPPROVED' check (status in ('PREAPPROVED', 'ACTIVATED', 'REVOKED', 'SUPERSEDED')),
  expires_at timestamptz not null,
  created_by uuid not null references public.accounts(id),
  created_at timestamptz not null default clock_timestamp(),
  activated_at timestamptz
);

alter table public.professional_preapprovals enable row level security;
alter table public.professional_preapprovals force row level security;
revoke all on public.professional_preapprovals from anon, authenticated, service_role;

alter table public.professional_onboarding_sessions
  add column preapproval_id uuid references public.professional_preapprovals(id);

create or replace function public.create_professional_preapproval_invitation(
  p_admin_token_hash text,
  p_email text,
  p_profile_type text,
  p_profile_data jsonb,
  p_invitation_token_hash text
)
returns jsonb
language plpgsql
security definer
set search_path=public, pg_temp
as $$
declare
  v_actor record;
  v_invitation_id uuid;
  v_preapproval_id uuid;
  v_email text := lower(trim(p_email));
begin
  select * into v_actor from public.admin_config_actor(p_admin_token_hash);
  if v_actor.account_id is null
    or v_email !~ '^[^@[:space:]]+@[^@[:space:]]+[.][^@[:space:]]+$'
    or p_profile_type not in ('MENTOR', 'NHA_DAU_TU')
    or p_invitation_token_hash !~ '^[a-f0-9]{64}$'
    or coalesce(length(trim(p_profile_data->>'display_name')), 0) < 2
    or coalesce(length(trim(p_profile_data->>'bio')), 0) < 20
    or coalesce(length(trim(p_profile_data->>'interests')), 0) < 2
    or coalesce(p_profile_data->>'evidence_url', '') !~ '^https?://'
  then
    return jsonb_build_object('outcome', 'FORBIDDEN');
  end if;

  if exists (
    select 1
    from public.professional_profiles p
    join public.accounts a on a.id = p.account_id
    where a.email = v_email
      and p.profile_type = p_profile_type
      and p.profile_status = 'ACTIVE'
  ) then
    return jsonb_build_object('outcome', 'ACTIVE_COLLISION');
  end if;

  if exists (
    select 1 from public.professional_preapprovals
    where email = v_email
      and profile_type = p_profile_type
      and status = 'PREAPPROVED'
      and expires_at > clock_timestamp()
  ) then
    return jsonb_build_object('outcome', 'PREAPPROVAL_EXISTS');
  end if;

  insert into public.person_invitations(
    email, target_kind, token_hash, expires_at, created_by
  ) values (
    v_email, p_profile_type, p_invitation_token_hash,
    clock_timestamp() + interval '7 days', v_actor.account_id
  ) returning id into v_invitation_id;

  insert into public.professional_preapprovals(
    invitation_id, email, profile_type, profile_data, expires_at, created_by
  ) values (
    v_invitation_id, v_email, p_profile_type, p_profile_data,
    clock_timestamp() + interval '30 days', v_actor.account_id
  ) returning id into v_preapproval_id;

  perform public.record_audit_event(
    v_actor.account_id, null, v_actor.context_key, 'SERVER', null, null,
    'professional-preapproval', 'CREATE', '', 'SUCCESS',
    jsonb_build_object('preapproval_id', v_preapproval_id, 'profile_type', p_profile_type)
  );
  return jsonb_build_object(
    'outcome', 'PENDING_DELIVERY',
    'invitationId', v_invitation_id,
    'preapprovalId', v_preapproval_id
  );
end
$$;

create or replace function public.claim_person_invitation(
  p_proof_id uuid,
  p_proof_hash text,
  p_token_hash text,
  p_onboarding_token_hash text default null
)
returns text
language plpgsql
security definer
set search_path=public, pg_temp
as $$
declare
  v_proof public.verified_login_proofs%rowtype;
  v_invitation public.person_invitations%rowtype;
  v_preapproval public.professional_preapprovals%rowtype;
begin
  select * into v_proof from public.verified_login_proofs where id = p_proof_id for update;
  select * into v_invitation from public.person_invitations where token_hash = p_token_hash for update;
  if v_proof.id is null or v_proof.consumed_at is not null or v_proof.expires_at <= clock_timestamp()
    or v_proof.proof_hash <> p_proof_hash or v_invitation.id is null
    or v_invitation.status <> 'PENDING' or v_invitation.expires_at <= clock_timestamp()
    or v_invitation.email <> lower(v_proof.email) or p_onboarding_token_hash is null
    or p_onboarding_token_hash !~ '^[a-f0-9]{64}$' then
    return 'FORBIDDEN';
  end if;

  select * into v_preapproval from public.professional_preapprovals
  where invitation_id = v_invitation.id for update;
  if v_preapproval.id is not null and (
    v_preapproval.status <> 'PREAPPROVED' or v_preapproval.expires_at <= clock_timestamp()
  ) then
    return 'FORBIDDEN';
  end if;

  update public.verified_login_proofs set consumed_at = clock_timestamp() where id = v_proof.id;
  update public.person_invitations set status = 'CLAIMED', claimed_at = clock_timestamp() where id = v_invitation.id;
  insert into public.professional_onboarding_sessions(email, token_hash, expires_at, preapproval_id)
  values (lower(v_proof.email), p_onboarding_token_hash, clock_timestamp() + interval '24 hours', v_preapproval.id);
  return 'CLAIMED_NO_AUTHORITY';
end
$$;

create or replace function public.create_professional_draft_from_onboarding_session(
  p_token_hash text,
  p_profile_type text
)
returns jsonb
language plpgsql
security definer
set search_path=public, pg_temp
as $$
declare
  v_session public.professional_onboarding_sessions%rowtype;
  v_account public.accounts%rowtype;
  v_profile public.professional_profiles%rowtype;
  v_preapproval public.professional_preapprovals%rowtype;
begin
  select * into v_session from public.professional_onboarding_sessions
  where token_hash = p_token_hash and revoked_at is null and expires_at > clock_timestamp()
  for update;
  if v_session.id is null or p_profile_type not in ('MENTOR', 'NHA_DAU_TU') then
    return jsonb_build_object('outcome', 'FORBIDDEN');
  end if;
  select * into v_preapproval from public.professional_preapprovals where id = v_session.preapproval_id;
  if v_preapproval.id is not null and v_preapproval.profile_type <> p_profile_type then
    return jsonb_build_object('outcome', 'FORBIDDEN');
  end if;
  select * into v_account from public.accounts where email = v_session.email;
  if v_account.id is null then
    insert into public.accounts(auth_user_id, email) values(gen_random_uuid(), v_session.email) returning * into v_account;
    insert into public.authority_epochs(account_id) values(v_account.id);
  end if;
  insert into public.professional_profiles(
    account_id, profile_type, display_name, contact_email, organization, title, bio,
    interests, evidence_url, active, accepting_requests, profile_status
  ) values (
    v_account.id, p_profile_type,
    coalesce(v_preapproval.profile_data->>'display_name', ''), v_session.email,
    nullif(v_preapproval.profile_data->>'organization', ''), nullif(v_preapproval.profile_data->>'title', ''),
    coalesce(v_preapproval.profile_data->>'bio', ''), coalesce(v_preapproval.profile_data->>'interests', ''),
    nullif(v_preapproval.profile_data->>'evidence_url', ''), false, false, 'PROFILE_COMPLETION_PENDING'
  ) on conflict(account_id, profile_type) do update
    set version = public.professional_profiles.version
  returning * into v_profile;
  return jsonb_build_object('outcome', 'DRAFT_CREATED', 'profileId', v_profile.id);
end
$$;

create or replace function public.submit_professional_profile_from_onboarding_session(
  p_token_hash text, p_profile_id uuid, p_display_name text, p_organization text,
  p_title text, p_bio text, p_interests text, p_evidence_url text, p_expected_version integer
)
returns text
language plpgsql
security definer
set search_path=public, pg_temp
as $$
declare
  v_session public.professional_onboarding_sessions%rowtype;
  v_profile public.professional_profiles%rowtype;
  v_preapproval public.professional_preapprovals%rowtype;
begin
  select * into v_session from public.professional_onboarding_sessions
  where token_hash = p_token_hash and revoked_at is null and expires_at > clock_timestamp()
  for update;
  select * into v_profile from public.professional_profiles where id = p_profile_id for update;
  select * into v_preapproval from public.professional_preapprovals where id = v_session.preapproval_id for update;
  if v_session.id is null or v_profile.id is null or v_profile.version <> p_expected_version
    or v_profile.profile_status <> 'PROFILE_COMPLETION_PENDING'
    or not exists (select 1 from public.accounts where id = v_profile.account_id and email = v_session.email)
    or length(trim(p_display_name)) < 2 or length(trim(p_bio)) < 20
    or length(trim(p_interests)) < 2 or nullif(trim(p_evidence_url), '') is null
    or (v_preapproval.id is not null and (v_preapproval.status <> 'PREAPPROVED' or v_preapproval.expires_at <= clock_timestamp())) then
    return 'FORBIDDEN';
  end if;
  update public.professional_profiles set
    display_name = trim(p_display_name), organization = nullif(trim(p_organization), ''),
    title = nullif(trim(p_title), ''), bio = trim(p_bio), interests = trim(p_interests),
    evidence_url = trim(p_evidence_url),
    profile_status = case when v_preapproval.id is null then 'REQUESTED' else 'ACTIVE' end,
    active = v_preapproval.id is not null, accepting_requests = v_preapproval.id is not null,
    version = version + 1
  where id = v_profile.id;
  if v_preapproval.id is not null then
    insert into public.role_assignments(account_id, role, context_key)
    values(v_profile.account_id, v_profile.profile_type, 'profile:' || v_profile.id)
    on conflict(account_id, role, context_key) do update set active = true;
    update public.professional_preapprovals set status = 'ACTIVATED', activated_at = clock_timestamp() where id = v_preapproval.id;
    perform public.bump_authority_epoch(v_profile.account_id);
  end if;
  perform public.record_audit_event(v_profile.account_id, null, null, 'SESSION', null, null,
    'professional-profile', 'SUBMIT_REQUEST', case when v_preapproval.id is null then '' else 'PREAPPROVED' end,
    'SUCCESS', jsonb_build_object('profile_id', v_profile.id));
  return case when v_preapproval.id is null then 'REQUESTED' else 'ACTIVE' end;
end
$$;

revoke all on function public.create_professional_preapproval_invitation(text, text, text, jsonb, text) from public;
grant execute on function public.create_professional_preapproval_invitation(text, text, text, jsonb, text) to service_role;
