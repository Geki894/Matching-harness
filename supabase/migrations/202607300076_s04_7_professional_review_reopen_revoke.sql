create table public.profile_reopen_grants (
  id uuid primary key default gen_random_uuid(),
  profile_id uuid not null references public.professional_profiles(id) on delete cascade,
  granted_by uuid not null references public.accounts(id),
  reason text not null check (length(trim(reason)) > 0),
  created_at timestamptz not null default clock_timestamp()
);
alter table public.profile_reopen_grants enable row level security;
alter table public.profile_reopen_grants force row level security;
revoke all on public.profile_reopen_grants from anon, authenticated, service_role;

create table public.profile_revoke_snapshots (
  id uuid primary key default gen_random_uuid(),
  profile_id uuid not null references public.professional_profiles(id) on delete cascade,
  profile_version integer not null,
  effective_at timestamptz not null,
  started_meeting_ids jsonb not null default '[]'::jsonb,
  created_at timestamptz not null default clock_timestamp()
);
alter table public.profile_revoke_snapshots enable row level security;
alter table public.profile_revoke_snapshots force row level security;
revoke all on public.profile_revoke_snapshots from anon, authenticated, service_role;

create or replace function public.fresh_admin_actor(p_token_hash text)
returns table(account_id uuid, context_key text)
language sql security definer set search_path=public,pg_temp as $$
  select s.account_id,r.context_key
  from public.app_sessions s
  join public.authority_epochs e on e.account_id=s.account_id and e.epoch=s.authority_epoch
  join public.role_assignments r on r.id=s.role_assignment_id and r.active and r.role='QUAN_TRI'
  where s.token_hash=p_token_hash and s.revoked_at is null
    and s.idle_expires_at>clock_timestamp() and s.absolute_expires_at>clock_timestamp()
    and s.issued_at>clock_timestamp()-interval '15 minutes'
$$;

create or replace function public.reopen_professional_profile(
  p_admin_token_hash text,p_profile_id uuid,p_expected_version integer,p_reason text
) returns text language plpgsql security definer set search_path=public,pg_temp as $$
declare v_actor record; v_profile public.professional_profiles%rowtype;
begin
  select * into v_actor from public.fresh_admin_actor(p_admin_token_hash);
  select * into v_profile from public.professional_profiles where id=p_profile_id for update;
  if v_actor.account_id is null or v_profile.id is null or v_profile.account_id=v_actor.account_id
    or v_profile.version<>p_expected_version or v_profile.profile_status not in ('REJECTED','REVOKED')
    or length(trim(p_reason))=0 then return 'FORBIDDEN'; end if;
  update public.professional_profiles set profile_status='PROFILE_COMPLETION_PENDING',active=false,accepting_requests=false,version=version+1 where id=v_profile.id;
  insert into public.profile_reopen_grants(profile_id,granted_by,reason) values(v_profile.id,v_actor.account_id,trim(p_reason));
  perform public.record_audit_event(v_actor.account_id,v_profile.account_id,v_actor.context_key,'SERVER',null,null,'professional-profile','REOPEN','', 'SUCCESS',jsonb_build_object('profile_id',v_profile.id,'version',v_profile.version));
  return 'REOPENED';
end $$;

create or replace function public.revoke_professional_profile(
  p_admin_token_hash text,p_profile_id uuid,p_expected_version integer,p_reason text
) returns text language plpgsql security definer set search_path=public,pg_temp as $$
declare v_actor record; v_profile public.professional_profiles%rowtype;
begin
  select * into v_actor from public.fresh_admin_actor(p_admin_token_hash);
  select * into v_profile from public.professional_profiles where id=p_profile_id for update;
  if v_actor.account_id is null or v_profile.id is null or v_profile.account_id=v_actor.account_id
    or v_profile.version<>p_expected_version or v_profile.profile_status<>'ACTIVE' or length(trim(p_reason))=0 then return 'FORBIDDEN'; end if;
  update public.professional_profiles set profile_status='REVOKED',active=false,accepting_requests=false,version=version+1 where id=v_profile.id;
  update public.role_assignments set active=false where account_id=v_profile.account_id and context_key='profile:'||v_profile.id and active;
  perform public.bump_authority_epoch(v_profile.account_id);
  insert into public.profile_revoke_snapshots(profile_id,profile_version,effective_at) values(v_profile.id,v_profile.version+1,clock_timestamp());
  perform public.record_audit_event(v_actor.account_id,v_profile.account_id,v_actor.context_key,'SERVER',null,null,'professional-profile','REVOKE',trim(p_reason),'SUCCESS',jsonb_build_object('profile_id',v_profile.id,'version',v_profile.version+1));
  return 'REVOKED';
end $$;

create or replace function public.read_professional_review_queue(p_admin_token_hash text)
returns jsonb language plpgsql security definer set search_path=public,pg_temp as $$
begin
  if not exists(select 1 from public.admin_config_actor(p_admin_token_hash)) then return jsonb_build_object('outcome','FORBIDDEN'); end if;
  return jsonb_build_object('outcome','OK','profiles',coalesce((select jsonb_agg(jsonb_build_object('id',p.id,'name',p.display_name,'email',p.contact_email,'type',p.profile_type,'status',p.profile_status,'version',p.version,'organization',p.organization,'title',p.title,'bio',p.bio,'interests',p.interests,'evidenceUrl',p.evidence_url) order by p.updated_at desc) from public.professional_profiles p where p.profile_status in ('REQUESTED','REJECTED','ACTIVE','REVOKED')),'[]'::jsonb));
end $$;

revoke all on function public.fresh_admin_actor(text),public.reopen_professional_profile(text,uuid,integer,text),public.revoke_professional_profile(text,uuid,integer,text),public.read_professional_review_queue(text) from public;
grant execute on function public.fresh_admin_actor(text),public.reopen_professional_profile(text,uuid,integer,text),public.revoke_professional_profile(text,uuid,integer,text),public.read_professional_review_queue(text) to service_role;
