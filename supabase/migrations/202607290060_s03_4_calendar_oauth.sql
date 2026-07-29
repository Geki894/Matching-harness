create table public.provider_credentials (
  id uuid primary key default gen_random_uuid(),
  provider text not null unique check (provider = 'GOOGLE_CALENDAR_CENTRAL'),
  organizer_email text not null,
  refresh_token_ciphertext text not null,
  scopes text[] not null,
  status text not null default 'CONNECTED' check (status in ('CONNECTED', 'REVOKED')),
  created_at timestamptz not null default clock_timestamp(),
  updated_at timestamptz not null default clock_timestamp()
);

create table public.calendar_capability_evidence (
  id uuid primary key default gen_random_uuid(),
  check_name text not null,
  outcome text not null check (outcome in ('PASS', 'FAIL', 'UNAVAILABLE')),
  reason text not null check (length(reason) between 1 and 500),
  created_at timestamptz not null default clock_timestamp()
);

alter table public.provider_credentials enable row level security;
alter table public.provider_credentials force row level security;
alter table public.calendar_capability_evidence enable row level security;
alter table public.calendar_capability_evidence force row level security;
revoke all on public.provider_credentials, public.calendar_capability_evidence from anon, authenticated, service_role;

create or replace function public.store_central_calendar_credential(
  p_organizer_email text,
  p_refresh_token_ciphertext text,
  p_scopes text[]
) returns text language plpgsql security definer set search_path=public, pg_temp as $$
begin
  if lower(trim(p_organizer_email)) !~ '^\S+@\S+\.\S+$'
    or length(trim(p_refresh_token_ciphertext)) < 40
    or not ('https://www.googleapis.com/auth/calendar.events.owned' = any(p_scopes)) then
    return 'INVALID_CREDENTIAL';
  end if;
  insert into public.provider_credentials(provider, organizer_email, refresh_token_ciphertext, scopes)
  values ('GOOGLE_CALENDAR_CENTRAL', lower(trim(p_organizer_email)), p_refresh_token_ciphertext, p_scopes)
  on conflict (provider) do update set organizer_email = excluded.organizer_email,
    refresh_token_ciphertext = excluded.refresh_token_ciphertext, scopes = excluded.scopes,
    status = 'CONNECTED', updated_at = clock_timestamp();
  insert into public.calendar_capability_evidence(check_name, outcome, reason)
  values ('oauth_authorization', 'UNAVAILABLE', 'Đã cấp quyền OAuth; chưa chạy kiểm tra tạo Google Meet.');
  insert into public.integration_gate_results(gate_name, outcome, reason)
  values ('GATE-CAL-01', 'UNAVAILABLE', 'Đã cấp quyền OAuth; chưa chạy kiểm tra tạo Google Meet.')
  on conflict (gate_name) do update set outcome = excluded.outcome, reason = excluded.reason, updated_at = clock_timestamp();
  return 'STORED';
end $$;

create or replace function public.read_central_calendar_credential()
returns jsonb language plpgsql security definer set search_path=public, pg_temp as $$
declare v public.provider_credentials%rowtype;
begin
  select * into v from public.provider_credentials where provider = 'GOOGLE_CALENDAR_CENTRAL' and status = 'CONNECTED';
  if v.id is null then return jsonb_build_object('outcome', 'UNAVAILABLE'); end if;
  return jsonb_build_object('outcome', 'CONNECTED', 'organizerEmail', v.organizer_email,
    'refreshTokenCiphertext', v.refresh_token_ciphertext, 'scopes', v.scopes);
end $$;

create or replace function public.record_calendar_capability_result(p_outcome text, p_reason text)
returns text language plpgsql security definer set search_path=public, pg_temp as $$
begin
  if p_outcome not in ('PASS', 'FAIL', 'UNAVAILABLE') or length(trim(p_reason)) not between 1 and 500 then return 'INVALID'; end if;
  insert into public.calendar_capability_evidence(check_name, outcome, reason)
  values ('central_calendar_meet_smoke', p_outcome, left(trim(p_reason), 500));
  insert into public.integration_gate_results(gate_name, outcome, reason)
  values ('GATE-CAL-01', p_outcome, left(trim(p_reason), 500))
  on conflict (gate_name) do update set outcome = excluded.outcome, reason = excluded.reason, updated_at = clock_timestamp();
  return 'RECORDED';
end $$;

revoke all on function public.store_central_calendar_credential(text, text, text[]) from public;
revoke all on function public.read_central_calendar_credential() from public;
revoke all on function public.record_calendar_capability_result(text, text) from public;
grant execute on function public.store_central_calendar_credential(text, text, text[]) to service_role;
grant execute on function public.read_central_calendar_credential() to service_role;
grant execute on function public.record_calendar_capability_result(text, text) to service_role;
