alter table public.import_jobs
  add column import_scope text not null default 'ROSTER'
  check (import_scope in ('ROSTER', 'PROFESSIONAL'));

create table public.professional_import_components (
  id uuid primary key default gen_random_uuid(),
  preview_id uuid not null references public.import_previews(id) on delete cascade,
  component_key text not null,
  outcome text not null check (outcome in ('APPLIED', 'REJECTED')),
  detail text,
  created_at timestamptz not null default clock_timestamp(),
  unique(preview_id, component_key)
);
alter table public.professional_import_components enable row level security;
alter table public.professional_import_components force row level security;
revoke all on public.professional_import_components from anon, authenticated, service_role;

create or replace function public.create_professional_import_preview(p_admin_token_hash text, p_source_name text, p_source_kind text, p_source_hash text, p_parser_version text, p_schema_version text, p_base_hash text, p_graph_hash text, p_preview jsonb)
returns jsonb language plpgsql security definer set search_path=public, pg_temp as $$
declare v_actor record; v_job_id uuid; v_preview_id uuid;
begin
  select * into v_actor from public.admin_config_actor(p_admin_token_hash);
  if v_actor.account_id is null or p_source_kind not in ('CSV','XLSX') or p_source_hash !~ '^[a-f0-9]{64}$' or jsonb_typeof(p_preview) <> 'object' then return jsonb_build_object('outcome','FORBIDDEN'); end if;
  insert into public.import_jobs(created_by,source_name,source_kind,import_mode,source_hash,parser_version,schema_version,import_scope)
  values(v_actor.account_id,left(trim(p_source_name),180),p_source_kind,'SNAPSHOT',p_source_hash,p_parser_version,p_schema_version,'PROFESSIONAL') returning id into v_job_id;
  insert into public.import_previews(job_id,source_hash,parser_version,schema_version,base_hash,graph_hash,preview,expires_at)
  values(v_job_id,p_source_hash,p_parser_version,p_schema_version,p_base_hash,p_graph_hash,p_preview,clock_timestamp()+interval '30 minutes') returning id into v_preview_id;
  perform public.record_audit_event(v_actor.account_id,null,v_actor.context_key,'SERVER',null,null,'professional-import','CREATE_PREVIEW','', 'SUCCESS',jsonb_build_object('preview_id',v_preview_id,'source_hash',p_source_hash));
  return jsonb_build_object('outcome','PREVIEW_CREATED','previewId',v_preview_id,'expiresAt',clock_timestamp()+interval '30 minutes');
end $$;

create or replace function public.apply_professional_import_component(p_admin_token_hash text, p_preview_id uuid, p_component_key text, p_invitation_token_hash text)
returns jsonb language plpgsql security definer set search_path=public, pg_temp as $$
declare v_actor record; v_preview public.import_previews%rowtype; v_job public.import_jobs%rowtype; v_row jsonb; v_result jsonb; v_email text; v_role text;
begin
  select * into v_actor from public.admin_config_actor(p_admin_token_hash);
  if v_actor.account_id is null or p_invitation_token_hash !~ '^[a-f0-9]{64}$' then return jsonb_build_object('outcome','FORBIDDEN'); end if;
  select * into v_preview from public.import_previews where id=p_preview_id for update; select * into v_job from public.import_jobs where id=v_preview.job_id;
  if v_preview.id is null or v_job.import_scope <> 'PROFESSIONAL' or v_preview.expires_at <= clock_timestamp() then return jsonb_build_object('outcome','PREVIEW_EXPIRED'); end if;
  if exists(select 1 from public.professional_import_components where preview_id=p_preview_id and component_key=p_component_key and outcome='APPLIED') then return jsonb_build_object('outcome','ALREADY_APPLIED'); end if;
  if exists(select 1 from jsonb_array_elements(coalesce(v_preview.preview->'issues','[]'::jsonb)) i where i->>'componentKey'=p_component_key) then
    insert into public.professional_import_components(preview_id,component_key,outcome,detail) values(p_preview_id,p_component_key,'REJECTED','VALIDATION_ERROR') on conflict(preview_id,component_key) do nothing;
    return jsonb_build_object('outcome','VALIDATION_ERROR');
  end if;
  select value into v_row from jsonb_array_elements(v_preview.preview->'rows') where value->>'componentKey'=p_component_key limit 1;
  if v_row is null then return jsonb_build_object('outcome','COMPONENT_NOT_IN_PREVIEW'); end if;
  v_email:=v_row->>'email'; v_role:=v_row->>'role'; perform pg_advisory_xact_lock(hashtextextended(v_email || ':' || v_role,47));
  v_result:=public.create_professional_preapproval_invitation(p_admin_token_hash,v_email,v_role,jsonb_build_object('display_name',v_row->>'display_name','organization',v_row->>'organization','title',v_row->>'title','bio',v_row->>'bio','interests',v_row->>'interests','evidence_url',v_row->>'evidence_url'),p_invitation_token_hash);
  if v_result->>'outcome'='PENDING_DELIVERY' then
    insert into public.professional_import_components(preview_id,component_key,outcome) values(p_preview_id,p_component_key,'APPLIED') on conflict(preview_id,component_key) do nothing;
  else
    insert into public.professional_import_components(preview_id,component_key,outcome,detail) values(p_preview_id,p_component_key,'REJECTED',v_result->>'outcome') on conflict(preview_id,component_key) do nothing;
  end if;
  return v_result || jsonb_build_object('componentKey',p_component_key);
end $$;

revoke all on function public.create_professional_import_preview(text,text,text,text,text,text,text,text,jsonb) from public;
revoke all on function public.apply_professional_import_component(text,uuid,text,text) from public;
grant execute on function public.create_professional_import_preview(text,text,text,text,text,text,text,text,jsonb) to service_role;
grant execute on function public.apply_professional_import_component(text,uuid,text,text) to service_role;
