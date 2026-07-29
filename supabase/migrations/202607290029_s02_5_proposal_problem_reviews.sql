create table public.proposal_problem_reviews (
  id uuid primary key default gen_random_uuid(),
  invitation_id uuid not null unique references public.invitations(id) on delete cascade,
  source_phase text not null,
  source_version integer not null,
  remaining_seconds integer not null check (remaining_seconds >= 0),
  reason text not null check (length(trim(reason)) between 1 and 500),
  status text not null default 'PENDING' check (status in ('PENDING','RESUMED','PROPOSAL_UNAVAILABLE','EXPIRED')),
  review_due_at timestamptz not null,
  created_at timestamptz not null default clock_timestamp(),
  resolved_at timestamptz
);
alter table public.proposal_problem_reviews enable row level security;
alter table public.proposal_problem_reviews force row level security;
revoke all on public.proposal_problem_reviews from anon, authenticated, service_role;

create or replace function public.report_proposal_problem(p_token_hash text,p_invitation_id uuid,p_reason text)
returns text language plpgsql security definer set search_path=public,pg_temp as $$
declare v public.invitations%rowtype; v_request public.matching_requests%rowtype; v_group uuid; v_account uuid; v_profile uuid; v_remaining integer;
begin
  select * into v from public.invitations where id=p_invitation_id for update;
  select * into v_request from public.matching_requests where id=v.request_id;
  v_group:=public.authorized_group_for_session(p_token_hash);
  select s.account_id into v_account from public.app_sessions s join public.authority_epochs e on e.account_id=s.account_id and e.epoch=s.authority_epoch where s.token_hash=p_token_hash and s.revoked_at is null and s.idle_expires_at>clock_timestamp() and s.absolute_expires_at>clock_timestamp();
  select id into v_profile from public.professional_profiles where account_id=v_account and active;
  if v.id is null or v.phase not in ('OFFERED','COUNTERED') or length(trim(coalesce(p_reason,'')))=0
    or (v_group is distinct from v_request.group_id and v_profile is distinct from v.candidate_profile_id)
    or exists(select 1 from public.proposal_problem_reviews where invitation_id=v.id) then
    return 'PROPOSAL_REVIEW_ALREADY_USED';
  end if;
  v_remaining:=greatest(0,extract(epoch from v.expires_at-clock_timestamp())::integer);
  insert into public.proposal_problem_reviews(invitation_id,source_phase,source_version,remaining_seconds,reason,review_due_at)
  values(v.id,v.phase,v.phase_version,v_remaining,left(trim(p_reason),500),clock_timestamp()+interval '24 hours');
  update public.invitations set phase='PROPOSAL_UNAVAILABLE',expires_at=null,phase_version=phase_version+1 where id=v.id;
  perform public.append_invitation_phase(v.id,'PROPOSAL_UNAVAILABLE',clock_timestamp()+interval '24 hours','SYSTEM');
  return 'PROPOSAL_REVIEW_OPENED';
end $$;

create or replace function public.resolve_proposal_problem_as_admin(p_admin_token_hash text,p_review_id uuid,p_resume boolean)
returns text language plpgsql security definer set search_path=public,pg_temp as $$
declare v public.proposal_problem_reviews%rowtype; v_invitation public.invitations%rowtype; v_admin uuid;
begin
  select s.account_id into v_admin from public.app_sessions s join public.authority_epochs e on e.account_id=s.account_id and e.epoch=s.authority_epoch where s.token_hash=p_admin_token_hash and s.revoked_at is null and s.idle_expires_at>clock_timestamp() and s.absolute_expires_at>clock_timestamp();
  if not exists(select 1 from public.role_assignments where account_id=v_admin and role='QUAN_TRI' and active) then return 'FORBIDDEN'; end if;
  select * into v from public.proposal_problem_reviews where id=p_review_id for update;
  select * into v_invitation from public.invitations where id=v.invitation_id for update;
  if v.id is null or v.status<>'PENDING' then return 'PROPOSAL_REVIEW_STALE'; end if;
  if not p_resume or clock_timestamp()>=v.review_due_at or v.remaining_seconds=0 then
    update public.proposal_problem_reviews set status=case when clock_timestamp()>=v.review_due_at then 'EXPIRED' else 'PROPOSAL_UNAVAILABLE' end,resolved_at=clock_timestamp() where id=v.id;
    update public.invitations set phase='PROPOSAL_UNAVAILABLE',phase_version=phase_version+1 where id=v_invitation.id;
    return 'PROPOSAL_UNAVAILABLE';
  end if;
  update public.proposal_problem_reviews set status='RESUMED',resolved_at=clock_timestamp() where id=v.id;
  update public.invitations set phase=v.source_phase,expires_at=clock_timestamp()+make_interval(secs=>v.remaining_seconds),phase_version=phase_version+1 where id=v_invitation.id;
  perform public.append_invitation_phase(v_invitation.id,v.source_phase,clock_timestamp()+make_interval(secs=>v.remaining_seconds),'SYSTEM');
  return 'RESUMED';
end $$;

revoke all on function public.report_proposal_problem(text,uuid,text), public.resolve_proposal_problem_as_admin(text,uuid,boolean) from public;
grant execute on function public.report_proposal_problem(text,uuid,text), public.resolve_proposal_problem_as_admin(text,uuid,boolean) to service_role;
