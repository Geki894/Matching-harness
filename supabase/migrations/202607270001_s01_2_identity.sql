create extension if not exists pgcrypto;
create extension if not exists dblink;

create table public.accounts (
  id uuid primary key default gen_random_uuid(),
  auth_user_id uuid not null unique,
  email text not null unique,
  created_at timestamptz not null default now()
);

create table public.authority_epochs (
  account_id uuid primary key references public.accounts(id) on delete cascade,
  epoch integer not null default 1 check (epoch > 0),
  updated_at timestamptz not null default now()
);

create table public.role_assignments (
  id uuid primary key default gen_random_uuid(),
  account_id uuid not null references public.accounts(id) on delete cascade,
  role text not null check (role in ('NHOM', 'MENTOR', 'NHA_DAU_TU', 'QUAN_TRI')),
  context_key text not null,
  active boolean not null default true,
  created_at timestamptz not null default now(),
  unique (account_id, role, context_key)
);

create table public.active_contexts (
  account_id uuid not null references public.accounts(id) on delete cascade,
  role_assignment_id uuid not null references public.role_assignments(id) on delete cascade,
  context_key text not null,
  updated_at timestamptz not null default now(),
  primary key (account_id, role_assignment_id)
);

create table public.app_sessions (
  id uuid primary key default gen_random_uuid(),
  account_id uuid not null references public.accounts(id) on delete cascade,
  role_assignment_id uuid not null references public.role_assignments(id) on delete cascade,
  context_key text not null,
  token_hash text not null unique check (token_hash ~ '^[a-f0-9]{64}$'),
  authority_epoch integer not null check (authority_epoch > 0),
  issued_at timestamptz not null default clock_timestamp(),
  last_seen_at timestamptz not null default clock_timestamp(),
  idle_expires_at timestamptz not null,
  absolute_expires_at timestamptz not null,
  revoked_at timestamptz,
  revoke_reason text,
  check (idle_expires_at <= absolute_expires_at)
);
create index app_sessions_live_by_account on public.app_sessions (account_id, issued_at) where revoked_at is null;

create table public.verified_login_proofs (
  id uuid primary key default gen_random_uuid(),
  email text not null,
  purpose text not null check (purpose = 'ORDINARY_LOGIN'),
  proof_hash text not null check (proof_hash ~ '^[a-f0-9]{64}$'),
  expires_at timestamptz not null default (clock_timestamp() + interval '10 minutes'),
  consumed_at timestamptz,
  created_at timestamptz not null default clock_timestamp()
);
create index verified_login_proofs_email_idx on public.verified_login_proofs (email, created_at desc);

create table public.identity_audit (
  id bigint generated always as identity primary key,
  account_id uuid references public.accounts(id) on delete set null,
  event_type text not null,
  safe_detail text not null,
  created_at timestamptz not null default now()
);

alter table public.accounts enable row level security;
alter table public.accounts force row level security;
alter table public.authority_epochs enable row level security;
alter table public.authority_epochs force row level security;
alter table public.role_assignments enable row level security;
alter table public.role_assignments force row level security;
alter table public.active_contexts enable row level security;
alter table public.active_contexts force row level security;
alter table public.app_sessions enable row level security;
alter table public.app_sessions force row level security;
alter table public.verified_login_proofs enable row level security;
alter table public.verified_login_proofs force row level security;
alter table public.identity_audit enable row level security;
alter table public.identity_audit force row level security;
revoke all on all tables in schema public from anon, authenticated;

create or replace function public.create_app_session(
  p_token_hash text,
  p_role_assignment_id uuid,
  p_context_key text,
  p_idle_minutes integer default 60,
  p_absolute_minutes integer default 480
) returns uuid
language plpgsql security definer set search_path = public, pg_temp as $$
declare
  v_auth_user_id uuid := auth.uid();
  v_account_id uuid;
  v_epoch integer;
  v_session_id uuid;
begin
  if p_token_hash !~ '^[a-f0-9]{64}$' or p_idle_minutes < 1 or p_absolute_minutes < p_idle_minutes then
    raise exception 'FORBIDDEN';
  end if;
  if v_auth_user_id is null then raise exception 'FORBIDDEN'; end if;
  select id into v_account_id from accounts where auth_user_id = v_auth_user_id;
  if v_account_id is null then raise exception 'FORBIDDEN'; end if;
  perform pg_advisory_xact_lock(hashtextextended(v_account_id::text, 0));
  select a.id, e.epoch into v_account_id, v_epoch
  from accounts a join authority_epochs e on e.account_id = a.id
  where a.auth_user_id = v_auth_user_id;
  if v_account_id is null or not exists (
    select 1 from role_assignments r
    where r.id = p_role_assignment_id and r.account_id = v_account_id and r.context_key = p_context_key and r.active
  ) then raise exception 'FORBIDDEN'; end if;
  insert into app_sessions (account_id, role_assignment_id, context_key, token_hash, authority_epoch, idle_expires_at, absolute_expires_at)
  values (v_account_id, p_role_assignment_id, p_context_key, p_token_hash, v_epoch,
    now() + make_interval(mins => p_idle_minutes), now() + make_interval(mins => p_absolute_minutes))
  returning id into v_session_id;
  with live as (
    select id, issued_at, count(*) over () as live_count
    from app_sessions where account_id = v_account_id and revoked_at is null
  ), oldest as (
    select id from live where live_count > 3 order by issued_at asc, id asc limit 1
  ) update app_sessions set revoked_at = now(), revoke_reason = 'ORDINARY_SESSION_LIMIT'
    where id in (select id from oldest);
  return v_session_id;
