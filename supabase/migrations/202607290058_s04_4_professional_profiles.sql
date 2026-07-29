alter table public.professional_profiles drop constraint professional_profiles_account_id_key;
alter table public.professional_profiles
  add column profile_status text not null default 'ACTIVE' check (profile_status in ('PROFILE_COMPLETION_PENDING','REQUESTED','ACTIVE','REJECTED','REVOKED')),
  add column version integer not null default 1 check (version > 0),
  add column contact_email text,
  add column evidence_url text,
  add column interests text not null default '';
alter table public.professional_profiles add constraint professional_profiles_account_type_unique unique(account_id, profile_type);

create table public.professional_review_decisions (
  id uuid primary key default gen_random_uuid(),
  profile_id uuid not null references public.professional_profiles(id) on delete cascade,
  decided_by uuid not null references public.accounts(id),
  decision text not null check (decision in ('APPROVE','REJECT')),
  reason text not null,
  created_at timestamptz not null default clock_timestamp()
);
alter table public.professional_review_decisions enable row level security; alter table public.professional_review_decisions force row level security;
revoke all on public.professional_review_decisions from anon, authenticated, service_role;

create or replace function public.create_professional_draft_from_proof(p_proof_id uuid,p_proof_hash text,p_profile_type text)
returns jsonb language plpgsql security definer set search_path=public,pg_temp as $$
declare v_proof public.verified_login_proofs%rowtype; v_account public.accounts%rowtype; v_profile uuid;
begin
  select * into v_proof from public.verified_login_proofs where id=p_proof_id for update;
  if v_proof.id is null or v_proof.consumed_at is not null or v_proof.expires_at<=clock_timestamp() or v_proof.proof_hash<>p_proof_hash or p_profile_type not in ('MENTOR','NHA_DAU_TU') then return jsonb_build_object('outcome','FORBIDDEN'); end if;
  select * into v_account from public.accounts where email=v_proof.email;
  if v_account.id is null then
    insert into public.accounts(auth_user_id,email) values(gen_random_uuid(),v_proof.email) returning * into v_account;
    insert into public.authority_epochs(account_id) values(v_account.id);
  end if;
  insert into public.professional_profiles(account_id,profile_type,display_name,contact_email,bio,active,accepting_requests,profile_status)
  values(v_account.id,p_profile_type,'',v_proof.email,'',false,false,'PROFILE_COMPLETION_PENDING')
  on conflict(account_id,profile_type) do update set version=public.professional_profiles.version returning id into v_profile;
  update public.verified_login_proofs set consumed_at=clock_timestamp() where id=v_proof.id;
  perform public.record_audit_event(v_account.id,null,null,'OTP',null,null,'professional-profile','CREATE_DRAFT','', 'SUCCESS',jsonb_build_object('profile_id',v_profile,'type',p_profile_type));
  return jsonb_build_object('outcome','DRAFT_CREATED','profileId',v_profile);
end $$;

create or replace function public.submit_professional_profile_from_proof(p_proof_id uuid,p_proof_hash text,p_profile_id uuid,p_display_name text,p_organization text,p_title text,p_bio text,p_interests text,p_evidence_url text,p_expected_version integer)
returns text language plpgsql security definer set search_path=public,pg_temp as $$
declare v_proof public.verified_login_proofs%rowtype; v_profile public.professional_profiles%rowtype;
begin
  select * into v_proof from public.verified_login_proofs where id=p_proof_id for update;
  select * into v_profile from public.professional_profiles where id=p_profile_id for update;
  if v_proof.id is null or v_proof.consumed_at is not null or v_proof.expires_at<=clock_timestamp() or v_proof.proof_hash<>p_proof_hash
     or v_profile.id is null or v_profile.version<>p_expected_version or v_profile.profile_status<>'PROFILE_COMPLETION_PENDING'
     or not exists(select 1 from public.accounts where id=v_profile.account_id and email=v_proof.email)
     or length(trim(p_display_name))<2 or length(trim(p_bio))<20 or length(trim(p_interests))<2 or nullif(trim(p_evidence_url),'') is null then return 'FORBIDDEN'; end if;
  update public.professional_profiles set display_name=trim(p_display_name),organization=nullif(trim(p_organization),''),title=nullif(trim(p_title),''),bio=trim(p_bio),interests=trim(p_interests),evidence_url=trim(p_evidence_url),profile_status='REQUESTED',version=version+1 where id=v_profile.id;
  update public.verified_login_proofs set consumed_at=clock_timestamp() where id=v_proof.id;
  perform public.record_audit_event(v_profile.account_id,null,null,'OTP',null,null,'professional-profile','SUBMIT_REQUEST','', 'SUCCESS',jsonb_build_object('profile_id',v_profile.id));
  return 'REQUESTED';
end $$;

create or replace function public.review_professional_profile(p_admin_token_hash text,p_profile_id uuid,p_expected_version integer,p_decision text,p_reason text)
returns text language plpgsql security definer set search_path=public,pg_temp as $$
declare v_session public.app_sessions%rowtype; v_role public.role_assignments%rowtype; v_profile public.professional_profiles%rowtype;
begin
  select s.* into v_session from public.app_sessions s join public.authority_epochs e on e.account_id=s.account_id and e.epoch=s.authority_epoch where s.token_hash=p_admin_token_hash and s.revoked_at is null and s.idle_expires_at>clock_timestamp() and s.absolute_expires_at>clock_timestamp();
  select * into v_role from public.role_assignments where id=v_session.role_assignment_id and active;
  select * into v_profile from public.professional_profiles where id=p_profile_id for update;
  if v_session.id is null or v_role.role<>'QUAN_TRI' or v_profile.id is null or v_profile.account_id=v_session.account_id or v_profile.profile_status<>'REQUESTED' or v_profile.version<>p_expected_version or p_decision not in ('APPROVE','REJECT') or trim(p_reason)='' then return 'FORBIDDEN'; end if;
  update public.professional_profiles set profile_status=case when p_decision='APPROVE' then 'ACTIVE' else 'REJECTED' end,active=(p_decision='APPROVE'),accepting_requests=(p_decision='APPROVE'),version=version+1 where id=v_profile.id;
  if p_decision='APPROVE' then insert into public.role_assignments(account_id,role,context_key) values(v_profile.account_id,v_profile.profile_type,'profile:'||v_profile.id) on conflict(account_id,role,context_key) do update set active=true; end if;
  insert into public.professional_review_decisions(profile_id,decided_by,decision,reason) values(v_profile.id,v_session.account_id,p_decision,trim(p_reason));
  perform public.bump_authority_epoch(v_profile.account_id);
  perform public.record_audit_event(v_session.account_id,v_profile.account_id,v_role.context_key,'SERVER',null,null,'professional-profile','REVIEW',p_decision,'SUCCESS',jsonb_build_object('profile_id',v_profile.id));
  return case when p_decision='APPROVE' then 'ACTIVE' else 'REJECTED' end;
end $$;
revoke all on function public.create_professional_draft_from_proof(uuid,text,text),public.submit_professional_profile_from_proof(uuid,text,uuid,text,text,text,text,text,text,integer),public.review_professional_profile(text,uuid,integer,text,text) from public;
grant execute on function public.create_professional_draft_from_proof(uuid,text,text),public.submit_professional_profile_from_proof(uuid,text,uuid,text,text,text,text,text,text,integer),public.review_professional_profile(text,uuid,integer,text,text) to service_role;
