-- Keep the per-minute resend guard, but make the local/demo account limit
-- practical for repeated UX testing.
create or replace function public.issue_course_otp(p_email text, p_otp_hash text, p_nonce_hash text)
returns text
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_count integer;
begin
  perform pg_advisory_xact_lock(hashtextextended(lower(trim(p_email)), 0));
  if not exists (
    select 1 from public.auth_mail_reservations
    where email = lower(trim(p_email))
      and nonce_hash = p_nonce_hash
      and consumed_at is null
      and expires_at > clock_timestamp()
    for update
  ) then
    insert into public.auth_otp_audit(email, event_type)
    values(lower(trim(p_email)), 'OTP_BYPASS_DENIED');
    return 'RESERVATION_DENIED';
  end if;

  select count(*) into v_count
  from public.auth_pending_flows
  where email = lower(trim(p_email))
    and created_at >= clock_timestamp() - interval '60 minutes';
  if v_count >= 50 then return 'RATE_LIMITED'; end if;

  if exists (
    select 1 from public.auth_pending_flows
    where email = lower(trim(p_email))
      and created_at > clock_timestamp() - interval '60 seconds'
  ) then
    return 'RESEND_TOO_SOON';
  end if;

  update public.auth_mail_reservations
  set consumed_at = clock_timestamp()
  where nonce_hash = p_nonce_hash;
  update public.auth_pending_flows
  set invalidated_at = clock_timestamp()
  where email = lower(trim(p_email))
    and consumed_at is null
    and invalidated_at is null;
  insert into public.auth_pending_flows(email, otp_hash)
  values(lower(trim(p_email)), p_otp_hash);
  insert into public.auth_otp_audit(email, event_type)
  values(lower(trim(p_email)), 'OTP_ISSUED');
  return 'ISSUED';
end
$$;

revoke all on function public.issue_course_otp(text, text, text) from public;
grant execute on function public.issue_course_otp(text, text, text) to service_role;
