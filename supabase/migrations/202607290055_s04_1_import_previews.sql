create table public.import_jobs (
  id uuid primary key default gen_random_uuid(),
  created_by uuid not null references public.accounts(id),
  source_name text not null check (length(source_name) between 1 and 180),
  source_kind text not null check (source_kind in ('CSV','XLSX')),
  import_mode text not null check (import_mode in ('SNAPSHOT','DELTA')),
  source_hash text not null check (source_hash ~ '^[a-f0-9]{64}$'),
  parser_version text not null,
  schema_version text not null,
  created_at timestamptz not null default clock_timestamp()
);

create table public.import_previews (
  id uuid primary key default gen_random_uuid(),
  job_id uuid not null unique references public.import_jobs(id) on delete cascade,
  source_hash text not null check (source_hash ~ '^[a-f0-9]{64}$'),
  parser_version text not null,
  schema_version text not null,
  base_hash text not null,
  graph_hash text not null,
  preview jsonb not null,
  expires_at timestamptz not null,
  created_at timestamptz not null default clock_timestamp()
);

alter table public.import_jobs enable row level security;
alter table public.import_jobs force row level security;
alter table public.import_previews enable row level security;
alter table public.import_previews force row level security;
revoke all on public.import_jobs, public.import_previews from anon, authenticated, service_role;

create or replace function public.create_roster_import_preview(
  p_admin_token_hash text,
  p_source_name text,
  p_source_kind text,
  p_import_mode text,
  p_source_hash text,
  p_parser_version text,
  p_schema_version text,
  p_base_hash text,
  p_graph_hash text,
  p_preview jsonb
)
returns jsonb
language plpgsql
security definer
set search_path=public, pg_temp
as $$
declare
  v_session public.app_sessions%rowtype;
  v_role public.role_assignments%rowtype;
  v_job_id uuid;
  v_preview_id uuid;
begin
  select s.* into v_session from public.app_sessions s
  join public.authority_epochs e on e.account_id=s.account_id and e.epoch=s.authority_epoch
  where s.token_hash=p_admin_token_hash and s.revoked_at is null
    and s.idle_expires_at > clock_timestamp() and s.absolute_expires_at > clock_timestamp();
  select * into v_role from public.role_assignments
  where id=v_session.role_assignment_id and account_id=v_session.account_id and active;
  if v_session.id is null or v_role.id is null or v_role.role <> 'QUAN_TRI'
    or p_source_kind not in ('CSV','XLSX') or p_import_mode not in ('SNAPSHOT','DELTA')
    or p_source_hash !~ '^[a-f0-9]{64}$' then
    return jsonb_build_object('outcome','FORBIDDEN');
  end if;

  insert into public.import_jobs(created_by,source_name,source_kind,import_mode,source_hash,parser_version,schema_version)
  values(v_session.account_id,left(trim(p_source_name),180),p_source_kind,p_import_mode,p_source_hash,p_parser_version,p_schema_version)
  returning id into v_job_id;
  insert into public.import_previews(job_id,source_hash,parser_version,schema_version,base_hash,graph_hash,preview,expires_at)
  values(v_job_id,p_source_hash,p_parser_version,p_schema_version,p_base_hash,p_graph_hash,p_preview,clock_timestamp()+interval '30 minutes')
  returning id into v_preview_id;
  perform public.record_audit_event(v_session.account_id,null,v_role.context_key,'SERVER',null,null,'roster-import','CREATE_PREVIEW','', 'SUCCESS',jsonb_build_object('job_id',v_job_id,'preview_id',v_preview_id,'source_hash',p_source_hash,'mode',p_import_mode));
  return jsonb_build_object('outcome','PREVIEW_CREATED','previewId',v_preview_id,'expiresAt',clock_timestamp()+interval '30 minutes');
end $$;

revoke all on function public.create_roster_import_preview(text,text,text,text,text,text,text,text,text,jsonb) from public;
grant execute on function public.create_roster_import_preview(text,text,text,text,text,text,text,text,text,jsonb) to service_role;
