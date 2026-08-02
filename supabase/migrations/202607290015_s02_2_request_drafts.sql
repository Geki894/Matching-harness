alter table public.projects
  add column group_id uuid references public.groups(id),
  add column requested_participant_type text check (requested_participant_type in ('MENTOR', 'INVESTOR')),
  add column supported_modes text[] not null default array['TRUC_TIEP']::text[],
  add column proposal_acknowledged_at timestamptz;

alter table public.matching_requests
  add column group_id uuid references public.groups(id),
  add column withdrawal_reason text,
  add column proposal_declaration_id uuid;

create index matching_requests_group_idx on public.matching_requests(group_id, updated_at desc);

create or replace function public.authorized_group_for_session(p_token_hash text)
returns uuid language plpgsql security definer set search_path = public, pg_temp as $$
declare v_group_id uuid;
begin
  select g.id into v_group_id
  from public.app_sessions s
  join public.authority_epochs e on e.account_id=s.account_id and e.epoch=s.authority_epoch
  join public.role_assignments r on r.id=s.role_assignment_id and r.account_id=s.account_id and r.active and r.role='GROUP_LEADER'
  join public.groups g on g.leader_account_id=s.account_id and g.active
  where s.token_hash=p_token_hash and s.revoked_at is null and s.idle_expires_at>clock_timestamp() and s.absolute_expires_at>clock_timestamp()
  limit 1;
  return v_group_id;
end $$;

create or replace function public.create_matching_request_draft(
  p_token_hash text, p_title text, p_domain_code text, p_description text,
  p_requested_participant_type text, p_proposal_url text, p_supported_modes text[]
) returns jsonb language plpgsql security definer set search_path = public, pg_temp as $$
declare v_group_id uuid; v_project_id uuid; v_request_id uuid;
begin
  v_group_id := public.authorized_group_for_session(p_token_hash);
  if v_group_id is null or length(trim(p_title)) not between 3 and 160
    or length(trim(p_description)) not between 10 and 2000
    or p_requested_participant_type not in ('MENTOR','INVESTOR')
    or not exists(select 1 from public.taxonomy_nodes where code=p_domain_code and active)
    or cardinality(p_supported_modes) < 1 or not (p_supported_modes <@ array['TRUC_TIEP','TRUC_TUYEN']::text[])
    or (nullif(trim(coalesce(p_proposal_url,'')),'') is not null and p_proposal_url !~ '^https://drive\.google\.com/file/d/[^/?#]+')
    or coalesce(p_proposal_url,'') ~ '^https://docs\.google\.com/' then
    return jsonb_build_object('outcome','INVALID_DRAFT');
  end if;
  insert into public.projects(leader_account_id,group_id,title,domain_code,description,proposal_url,requested_participant_type,supported_modes)
  select leader_account_id,v_group_id,trim(p_title),p_domain_code,trim(p_description),nullif(trim(p_proposal_url),''),p_requested_participant_type,p_supported_modes
  from public.groups where id=v_group_id returning id into v_project_id;
  insert into public.matching_requests(project_id,group_id,status) values(v_project_id,v_group_id,'DRAFT') returning id into v_request_id;
  perform public.record_audit_event(null,null,'group','SERVER',null,null,'matching-request','CREATE_DRAFT','', 'SUCCESS',jsonb_build_object('request_id',v_request_id));
  return jsonb_build_object('outcome','CREATED','requestId',v_request_id,'version',1);
end $$;

create or replace function public.update_matching_request_draft(
  p_token_hash text, p_request_id uuid, p_expected_version integer, p_title text,
  p_description text, p_proposal_url text, p_supported_modes text[]
) returns text language plpgsql security definer set search_path = public, pg_temp as $$
declare v_group_id uuid; v public.matching_requests%rowtype;
begin
  v_group_id := public.authorized_group_for_session(p_token_hash);
  select * into v from public.matching_requests where id=p_request_id for update;
  if v_group_id is null or v.id is null or v.group_id<>v_group_id or v.status<>'DRAFT' or v.version<>p_expected_version
    or length(trim(p_title)) not between 3 and 160 or length(trim(p_description)) not between 10 and 2000
    or cardinality(p_supported_modes)<1 or not (p_supported_modes <@ array['TRUC_TIEP','TRUC_TUYEN']::text[])
    or (nullif(trim(coalesce(p_proposal_url,'')),'') is not null and p_proposal_url !~ '^https://drive\.google\.com/file/d/[^/?#]+')
    or coalesce(p_proposal_url,'') ~ '^https://docs\.google\.com/' then return 'DRAFT_STALE_OR_INVALID'; end if;
  update public.projects set title=trim(p_title),description=trim(p_description),proposal_url=nullif(trim(p_proposal_url),''),supported_modes=p_supported_modes where id=v.project_id;
  update public.matching_requests set version=version+1,updated_at=clock_timestamp() where id=v.id;
  return 'UPDATED';
end $$;

revoke all on function public.authorized_group_for_session(text), public.create_matching_request_draft(text,text,text,text,text,text,text[]), public.update_matching_request_draft(text,uuid,integer,text,text,text,text[]) from public;
grant execute on function public.authorized_group_for_session(text), public.create_matching_request_draft(text,text,text,text,text,text,text[]), public.update_matching_request_draft(text,uuid,integer,text,text,text,text[]) to service_role;
