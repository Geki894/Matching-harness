create table public.leader_roster_proposals (
  id uuid primary key default gen_random_uuid(),
  group_id uuid not null references public.groups(id) on delete cascade,
  submitted_by_account_id uuid not null references public.accounts(id) on delete restrict,
  mode text not null check (mode in ('SNAPSHOT','DELTA')),
  source_hash text not null check (source_hash ~ '^[a-f0-9]{64}$'),
  parser_version text not null,
  schema_version text not null,
  expected_revision integer not null check (expected_revision > 0),
  preview jsonb not null check (jsonb_typeof(preview) = 'object'),
  status text not null default 'DRAFT' check (status in ('DRAFT','PENDING','APPROVED','REJECTED','SUPERSEDED','REVISION_CONFLICT')),
  decision_reason text,
  submitted_at timestamptz,
  reviewed_at timestamptz,
  created_at timestamptz not null default clock_timestamp()
);
create unique index leader_roster_proposals_one_pending_per_group
  on public.leader_roster_proposals(group_id) where status='PENDING';
alter table public.leader_roster_proposals enable row level security;
alter table public.leader_roster_proposals force row level security;
revoke all on public.leader_roster_proposals from anon, authenticated, service_role;

create or replace function public.create_leader_roster_proposal_preview(
  p_token_hash text,
  p_mode text,
  p_source_hash text,
  p_parser_version text,
  p_schema_version text,
  p_preview jsonb
) returns jsonb
language plpgsql security definer set search_path=public, pg_temp as $$
declare v_account uuid; v_group public.groups%rowtype; v_revision integer; v_leader_email text; v_proposal uuid;
begin
  select s.account_id into v_account from public.app_sessions s join public.authority_epochs e on e.account_id=s.account_id and e.epoch=s.authority_epoch
    join public.role_assignments r on r.id=s.role_assignment_id and r.account_id=s.account_id and r.active and r.role='GROUP_LEADER'
  where s.token_hash=p_token_hash and s.revoked_at is null and s.idle_expires_at>clock_timestamp() and s.absolute_expires_at>clock_timestamp();
  select * into v_group from public.groups where leader_account_id=v_account and active for update;
  if v_account is null or v_group.id is null or p_mode not in ('SNAPSHOT','DELTA') or p_source_hash !~ '^[a-f0-9]{64}$' or jsonb_typeof(p_preview->'rows') <> 'array' or jsonb_array_length(p_preview->'rows')=0 or jsonb_array_length(coalesce(p_preview->'issues','[]'::jsonb)) <> 0 then
    return jsonb_build_object('outcome','FORBIDDEN_OR_INVALID');
  end if;
  select lower(email) into v_leader_email from public.group_members where group_id=v_group.id and active and member_role='LEADER';
  if exists (select 1 from jsonb_array_elements(p_preview->'rows') r where upper(coalesce(r->>'group_code',''))<>v_group.code)
     or exists (select 1 from jsonb_array_elements(p_preview->'rows') r where upper(coalesce(r->>'member_role',''))='LEADER' and lower(coalesce(r->>'member_email',''))<>v_leader_email) then
    return jsonb_build_object('outcome','LEADER_CHANGE_REQUIRES_TRANSFER');
  end if;
  select revision into v_revision from public.roster_revisions where group_id=v_group.id;
  insert into public.leader_roster_proposals(group_id,submitted_by_account_id,mode,source_hash,parser_version,schema_version,expected_revision,preview)
  values(v_group.id,v_account,p_mode,p_source_hash,p_parser_version,p_schema_version,coalesce(v_revision,1),p_preview) returning id into v_proposal;
  return jsonb_build_object('outcome','PREVIEW_CREATED','proposalId',v_proposal,'expectedRevision',coalesce(v_revision,1));
end $$;

create or replace function public.submit_leader_roster_proposal(p_token_hash text,p_proposal_id uuid)
returns text
language plpgsql security definer set search_path=public, pg_temp as $$
declare v_account uuid; v_proposal public.leader_roster_proposals%rowtype;
begin
  select s.account_id into v_account from public.app_sessions s join public.authority_epochs e on e.account_id=s.account_id and e.epoch=s.authority_epoch
    join public.role_assignments r on r.id=s.role_assignment_id and r.account_id=s.account_id and r.active and r.role='GROUP_LEADER'
  where s.token_hash=p_token_hash and s.revoked_at is null and s.idle_expires_at>clock_timestamp() and s.absolute_expires_at>clock_timestamp();
  select * into v_proposal from public.leader_roster_proposals where id=p_proposal_id for update;
  if v_account is null or v_proposal.id is null or v_proposal.submitted_by_account_id<>v_account or v_proposal.status<>'DRAFT' or not exists(select 1 from public.groups where id=v_proposal.group_id and leader_account_id=v_account and active) then return 'FORBIDDEN'; end if;
  update public.leader_roster_proposals set status='SUPERSEDED' where group_id=v_proposal.group_id and status='PENDING';
  update public.leader_roster_proposals set status='PENDING', submitted_at=clock_timestamp() where id=v_proposal.id;
  perform public.record_audit_event(v_account,null,'group:'||v_proposal.group_id::text,'SERVER',null,null,'leader-roster-proposal','SUBMIT','', 'SUCCESS',jsonb_build_object('proposal_id',v_proposal.id));
  return 'PENDING';
end $$;

