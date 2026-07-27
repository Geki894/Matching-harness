create table public.audit_events (
  id bigint generated always as identity primary key,
  actor_account_id uuid references public.accounts(id) on delete set null,
  subject_account_id uuid references public.accounts(id) on delete set null,
  context_key text,
  assurance text not null default 'SERVER',
  correlation_id uuid not null default gen_random_uuid(),
  idempotency_key text,
  source text not null,
  action text not null,
  reason text,
  result text not null check (result in ('SUCCESS', 'DENIED', 'FAILED')),
  safe_detail jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default clock_timestamp()
);
create index audit_events_correlation_idx on public.audit_events(correlation_id, created_at);
create index audit_events_actor_idx on public.audit_events(actor_account_id, created_at desc);

alter table public.audit_events enable row level security;
alter table public.audit_events force row level security;
revoke all on public.audit_events from anon, authenticated, service_role;

create or replace function public.audit_events_immutable()
returns trigger language plpgsql security definer set search_path = public, pg_temp as $$
begin
  raise exception 'AUDIT_APPEND_ONLY';
end $$;
create trigger audit_events_no_update before update or delete on public.audit_events
  for each row execute function public.audit_events_immutable();

create or replace function public.record_audit_event(
  p_actor_account_id uuid,
  p_subject_account_id uuid,
  p_context_key text,
  p_assurance text,
  p_correlation_id uuid,
  p_idempotency_key text,
  p_source text,
  p_action text,
  p_reason text,
  p_result text,
  p_safe_detail jsonb default '{}'::jsonb
) returns bigint language plpgsql security definer set search_path = public, pg_temp as $$
declare v_id bigint;
begin
  if p_source = '' or p_action = '' or p_result not in ('SUCCESS','DENIED','FAILED')
     or coalesce(jsonb_typeof(p_safe_detail), 'object') <> 'object' then
    raise exception 'INVALID_AUDIT_EVENT';
  end if;
  insert into public.audit_events(
    actor_account_id,subject_account_id,context_key,assurance,correlation_id,idempotency_key,
    source,action,reason,result,safe_detail
  ) values (
    p_actor_account_id,p_subject_account_id,p_context_key,coalesce(nullif(p_assurance,''),'SERVER'),
    coalesce(p_correlation_id,gen_random_uuid()),nullif(p_idempotency_key,''),p_source,p_action,
    nullif(p_reason,''),p_result,p_safe_detail - 'email' - 'token' - 'password' - 'otp'
  ) returning id into v_id;
  return v_id;
end $$;

create or replace function public.read_audit_events(
  p_actor_account_id uuid,
  p_purpose text,
  p_limit integer default 50
) returns table(id bigint, action text, result text, reason text, created_at timestamptz, correlation_id uuid)
language plpgsql security definer set search_path = public, pg_temp as $$
begin
  if coalesce(trim(p_purpose),'') = '' or p_limit not between 1 and 100 then
    perform public.record_audit_event(p_actor_account_id,null,null,'SERVER',null,null,'audit-reader','AUDIT_READ','MISSING_OR_EXCESSIVE_SCOPE','DENIED','{}'::jsonb);
    return;
  end if;
  perform public.record_audit_event(p_actor_account_id,null,null,'SERVER',null,null,'audit-reader','AUDIT_READ','', 'SUCCESS',jsonb_build_object('purpose',left(p_purpose,80)));
  return query
    select e.id,e.action,e.result,e.reason,e.created_at,e.correlation_id
    from public.audit_events e
    where e.actor_account_id is not distinct from p_actor_account_id
    order by e.created_at desc
    limit p_limit;
end $$;

revoke all on function public.record_audit_event(uuid,uuid,text,text,uuid,text,text,text,text,text,jsonb) from public;
revoke all on function public.read_audit_events(uuid,text,integer) from public;
grant execute on function public.record_audit_event(uuid,uuid,text,text,uuid,text,text,text,text,text,jsonb) to service_role;
grant execute on function public.read_audit_events(uuid,text,integer) to service_role;
