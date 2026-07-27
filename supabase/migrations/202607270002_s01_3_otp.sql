create table public.auth_pending_flows (
  id uuid primary key default gen_random_uuid(),
  email text not null,
  purpose text not null default 'ORDINARY_LOGIN' check (purpose = 'ORDINARY_LOGIN'),
  otp_hash text not null check (otp_hash ~ '^[a-f0-9]{64}$'),
  expires_at timestamptz not null default (clock_timestamp() + interval '10 minutes'),
  verify_attempts integer not null default 0 check (verify_attempts between 0 and 5),
  consumed_at timestamptz,
  verified_at timestamptz,
  invalidated_at timestamptz,
  created_at timestamptz not null default clock_timestamp()
);
alter table public.auth_pending_flows enable row level security;
alter table public.auth_pending_flows force row level security;
revoke all on public.auth_pending_flows from anon, authenticated, service_role;
create index auth_pending_flows_email_created_at_idx on public.auth_pending_flows (email, created_at desc);
create table public.auth_mail_reservations (
  id uuid primary key default gen_random_uuid(),
  email text not null,
  nonce_hash text not null check (nonce_hash ~ '^[a-f0-9]{64}$'),
  expires_at timestamptz not null default (clock_timestamp() + interval '10 minutes'),
  consumed_at timestamptz,
  created_at timestamptz not null default clock_timestamp(),
  unique (nonce_hash)
);
create table public.auth_otp_audit (
  id uuid primary key default gen_random_uuid(),
  email text not null,
  event_type text not null check (event_type in ('RESERVATION_CREATED','OTP_ISSUED','OTP_BYPASS_DENIED','OTP_VERIFIED')),
  created_at timestamptz not null default clock_timestamp()
);
alter table public.auth_mail_reservations enable row level security;
alter table public.auth_mail_reservations force row level security;
alter table public.auth_otp_audit enable row level security;
alter table public.auth_otp_audit force row level security;
revoke all on public.auth_mail_reservations, public.auth_otp_audit from anon, authenticated, service_role;

create or replace function public.reserve_course_otp(p_email text, p_nonce_hash text)
returns uuid language plpgsql security definer set search_path = public, pg_temp as $$
declare v_id uuid;
begin
 insert into public.auth_mail_reservations(email,nonce_hash) values(lower(trim(p_email)),p_nonce_hash) returning id into v_id;
 insert into public.auth_otp_audit(email,event_type) values(lower(trim(p_email)),'RESERVATION_CREATED');
 return v_id;
end $$;

create or replace function public.issue_course_otp(p_email text, p_otp_hash text, p_nonce_hash text)
returns text language plpgsql security definer set search_path = public, pg_temp as $$
declare v_count integer;
begin
  perform pg_advisory_xact_lock(hashtextextended(lower(trim(p_email)), 0));
  if not exists (select 1 from public.auth_mail_reservations where email=lower(trim(p_email)) and nonce_hash=p_nonce_hash and consumed_at is null and expires_at > clock_timestamp() for update) then
    insert into public.auth_otp_audit(email,event_type) values(lower(trim(p_email)),'OTP_BYPASS_DENIED');
    return 'RESERVATION_DENIED';
  end if;
  select count(*) into v_count from public.auth_pending_flows where email=lower(trim(p_email)) and created_at >= clock_timestamp() - interval '60 minutes';
  if v_count >= 5 then return 'RATE_LIMITED'; end if;
  if exists (select 1 from public.auth_pending_flows where email=lower(trim(p_email)) and created_at > clock_timestamp() - interval '60 seconds') then
    return 'RESEND_TOO_SOON';
  end if;
  update public.auth_mail_reservations set consumed_at=clock_timestamp() where nonce_hash=p_nonce_hash;
  update public.auth_pending_flows set invalidated_at=clock_timestamp() where email=lower(trim(p_email)) and consumed_at is null and invalidated_at is null;
  insert into public.auth_pending_flows(email,otp_hash) values(lower(trim(p_email)),p_otp_hash);
  insert into public.auth_otp_audit(email,event_type) values(lower(trim(p_email)),'OTP_ISSUED');
  return 'ISSUED';
end $$;
create or replace function public.verify_course_otp(p_email text, p_otp_hash text, p_session_proof_hash text)
returns jsonb language plpgsql security definer set search_path = public, pg_temp as $$
declare v_flow public.auth_pending_flows%rowtype;
begin
 if exists (select 1 from public.auth_pending_flows where email=lower(trim(p_email)) and otp_hash=p_otp_hash and (invalidated_at is not null or consumed_at is not null)) then return jsonb_build_object('outcome','EXPIRED_OR_INVALID'); end if;
 select * into v_flow from public.auth_pending_flows where email=lower(trim(p_email)) and consumed_at is null and invalidated_at is null order by created_at desc limit 1 for update;
 if v_flow.id is null or v_flow.expires_at <= clock_timestamp() then return jsonb_build_object('outcome','EXPIRED_OR_INVALID'); end if;
 if v_flow.verify_attempts >= 5 then return jsonb_build_object('outcome','LOCKED'); end if;
 if v_flow.otp_hash <> p_otp_hash then update public.auth_pending_flows set verify_attempts=verify_attempts+1 where id=v_flow.id; return jsonb_build_object('outcome','INVALID'); end if;
 update public.auth_pending_flows set consumed_at=clock_timestamp(), verified_at=clock_timestamp() where id=v_flow.id;
 insert into public.auth_otp_audit(email,event_type) values(lower(trim(p_email)),'OTP_VERIFIED');
 return jsonb_build_object('outcome','VERIFIED','proofId',public.record_verified_ordinary_proof(lower(trim(p_email)),p_session_proof_hash));
end $$;
create or replace function public.resolve_course_contexts(p_email text)
returns jsonb language sql security definer set search_path = public, pg_temp as $$
  select coalesce(jsonb_agg(jsonb_build_object('id', r.id, 'label', r.context_key, 'role', r.role) order by r.role, r.context_key), '[]'::jsonb)
  from public.accounts a join public.role_assignments r on r.account_id=a.id and r.active and r.role <> 'QUAN_TRI'
  where a.email=lower(trim(p_email));
$$;

revoke all on function public.reserve_course_otp(text,text), public.issue_course_otp(text,text,text), public.verify_course_otp(text,text,text), public.resolve_course_contexts(text) from public;
grant execute on function public.reserve_course_otp(text,text), public.issue_course_otp(text,text,text), public.verify_course_otp(text,text,text), public.resolve_course_contexts(text) to service_role;
