create table public.rate_limit_evidence (
  rate_key_hash text not null check (rate_key_hash ~ '^[a-f0-9]{64}$'),
  window_started_at timestamptz not null,
  attempts integer not null default 0 check (attempts > 0),
  expires_at timestamptz not null,
  created_at timestamptz not null default clock_timestamp(),
  primary key (rate_key_hash, window_started_at)
);

alter table public.rate_limit_evidence enable row level security;
alter table public.rate_limit_evidence force row level security;
revoke all on public.rate_limit_evidence from anon, authenticated, service_role;

create or replace function public.admit_pseudonymous_rate(
  p_rate_key_hash text,
  p_window_minutes integer default 10,
  p_max_attempts integer default 10
)
returns text
language plpgsql
security definer
set search_path=public, pg_temp
as $$
declare
  v_window timestamptz;
  v_attempts integer;
begin
  if p_rate_key_hash !~ '^[a-f0-9]{64}$'
    or p_window_minutes not between 1 and 60
    or p_max_attempts not between 1 and 100 then
    return 'DENIED';
  end if;

  delete from public.rate_limit_evidence where expires_at <= clock_timestamp();
  v_window := to_timestamp(
    floor(extract(epoch from clock_timestamp()) / (p_window_minutes * 60))
    * p_window_minutes * 60
  );

  insert into public.rate_limit_evidence(
    rate_key_hash,
    window_started_at,
    attempts,
    expires_at
  ) values (
    p_rate_key_hash,
    v_window,
    1,
    v_window + interval '24 hours'
  ) on conflict(rate_key_hash, window_started_at) do update
    set attempts = public.rate_limit_evidence.attempts + 1
    where public.rate_limit_evidence.attempts < p_max_attempts
  returning attempts into v_attempts;

  return case when v_attempts is null then 'DENIED' else 'ADMITTED' end;
end
$$;

revoke all on function public.admit_pseudonymous_rate(text, integer, integer) from public;
grant execute on function public.admit_pseudonymous_rate(text, integer, integer) to service_role;