end $$;

create or replace function public.protected_identity_projection(
  p_token_hash text, p_requested_account_id uuid, p_context_key text
) returns table(outcome text, account_id uuid, context_key text, role text)
language plpgsql security definer set search_path = public, pg_temp as $$
begin
  return query
  select 'AUTHORIZED'::text, s.account_id, s.context_key, r.role
  from app_sessions s
  join authority_epochs e on e.account_id = s.account_id and e.epoch = s.authority_epoch
  join role_assignments r on r.id = s.role_assignment_id and r.account_id = s.account_id and r.active
  where s.token_hash = p_token_hash and s.account_id = p_requested_account_id and s.context_key = p_context_key
    and s.revoked_at is null and s.idle_expires_at > now() and s.absolute_expires_at > now();
  if found then return; end if;
  insert into identity_audit (event_type, safe_detail) values ('FORBIDDEN_SESSION_ACCESS', 'session/context rejected');
  return query select 'FORBIDDEN'::text, null::uuid, null::text, null::text;
end $$;

create or replace function public.protected_session_mutation(
  p_token_hash text, p_requested_account_id uuid, p_context_key text, p_expected_epoch integer
) returns text
language plpgsql security definer set search_path = public, pg_temp as $$
begin
  perform pg_advisory_xact_lock(hashtextextended(p_requested_account_id::text, 0));
  if exists (
    select 1 from app_sessions s
    join authority_epochs e on e.account_id = s.account_id and e.epoch = s.authority_epoch
    where s.token_hash = p_token_hash and s.account_id = p_requested_account_id and s.context_key = p_context_key
      and s.authority_epoch = p_expected_epoch and s.revoked_at is null
      and s.idle_expires_at > now() and s.absolute_expires_at > now()
  ) then
    insert into identity_audit (account_id, event_type, safe_detail) values (p_requested_account_id, 'AUTHORIZED_SESSION_MUTATION', format('epoch=%s', p_expected_epoch));
    return 'AUTHORIZED';
  end if;
  insert into identity_audit (account_id, event_type, safe_detail) values (p_requested_account_id, 'FORBIDDEN_SESSION_MUTATION', 'stale or foreign session rejected');
  return 'FORBIDDEN';
end $$;

create or replace function public.guard_server_adapter_entrypoint(p_entrypoint text) returns boolean
language plpgsql security definer set search_path = public, pg_temp as $$
begin
  if p_entrypoint in ('migration', 'worker-claim', 'provider-adapter-transition') then return true; end if;
  insert into identity_audit (event_type, safe_detail) values ('DENIED_SERVER_ADAPTER_ENTRYPOINT', 'raw domain access entrypoint denied');
  return false;
end $$;

create or replace function public.attempt_server_adapter_raw_read() returns text
language plpgsql security invoker set search_path = public, pg_temp as $$
begin
  begin
    perform 1 from public.accounts;
    return 'UNSAFE';
  exception when insufficient_privilege then
    insert into identity_audit (event_type, safe_detail) values ('DENIED_SERVICE_ROLE_RAW_ACCESS', 'service role raw domain table read denied');
    return 'FORBIDDEN';
  end;
end $$;

create or replace function public.bump_authority_epoch(p_account_id uuid) returns integer
language plpgsql security definer set search_path = public, pg_temp as $$
declare v_epoch integer;
begin
  perform pg_advisory_xact_lock(hashtextextended(p_account_id::text, 0));
  update authority_epochs set epoch = epoch + 1, updated_at = now() where account_id = p_account_id returning epoch into v_epoch;
  if v_epoch is null then raise exception 'FORBIDDEN'; end if;
  return v_epoch;
end $$;

revoke all on all tables in schema public from service_role;
revoke all on public.verified_login_proofs from anon, authenticated, service_role;
revoke all on function public.create_app_session(text, uuid, text, integer, integer) from public;
revoke all on function public.protected_identity_projection(text, uuid, text) from public;
revoke all on function public.protected_session_mutation(text, uuid, text, integer) from public;
revoke all on function public.guard_server_adapter_entrypoint(text) from public;
revoke all on function public.attempt_server_adapter_raw_read() from public;
revoke all on function public.bump_authority_epoch(uuid) from public;
grant execute on function public.create_app_session(text, uuid, text, integer, integer) to authenticated;
grant execute on function public.protected_identity_projection(text, uuid, text) to service_role;
grant execute on function public.protected_session_mutation(text, uuid, text, integer) to service_role;
grant execute on function public.guard_server_adapter_entrypoint(text) to authenticated;
grant execute on function public.attempt_server_adapter_raw_read() to service_role;
grant insert on public.identity_audit to service_role;

