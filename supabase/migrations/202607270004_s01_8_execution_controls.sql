create table public.idempotency_executions (
  id uuid primary key default gen_random_uuid(),
  scope_key text not null,
  idempotency_key text not null,
  lease_expires_at timestamptz not null,
  completed_at timestamptz,
  result jsonb,
  created_at timestamptz not null default clock_timestamp(),
  unique(scope_key, idempotency_key)
);
create table public.provider_quota_buckets (
  bucket_date date primary key,
  auth_count integer not null default 0,
  lifecycle_count integer not null default 0,
  alert_count integer not null default 0,
  updated_at timestamptz not null default clock_timestamp()
);
alter table public.idempotency_executions enable row level security;
alter table public.provider_quota_buckets enable row level security;
alter table public.idempotency_executions force row level security;
alter table public.provider_quota_buckets force row level security;
revoke all on public.idempotency_executions, public.provider_quota_buckets from anon, authenticated, service_role;

create or replace function public.reserve_idempotency(p_scope_key text, p_idempotency_key text)
returns jsonb language plpgsql security definer set search_path = public, pg_temp as $$
declare v public.idempotency_executions%rowtype;
begin
  if coalesce(trim(p_scope_key),'')='' or coalesce(trim(p_idempotency_key),'')='' then return jsonb_build_object('outcome','INVALID'); end if;
  insert into public.idempotency_executions(scope_key,idempotency_key,lease_expires_at)
    values(p_scope_key,p_idempotency_key,clock_timestamp()+interval '5 minutes')
    on conflict(scope_key,idempotency_key) do nothing;
  select * into v from public.idempotency_executions where scope_key=p_scope_key and idempotency_key=p_idempotency_key for update;
  if v.completed_at is not null then return jsonb_build_object('outcome','REPLAY','result',v.result); end if;
  if v.created_at < clock_timestamp()-interval '5 minutes' then
    update public.idempotency_executions set lease_expires_at=clock_timestamp()+interval '5 minutes',created_at=clock_timestamp() where id=v.id;
  end if;
  return jsonb_build_object('outcome','EXECUTE','executionId',v.id);
end $$;
create or replace function public.complete_idempotency(p_execution_id uuid, p_result jsonb)
returns boolean language plpgsql security definer set search_path = public, pg_temp as $$
begin
  update public.idempotency_executions set completed_at=clock_timestamp(),result=p_result where id=p_execution_id and completed_at is null;
  return found;
end $$;
create or replace function public.admit_mail_quota(p_category text)
returns text language plpgsql security definer set search_path = public, pg_temp as $$
declare v public.provider_quota_buckets%rowtype; v_total integer; v_cap integer;
begin
  if p_category not in ('AUTH','LIFECYCLE','ALERT') then return 'DENIED'; end if;
  perform pg_advisory_xact_lock(hashtextextended(current_date::text,8));
  insert into public.provider_quota_buckets(bucket_date) values(current_date) on conflict do nothing;
  select * into v from public.provider_quota_buckets where bucket_date=current_date for update;
  v_total:=v.auth_count+v.lifecycle_count+v.alert_count;
  v_cap:=case p_category when 'AUTH' then 80 when 'LIFECYCLE' then 120 else 10 end;
  if v_total>=210 or (case p_category when 'AUTH' then v.auth_count when 'LIFECYCLE' then v.lifecycle_count else v.alert_count end)>=v_cap then return 'DENIED'; end if;
  update public.provider_quota_buckets set auth_count=auth_count+(p_category='AUTH')::int,lifecycle_count=lifecycle_count+(p_category='LIFECYCLE')::int,alert_count=alert_count+(p_category='ALERT')::int,updated_at=clock_timestamp() where bucket_date=current_date;
  return 'ADMITTED';
end $$;
revoke all on function public.reserve_idempotency(text,text), public.complete_idempotency(uuid,jsonb), public.admit_mail_quota(text) from public;
grant execute on function public.reserve_idempotency(text,text), public.complete_idempotency(uuid,jsonb), public.admit_mail_quota(text) to service_role;
