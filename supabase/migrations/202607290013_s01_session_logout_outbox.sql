create table public.outbox_messages (
  id uuid primary key default gen_random_uuid(),
  topic text not null check (topic ~ '^[a-z][a-z0-9._-]{2,100}$'),
  aggregate_type text not null check (aggregate_type ~ '^[a-z][a-z0-9._-]{2,80}$'),
  aggregate_id uuid not null,
  causation_id uuid not null,
  idempotency_key text not null unique check (length(idempotency_key) between 8 and 180),
  payload jsonb not null default '{}'::jsonb check (jsonb_typeof(payload) = 'object'),
  status text not null default 'PENDING' check (status in ('PENDING', 'LEASED', 'DELIVERED', 'DEAD')),
  attempt_count integer not null default 0 check (attempt_count >= 0),
  generation integer not null default 1 check (generation > 0),
  available_at timestamptz not null default clock_timestamp(),
  lease_until timestamptz,
  delivered_at timestamptz,
  created_at timestamptz not null default clock_timestamp(),
  updated_at timestamptz not null default clock_timestamp()
);
create index outbox_due_idx on public.outbox_messages(status, available_at) where status in ('PENDING', 'LEASED');
alter table public.outbox_messages enable row level security;
alter table public.outbox_messages force row level security;
revoke all on public.outbox_messages from anon, authenticated, service_role;

create or replace function public.revoke_current_app_session(p_token_hash text)
returns text language plpgsql security definer set search_path = public, pg_temp as $$
declare v public.app_sessions%rowtype;
begin
  select * into v from public.app_sessions where token_hash = p_token_hash and revoked_at is null for update;
  if v.id is null then return 'FORBIDDEN'; end if;
  update public.app_sessions set revoked_at = clock_timestamp(), revoke_reason = 'USER_LOGOUT' where id = v.id;
  perform public.record_audit_event(v.account_id, null, v.context_key, 'SERVER', null, null, 'session', 'LOGOUT', '', 'SUCCESS', '{}');
  return 'REVOKED';
end $$;

create or replace function public.revoke_all_app_sessions(p_token_hash text)
returns text language plpgsql security definer set search_path = public, pg_temp as $$
declare v public.app_sessions%rowtype;
begin
  select * into v from public.app_sessions where token_hash = p_token_hash and revoked_at is null for update;
  if v.id is null then return 'FORBIDDEN'; end if;
  perform pg_advisory_xact_lock(hashtextextended(v.account_id::text, 0));
  update public.app_sessions set revoked_at = clock_timestamp(), revoke_reason = 'USER_LOGOUT_ALL' where account_id = v.account_id and revoked_at is null;
  perform public.record_audit_event(v.account_id, null, v.context_key, 'SERVER', null, null, 'session', 'LOGOUT_ALL', '', 'SUCCESS', '{}');
  return 'REVOKED_ALL';
end $$;

create or replace function public.enqueue_outbox_message(p_topic text, p_aggregate_type text, p_aggregate_id uuid, p_causation_id uuid, p_idempotency_key text, p_payload jsonb default '{}'::jsonb)
returns uuid language plpgsql security definer set search_path = public, pg_temp as $$
declare v_id uuid;
begin
  if p_topic !~ '^[a-z][a-z0-9._-]{2,100}$' or p_aggregate_type !~ '^[a-z][a-z0-9._-]{2,80}$'
    or length(p_idempotency_key) not between 8 and 180 or jsonb_typeof(p_payload) <> 'object' then raise exception 'INVALID_OUTBOX_MESSAGE'; end if;
  insert into public.outbox_messages(topic, aggregate_type, aggregate_id, causation_id, idempotency_key, payload)
  values (p_topic, p_aggregate_type, p_aggregate_id, p_causation_id, p_idempotency_key, p_payload - 'email' - 'token' - 'otp')
  on conflict(idempotency_key) do update set updated_at = public.outbox_messages.updated_at returning id into v_id;
  return v_id;
end $$;

revoke all on function public.revoke_current_app_session(text), public.revoke_all_app_sessions(text) from public;
revoke all on function public.enqueue_outbox_message(text, text, uuid, uuid, text, jsonb) from public;
grant execute on function public.revoke_current_app_session(text), public.revoke_all_app_sessions(text) to service_role;
grant execute on function public.enqueue_outbox_message(text, text, uuid, uuid, text, jsonb) to service_role;
