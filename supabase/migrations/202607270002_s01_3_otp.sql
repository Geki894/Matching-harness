create table public.auth_pending_flows (
  id uuid primary key default gen_random_uuid(),
  email text not null,
  otp_hash text not null check (otp_hash ~ '^[a-f0-9]{64}$'),
  expires_at timestamptz not null default (clock_timestamp() + interval '10 minutes'),
  verify_attempts integer not null default 0 check (verify_attempts between 0 and 5),
  consumed_at timestamptz,
  invalidated_at timestamptz,
  created_at timestamptz not null default clock_timestamp()
);
alter table public.auth_pending_flows enable row level security;
alter table public.auth_pending_flows force row level security;
revoke all on public.auth_pending_flows from anon, authenticated, service_role;
create index auth_pending_flows_email_created_at_idx on public.auth_pending_flows (email, created_at desc);

create or replace function public.issue_course_otp(p_email text, p_otp_hash text)
returns text language plpgsql security definer set search_path = public, pg_temp as $$
declare v_count integer;
begin
  select count(*) into v_count from public.auth_pending_flows where email=lower(trim(p_email)) and created_at >= clock_timestamp() - interval '60 minutes';
  if v_count >= 5 then return 'RATE_LIMITED'; end if;
  update public.auth_pending_flows set invalidated_at=clock_timestamp() where email=lower(trim(p_email)) and consumed_at is null and invalidated_at is null;
  insert into public.auth_pending_flows(email,otp_hash) values(lower(trim(p_email)),p_otp_hash);
  return 'ISSUED';
end $$;
create or replace function public.verify_course_otp(p_email text, p_otp_hash text)
returns text language plpgsql security definer set search_path = public, pg_temp as $$
declare v_flow public.auth_pending_flows%rowtype;
begin
 if exists (select 1 from public.auth_pending_flows where email=lower(trim(p_email)) and otp_hash=p_otp_hash and (invalidated_at is not null or consumed_at is not null)) then return 'EXPIRED_OR_INVALID'; end if;
 select * into v_flow from public.auth_pending_flows where email=lower(trim(p_email)) and consumed_at is null and invalidated_at is null order by created_at desc limit 1 for update;
 if v_flow.id is null or v_flow.expires_at <= clock_timestamp() then return 'EXPIRED_OR_INVALID'; end if;
 if v_flow.verify_attempts >= 5 then return 'LOCKED'; end if;
 if v_flow.otp_hash <> p_otp_hash then update public.auth_pending_flows set verify_attempts=verify_attempts+1 where id=v_flow.id; return 'INVALID'; end if;
 update public.auth_pending_flows set consumed_at=clock_timestamp() where id=v_flow.id; return 'VERIFIED';
end $$;
revoke all on function public.issue_course_otp(text,text), public.verify_course_otp(text,text) from public;
