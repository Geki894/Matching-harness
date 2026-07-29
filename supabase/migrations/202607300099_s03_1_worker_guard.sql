create table public.worker_invocation_nonces (
  nonce_hash text primary key check (nonce_hash ~ '^[a-f0-9]{64}$'),
  worker_kind text not null check (worker_kind in ('OUTBOX')),
  invoked_at timestamptz not null,
  expires_at timestamptz not null,
  created_at timestamptz not null default clock_timestamp()
);

create table public.worker_leases (
  worker_kind text primary key check (worker_kind in ('OUTBOX')),
  lease_token uuid not null,
  lease_until timestamptz not null,
  updated_at timestamptz not null default clock_timestamp()
);

alter table public.worker_invocation_nonces enable row level security;
alter table public.worker_invocation_nonces force row level security;
alter table public.worker_leases enable row level security;
alter table public.worker_leases force row level security;
revoke all on public.worker_invocation_nonces, public.worker_leases from anon, authenticated, service_role;

create or replace function public.claim_outbox_worker(
  p_nonce_hash text,
  p_invoked_at timestamptz,
  p_lease_seconds integer default 60
)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_token uuid := gen_random_uuid();
begin
  if p_nonce_hash !~ '^[a-f0-9]{64}$'
    or p_lease_seconds not between 15 and 300
    or p_invoked_at < clock_timestamp() - interval '5 minutes'
    or p_invoked_at > clock_timestamp() + interval '1 minute' then
    return jsonb_build_object('outcome', 'FORBIDDEN');
  end if;

  delete from public.worker_invocation_nonces where expires_at <= clock_timestamp();
  insert into public.worker_invocation_nonces(nonce_hash, worker_kind, invoked_at, expires_at)
  values (p_nonce_hash, 'OUTBOX', p_invoked_at, clock_timestamp() + interval '10 minutes')
  on conflict do nothing;
  if not found then
    return jsonb_build_object('outcome', 'REPLAY');
  end if;

  insert into public.worker_leases(worker_kind, lease_token, lease_until)
  values ('OUTBOX', v_token, clock_timestamp() + make_interval(secs => p_lease_seconds))
  on conflict (worker_kind) do update
    set lease_token = excluded.lease_token,
        lease_until = excluded.lease_until,
        updated_at = clock_timestamp()
    where public.worker_leases.lease_until <= clock_timestamp();

  if not found then
    return jsonb_build_object('outcome', 'OVERLAP');
  end if;

  return jsonb_build_object('outcome', 'LEASED', 'leaseToken', v_token);
end
$$;

create or replace function public.release_outbox_worker(p_lease_token uuid)
returns text
language plpgsql
security definer
set search_path = public, pg_temp
as $$
begin
  update public.worker_leases
  set lease_until = clock_timestamp(), updated_at = clock_timestamp()
  where worker_kind = 'OUTBOX' and lease_token = p_lease_token;
  return case when found then 'RELEASED' else 'FORBIDDEN' end;
end
$$;

revoke all on function public.claim_outbox_worker(text, timestamptz, integer) from public;
revoke all on function public.release_outbox_worker(uuid) from public;
grant execute on function public.claim_outbox_worker(text, timestamptz, integer) to service_role;
grant execute on function public.release_outbox_worker(uuid) to service_role;
