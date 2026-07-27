revoke all on function public.recover_privileged_factor(text, text, text) from service_role;

create or replace function public.recover_privileged_factor(
  p_email text,
  p_recovery_code_hash text,
  p_new_totp_secret text,
  p_current_password text
)
returns text
language plpgsql
security definer
set search_path=public, pg_temp
as $$
declare
  v_account public.accounts%rowtype;
  v_credential public.privileged_credentials%rowtype;
  v_code public.privileged_recovery_codes%rowtype;
begin
  select * into v_account from public.accounts where email = lower(trim(p_email));
  perform pg_advisory_xact_lock(hashtextextended(coalesce(v_account.id::text, p_email), 5));
  select * into v_credential from public.privileged_credentials where account_id = v_account.id;
  select * into v_code
  from public.privileged_recovery_codes
  where account_id = v_account.id
    and code_hash = p_recovery_code_hash
    and consumed_at is null
  for update;

  if v_account.id is null
    or v_credential.account_id is null
    or v_code.id is null
    or length(trim(p_new_totp_secret)) < 16
    or encode(extensions.digest(p_current_password, 'sha256'), 'hex') <> v_credential.password_hash then
    perform public.record_audit_event(v_account.id, null, null, 'RECOVERY', null, null, 'admin-recovery', 'ROTATE_FACTOR', 'INVALID_OR_REPLAY', 'DENIED', '{}');
    return 'FORBIDDEN';
  end if;

  update public.privileged_recovery_codes
  set consumed_at = clock_timestamp()
  where id = v_code.id;
  update public.privileged_credentials
  set totp_secret = p_new_totp_secret,
      totp_secret_hash = encode(extensions.digest(p_new_totp_secret, 'sha256'), 'hex'),
      recovery_epoch = recovery_epoch + 1,
      updated_at = clock_timestamp()
  where account_id = v_account.id;
  update public.app_sessions
  set revoked_at = clock_timestamp(),
      revoke_reason = 'PRIVILEGED_RECOVERY'
  where account_id = v_account.id
    and revoked_at is null;
  perform public.bump_authority_epoch(v_account.id);
  perform public.record_audit_event(v_account.id, null, null, 'RECOVERY', null, null, 'admin-recovery', 'ROTATE_FACTOR', '', 'SUCCESS', '{}');
  return 'RECOVERED';
end
$$;

revoke all on function public.recover_privileged_factor(text, text, text, text) from public;
grant execute on function public.recover_privileged_factor(text, text, text, text) to service_role;