create or replace function public.review_leader_roster_proposal(p_admin_token_hash text,p_proposal_id uuid,p_decision text,p_reason text)
returns text
language plpgsql security definer set search_path=public, pg_temp as $$
declare v_admin uuid; v_proposal public.leader_roster_proposals%rowtype; v_group public.groups%rowtype; v_revision integer; v_count integer; v_leaders integer; v_hash text;
begin
  select s.account_id into v_admin from public.app_sessions s join public.authority_epochs e on e.account_id=s.account_id and e.epoch=s.authority_epoch
    join public.role_assignments r on r.id=s.role_assignment_id and r.account_id=s.account_id and r.active and r.role='ADMIN'
  where s.token_hash=p_admin_token_hash and s.revoked_at is null and s.idle_expires_at>clock_timestamp() and s.absolute_expires_at>clock_timestamp();
  select * into v_proposal from public.leader_roster_proposals where id=p_proposal_id for update;
  if v_admin is null or v_proposal.id is null or v_proposal.status<>'PENDING' or p_decision not in ('APPROVE','REJECT') or length(trim(coalesce(p_reason,'')))=0 then return 'FORBIDDEN'; end if;
  if p_decision='REJECT' then
    update public.leader_roster_proposals set status='REJECTED',decision_reason=left(trim(p_reason),500),reviewed_at=clock_timestamp() where id=v_proposal.id;
    return 'REJECTED';
  end if;
  select * into v_group from public.groups where id=v_proposal.group_id for update;
  select revision into v_revision from public.roster_revisions where group_id=v_group.id;
  if coalesce(v_revision,1)<>v_proposal.expected_revision then
    update public.leader_roster_proposals set status='REVISION_CONFLICT',decision_reason='ROSTER_CHANGED',reviewed_at=clock_timestamp() where id=v_proposal.id;
    return 'REVISION_CONFLICT';
  end if;
  begin
    if v_proposal.mode='SNAPSHOT' then update public.group_members set active=false where group_id=v_group.id; end if;
    insert into public.group_members(group_id,email,full_name,member_role,member_student_id,active)
      select v_group.id,lower(trim(r.member_email)),r.member_full_name,upper(r.member_role),r.member_student_id,
        case when v_proposal.mode='DELTA' and upper(coalesce(r.operation,''))='DEACTIVATE' then false else true end
      from jsonb_to_recordset(v_proposal.preview->'rows') as r(operation text,member_student_id text,member_full_name text,member_role text,member_email text)
      on conflict(group_id,email) do update set full_name=excluded.full_name,member_role=excluded.member_role,member_student_id=excluded.member_student_id,active=excluded.active;
    select count(*),count(*) filter(where member_role='LEADER') into v_count,v_leaders from public.group_members where group_id=v_group.id and active;
    if v_count<2 or v_leaders<>1 then raise exception 'ROSTER_INVARIANT'; end if;
    select encode(extensions.digest((v_proposal.preview->'rows')::text,'sha256'),'hex') into v_hash;
    insert into public.roster_revisions(group_id,content_hash) values(v_group.id,v_hash)
      on conflict(group_id) do update set revision=public.roster_revisions.revision+1,content_hash=excluded.content_hash,updated_at=clock_timestamp();
  exception when others then
    return 'VALIDATION_ERROR';
  end;
  update public.leader_roster_proposals set status='APPROVED',decision_reason=left(trim(p_reason),500),reviewed_at=clock_timestamp() where id=v_proposal.id;
  perform public.record_audit_event(v_admin,null,'admin','SERVER',null,null,'leader-roster-proposal','APPROVE','', 'SUCCESS',jsonb_build_object('proposal_id',v_proposal.id,'group_id',v_group.id));
  return 'APPROVED';
end $$;

create or replace function public.read_leader_roster_proposal_queue(p_admin_token_hash text)
returns jsonb
language plpgsql security definer set search_path=public, pg_temp as $$
declare v_admin uuid;
begin
  select s.account_id into v_admin from public.app_sessions s join public.authority_epochs e on e.account_id=s.account_id and e.epoch=s.authority_epoch
    join public.role_assignments r on r.id=s.role_assignment_id and r.account_id=s.account_id and r.active and r.role='ADMIN'
  where s.token_hash=p_admin_token_hash and s.revoked_at is null and s.idle_expires_at>clock_timestamp() and s.absolute_expires_at>clock_timestamp();
  if v_admin is null then return jsonb_build_object('outcome','FORBIDDEN'); end if;
  return jsonb_build_object('outcome','OK','proposals',coalesce((select jsonb_agg(jsonb_build_object('id',p.id,'groupCode',g.code,'mode',p.mode,'rows',jsonb_array_length(p.preview->'rows'),'submittedAt',p.submitted_at) order by p.submitted_at) from public.leader_roster_proposals p join public.groups g on g.id=p.group_id where p.status='PENDING'),'[]'::jsonb));
end $$;

revoke all on function public.create_leader_roster_proposal_preview(text,text,text,text,text,jsonb), public.submit_leader_roster_proposal(text,uuid), public.review_leader_roster_proposal(text,uuid,text,text), public.read_leader_roster_proposal_queue(text) from public;
grant execute on function public.create_leader_roster_proposal_preview(text,text,text,text,text,jsonb), public.submit_leader_roster_proposal(text,uuid), public.review_leader_roster_proposal(text,uuid,text,text), public.read_leader_roster_proposal_queue(text) to service_role;