create or replace function public.record_verified_ordinary_proof(p_email text, p_proof_hash text)
returns uuid language plpgsql security definer set search_path = public, pg_temp as $$
declare v_id uuid;
begin
  if p_proof_hash !~ '^[a-f0-9]{64}$' then raise exception 'FORBIDDEN'; end if;
  insert into public.verified_login_proofs(email,purpose,proof_hash)
    values(lower(trim(p_email)),'ORDINARY_LOGIN',p_proof_hash) returning id into v_id;
  return v_id;
end $$;

create or replace function public.create_ordinary_session_from_proof(
  p_proof_id uuid, p_proof_hash text, p_role_assignment_id uuid, p_token_hash text
) returns jsonb language plpgsql security definer set search_path = public, pg_temp as $$
declare v_proof public.verified_login_proofs%rowtype; v_account public.accounts%rowtype; v_role public.role_assignments%rowtype; v_epoch integer;
begin
  select * into v_proof from public.verified_login_proofs where id=p_proof_id for update;
  if v_proof.id is null or v_proof.purpose <> 'ORDINARY_LOGIN' or v_proof.consumed_at is not null
     or v_proof.expires_at <= clock_timestamp() or v_proof.proof_hash <> p_proof_hash then return jsonb_build_object('outcome','FORBIDDEN'); end if;
  select * into v_account from public.accounts where email=v_proof.email;
  select * into v_role from public.role_assignments where id=p_role_assignment_id and account_id=v_account.id and active;
  if v_account.id is null or v_role.id is null or v_role.role='QUAN_TRI' or p_token_hash !~ '^[a-f0-9]{64}$' then return jsonb_build_object('outcome','FORBIDDEN'); end if;
  perform pg_advisory_xact_lock(hashtextextended(v_account.id::text,0));
  select epoch into v_epoch from public.authority_epochs where account_id=v_account.id;
  if v_epoch is null then return jsonb_build_object('outcome','FORBIDDEN'); end if;
  insert into public.app_sessions(account_id,role_assignment_id,context_key,token_hash,authority_epoch,idle_expires_at,absolute_expires_at)
    values(v_account.id,v_role.id,v_role.context_key,p_token_hash,v_epoch,clock_timestamp()+interval '24 hours',clock_timestamp()+interval '7 days');
  with live as (select id,issued_at,count(*) over () live_count from public.app_sessions where account_id=v_account.id and revoked_at is null),
       oldest as (select id from live where live_count>3 order by issued_at,id limit 1)
    update public.app_sessions set revoked_at=clock_timestamp(),revoke_reason='ORDINARY_SESSION_LIMIT' where id in (select id from oldest);
  delete from public.active_contexts where account_id=v_account.id;
  insert into public.active_contexts(account_id,role_assignment_id,context_key) values(v_account.id,v_role.id,v_role.context_key);
  update public.verified_login_proofs set consumed_at=clock_timestamp() where id=v_proof.id;
  insert into public.identity_audit(account_id,event_type,safe_detail) values(v_account.id,'OTP_SESSION_ISSUED','verified server-only OTP proof');
  return jsonb_build_object('outcome','AUTHORIZED','contextKey',v_role.context_key,'role',v_role.role);
end $$;
revoke all on function public.record_verified_ordinary_proof(text,text), public.create_ordinary_session_from_proof(uuid,text,uuid,text) from public;
grant execute on function public.record_verified_ordinary_proof(text,text), public.create_ordinary_session_from_proof(uuid,text,uuid,text) to service_role;

create or replace function public.resolve_ordinary_session(p_token_hash text)
returns jsonb language plpgsql security definer set search_path = public, pg_temp as $$
declare v_session public.app_sessions%rowtype; v_role public.role_assignments%rowtype;
begin
  select s.* into v_session from public.app_sessions s
  join public.authority_epochs e on e.account_id=s.account_id and e.epoch=s.authority_epoch
  where s.token_hash=p_token_hash and s.revoked_at is null and s.idle_expires_at>clock_timestamp() and s.absolute_expires_at>clock_timestamp()
  for update;
  if v_session.id is null then return jsonb_build_object('outcome','FORBIDDEN'); end if;
  select * into v_role from public.role_assignments where id=v_session.role_assignment_id and account_id=v_session.account_id and active;
  if v_role.id is null or v_role.role='QUAN_TRI' then return jsonb_build_object('outcome','FORBIDDEN'); end if;
  update public.app_sessions set last_seen_at=clock_timestamp(), idle_expires_at=least(absolute_expires_at,clock_timestamp()+interval '24 hours') where id=v_session.id;
  return jsonb_build_object('outcome','AUTHORIZED','contextKey',v_session.context_key,'role',v_role.role);
end $$;
revoke all on function public.resolve_ordinary_session(text) from public;
grant execute on function public.resolve_ordinary_session(text) to service_role;
