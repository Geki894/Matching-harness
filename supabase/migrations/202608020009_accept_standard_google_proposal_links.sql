create or replace function public.is_supported_proposal_url(p_url text)
returns boolean
language sql
immutable
as $$
  select nullif(trim(coalesce(p_url, '')), '') is null
    or trim(p_url) ~ '^https://drive\\.google\\.com/file/d/[^/?#]+([/?#].*)?$'
    or trim(p_url) ~ '^https://docs\\.google\\.com/document/d/[^/?#]+([/?#].*)?$'
    or trim(p_url) ~ '^https://drive\\.google\\.com/(open|uc)\\?([^#]*&)?id=[^&#]+'
$$;

create or replace function public.create_matching_request_draft(
  p_token_hash text,
  p_title text,
  p_domain_code text,
  p_description text,
  p_requested_participant_type text,
  p_proposal_url text,
  p_supported_modes text[]
)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_group_id uuid;
  v_project_id uuid;
  v_request_id uuid;
begin
  v_group_id := public.authorized_group_for_session(p_token_hash);
  if v_group_id is null
    or length(trim(p_title)) not between 3 and 160
    or length(trim(p_description)) not between 10 and 2000
    or p_requested_participant_type not in ('MENTOR', 'INVESTOR')
    or not exists (select 1 from public.taxonomy_nodes where code = p_domain_code and active)
    or cardinality(p_supported_modes) < 1
    or not (p_supported_modes <@ array['TRUC_TIEP', 'TRUC_TUYEN']::text[])
    or not public.is_supported_proposal_url(p_proposal_url) then
    return jsonb_build_object('outcome', 'INVALID_DRAFT');
  end if;

  insert into public.projects(
    leader_account_id, group_id, title, domain_code, description, proposal_url,
    requested_participant_type, supported_modes
  )
  select leader_account_id, v_group_id, trim(p_title), p_domain_code,
    trim(p_description), nullif(trim(p_proposal_url), ''),
    p_requested_participant_type, p_supported_modes
  from public.groups
  where id = v_group_id
  returning id into v_project_id;

  insert into public.matching_requests(project_id, group_id, status)
  values (v_project_id, v_group_id, 'DRAFT')
  returning id into v_request_id;
  perform public.record_audit_event(
    null, null, 'group', 'SERVER', null, null, 'matching-request',
    'CREATE_DRAFT', '', 'SUCCESS', jsonb_build_object('request_id', v_request_id)
  );
  return jsonb_build_object('outcome', 'CREATED', 'requestId', v_request_id, 'version', 1);
end
$$;

create or replace function public.update_matching_request_draft(
  p_token_hash text,
  p_request_id uuid,
  p_expected_version integer,
  p_title text,
  p_description text,
  p_proposal_url text,
  p_supported_modes text[]
)
returns text
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_group_id uuid;
  v public.matching_requests%rowtype;
begin
  v_group_id := public.authorized_group_for_session(p_token_hash);
  select * into v from public.matching_requests where id = p_request_id for update;
  if v_group_id is null
    or v.id is null
    or v.group_id <> v_group_id
    or v.status <> 'DRAFT'
    or v.version <> p_expected_version
    or length(trim(p_title)) not between 3 and 160
    or length(trim(p_description)) not between 10 and 2000
    or cardinality(p_supported_modes) < 1
    or not (p_supported_modes <@ array['TRUC_TIEP', 'TRUC_TUYEN']::text[])
    or not public.is_supported_proposal_url(p_proposal_url) then
    return 'DRAFT_STALE_OR_INVALID';
  end if;
  update public.projects
  set title = trim(p_title),
      description = trim(p_description),
      proposal_url = nullif(trim(p_proposal_url), ''),
      supported_modes = p_supported_modes
  where id = v.project_id;
  update public.matching_requests
  set version = version + 1, updated_at = clock_timestamp()
  where id = v.id;
  return 'UPDATED';
end
$$;

revoke all on function public.is_supported_proposal_url(text) from public;
grant execute on function public.create_matching_request_draft(text, text, text, text, text, text, text[]) to service_role;
grant execute on function public.update_matching_request_draft(text, uuid, integer, text, text, text, text[]) to service_role;
