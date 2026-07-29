create table public.professional_onboarding_sessions (
  id uuid primary key default gen_random_uuid(),
  email text not null,
  token_hash text not null unique check (token_hash ~ '^[a-f0-9]{64}$'),
  expires_at timestamptz not null,
  revoked_at timestamptz,
  created_at timestamptz not null default clock_timestamp()
);

alter table public.professional_onboarding_sessions enable row level security;
alter table public.professional_onboarding_sessions force row level security;
revoke all on public.professional_onboarding_sessions from anon, authenticated, service_role;

create or replace function public.claim_person_invitation(
  p_proof_id uuid,
  p_proof_hash text,
  p_token_hash text,
  p_onboarding_token_hash text default null
)
returns text language plpgsql security definer set search_path=public,pg_temp as $$
declare v_proof public.verified_login_proofs%rowtype; v_invitation public.person_invitations%rowtype;
begin
  select * into v_proof from public.verified_login_proofs where id=p_proof_id for update;
  select * into v_invitation from public.person_invitations where token_hash=p_token_hash for update;
  if v_proof.id is null or v_proof.consumed_at is not null or v_proof.expires_at<=clock_timestamp() or v_proof.proof_hash<>p_proof_hash
    or v_invitation.id is null or v_invitation.status<>'PENDING' or v_invitation.expires_at<=clock_timestamp()
    or v_invitation.email<>lower(v_proof.email)
    or p_onboarding_token_hash is null or p_onboarding_token_hash !~ '^[a-f0-9]{64}$' then
    return 'FORBIDDEN';
  end if;
  update public.verified_login_proofs set consumed_at=clock_timestamp() where id=v_proof.id;
  update public.person_invitations set status='CLAIMED',claimed_at=clock_timestamp() where id=v_invitation.id;
  insert into public.professional_onboarding_sessions(email,token_hash,expires_at)
  values(lower(v_proof.email),p_onboarding_token_hash,clock_timestamp()+interval '24 hours');
  return 'CLAIMED_NO_AUTHORITY';
end $$;

create or replace function public.read_professional_draft_from_onboarding_session(p_token_hash text)
returns jsonb language plpgsql security definer set search_path=public,pg_temp as $$
declare v_session public.professional_onboarding_sessions%rowtype; v_profile public.professional_profiles%rowtype;
begin
  select * into v_session from public.professional_onboarding_sessions where token_hash=p_token_hash and revoked_at is null and expires_at>clock_timestamp();
  if v_session.id is null then return jsonb_build_object('outcome','FORBIDDEN'); end if;
  select * into v_profile from public.professional_profiles where contact_email=v_session.email and profile_status='PROFILE_COMPLETION_PENDING' order by created_at desc limit 1;
  if v_profile.id is null then return jsonb_build_object('outcome','NO_DRAFT'); end if;
  return jsonb_build_object('outcome','DRAFT','profileId',v_profile.id,'profileType',v_profile.profile_type,'version',v_profile.version);
end $$;

create or replace function public.create_professional_draft_from_onboarding_session(p_token_hash text,p_profile_type text)
returns jsonb language plpgsql security definer set search_path=public,pg_temp as $$
declare v_session public.professional_onboarding_sessions%rowtype; v_account public.accounts%rowtype; v_profile uuid;
begin
  select * into v_session from public.professional_onboarding_sessions where token_hash=p_token_hash and revoked_at is null and expires_at>clock_timestamp() for update;
  if v_session.id is null or p_profile_type not in ('MENTOR','NHA_DAU_TU') then return jsonb_build_object('outcome','FORBIDDEN'); end if;
  select * into v_account from public.accounts where email=v_session.email;
  if v_account.id is null then
    insert into public.accounts(auth_user_id,email) values(gen_random_uuid(),v_session.email) returning * into v_account;
    insert into public.authority_epochs(account_id) values(v_account.id);
  end if;
  insert into public.professional_profiles(account_id,profile_type,display_name,contact_email,bio,active,accepting_requests,profile_status)
  values(v_account.id,p_profile_type,'',v_session.email,'',false,false,'PROFILE_COMPLETION_PENDING')
  on conflict(account_id,profile_type) do update set version=public.professional_profiles.version
  returning id into v_profile;
  perform public.record_audit_event(v_account.id,null,null,'SESSION',null,null,'professional-profile','CREATE_DRAFT','', 'SUCCESS',jsonb_build_object('profile_id',v_profile,'type',p_profile_type));
  return jsonb_build_object('outcome','DRAFT_CREATED','profileId',v_profile);
end $$;

create or replace function public.submit_professional_profile_from_onboarding_session(
  p_token_hash text,p_profile_id uuid,p_display_name text,p_organization text,p_title text,p_bio text,p_interests text,p_evidence_url text,p_expected_version integer
)
returns text language plpgsql security definer set search_path=public,pg_temp as $$
declare v_session public.professional_onboarding_sessions%rowtype; v_profile public.professional_profiles%rowtype;
begin
  select * into v_session from public.professional_onboarding_sessions where token_hash=p_token_hash and revoked_at is null and expires_at>clock_timestamp() for update;
  select * into v_profile from public.professional_profiles where id=p_profile_id for update;
  if v_session.id is null or v_profile.id is null or v_profile.version<>p_expected_version or v_profile.profile_status<>'PROFILE_COMPLETION_PENDING'
    or not exists(select 1 from public.accounts where id=v_profile.account_id and email=v_session.email)
    or length(trim(p_display_name))<2 or length(trim(p_bio))<20 or length(trim(p_interests))<2 or nullif(trim(p_evidence_url),'') is null then return 'FORBIDDEN'; end if;
  update public.professional_profiles set display_name=trim(p_display_name),organization=nullif(trim(p_organization),''),title=nullif(trim(p_title),''),bio=trim(p_bio),interests=trim(p_interests),evidence_url=trim(p_evidence_url),profile_status='REQUESTED',version=version+1 where id=v_profile.id;
  perform public.record_audit_event(v_profile.account_id,null,null,'SESSION',null,null,'professional-profile','SUBMIT_REQUEST','', 'SUCCESS',jsonb_build_object('profile_id',v_profile.id));
  return 'REQUESTED';
end $$;

revoke all on function public.claim_person_invitation(uuid,text,text,text),public.read_professional_draft_from_onboarding_session(text),public.create_professional_draft_from_onboarding_session(text,text),public.submit_professional_profile_from_onboarding_session(text,uuid,text,text,text,text,text,text,integer) from public;
grant execute on function public.claim_person_invitation(uuid,text,text,text),public.read_professional_draft_from_onboarding_session(text),public.create_professional_draft_from_onboarding_session(text,text),public.submit_professional_profile_from_onboarding_session(text,uuid,text,text,text,text,text,text,integer) to service_role;
