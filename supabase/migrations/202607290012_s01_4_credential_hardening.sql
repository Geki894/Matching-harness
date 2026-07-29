-- Credential hardening: legacy demo credentials cannot be safely upgraded because
-- their SHA-256 values and plaintext TOTP seeds are not reversible. They are
-- deliberately forced through a fresh invitation/activation ceremony.
alter table public.privileged_credentials
  add column password_algorithm text not null default 'LEGACY_REENROLL_REQUIRED',
  add column totp_secret_ciphertext text;

update public.privileged_credentials
set password_algorithm = 'LEGACY_REENROLL_REQUIRED',
    totp_secret_ciphertext = null;

alter table public.privileged_credentials
  drop column if exists totp_secret;

create or replace function public.get_privileged_totp_ciphertext(p_email text)
returns text
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_ciphertext text;
begin
  select c.totp_secret_ciphertext into v_ciphertext
  from public.accounts a
  join public.privileged_credentials c on c.account_id = a.id
  join public.role_assignments r
    on r.account_id = a.id
   and r.role = 'QUAN_TRI'
   and r.active
  where a.email = lower(trim(p_email))
    and c.password_algorithm = 'BCRYPT_V1'
  limit 1;
  return v_ciphertext;
end
$$;

create or replace function public.activate_privileged_invitation(
  p_email text,
  p_token_hash text,
  p_password_hash text,
  p_totp_secret text,
  p_recovery_code_hash text
)
returns text
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v public.privileged_invitations%rowtype;
  v_account_id uuid;
begin
  select * into v
  from public.privileged_invitations
  where token_hash = p_token_hash
  for update;

  if v.id is null
    or v.email <> lower(trim(p_email))
    or v.consumed_at is not null
    or v.cancelled_at is not null
    or v.expires_at <= clock_timestamp()
    or length(p_password_hash) < 10
    or p_recovery_code_hash !~ '^[a-f0-9]{64}$'
    or length(trim(p_totp_secret)) < 48 then
    return 'INVITATION_CONSUMED_OR_STALE';
  end if;

  select id into v_account_id
  from public.accounts
  where email = lower(trim(p_email));

  if v_account_id is null then
    return 'INVITATION_CONSUMED_OR_STALE';
  end if;

  update public.privileged_invitations
  set consumed_at = clock_timestamp()
  where id = v.id;

  insert into public.role_assignments(account_id, role, context_key)
  values (v_account_id, 'QUAN_TRI', 'admin')
  on conflict(account_id, role, context_key) do update set active = true;

  insert into public.privileged_credentials(
    account_id,
    password_hash,
    password_algorithm,
    totp_secret_hash,
    totp_secret_ciphertext,
    activated_at,
    updated_at
  ) values (
    v_account_id,
    extensions.crypt(p_password_hash, extensions.gen_salt('bf', 12)),
    'BCRYPT_V1',
    encode(extensions.digest(p_totp_secret, 'sha256'), 'hex'),
    p_totp_secret,
    clock_timestamp(),
    clock_timestamp()
  ) on conflict(account_id) do update
    set password_hash = excluded.password_hash,
        password_algorithm = excluded.password_algorithm,
        totp_secret_hash = excluded.totp_secret_hash,
        totp_secret_ciphertext = excluded.totp_secret_ciphertext,
        recovery_epoch = public.privileged_credentials.recovery_epoch + 1,
        activated_at = excluded.activated_at,
        updated_at = excluded.updated_at
    where public.privileged_credentials.password_algorithm = 'LEGACY_REENROLL_REQUIRED';

  if not found then
    return 'INVITATION_CONSUMED_OR_STALE';
  end if;

  insert into public.privileged_recovery_codes(account_id, code_hash)
  values (v_account_id, p_recovery_code_hash);

  perform public.record_audit_event(
    v_account_id, null, 'admin', 'PASSWORD_TOTP', null, null,
    'admin-activation', 'ACTIVATE_INVITATION', '', 'SUCCESS',
    jsonb_build_object('credential_version', 'BCRYPT_V1')
  );
  return 'ACTIVATED';
end
$$;

create or replace function public.verify_privileged_password(
  p_email text,
  p_password text,
  p_totp_hash text,
  p_token_hash text
)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_account public.accounts%rowtype;
  v_credential public.privileged_credentials%rowtype;
  v_role public.role_assignments%rowtype;
  v_epoch integer;
begin
  select * into v_account from public.accounts where email = lower(trim(p_email));
  select * into v_credential from public.privileged_credentials where account_id = v_account.id;
  select * into v_role from public.role_assignments where account_id = v_account.id and role = 'QUAN_TRI' and active limit 1;

  if v_account.id is null
    or v_credential.account_id is null
    or v_role.id is null
    or v_credential.password_algorithm <> 'BCRYPT_V1'
    or v_credential.totp_secret_ciphertext is null
    or p_totp_hash <> 'SERVER_TOTP_VERIFIED'
    or extensions.crypt(p_password, v_credential.password_hash) <> v_credential.password_hash then
    perform public.record_audit_event(v_account.id, null, null, 'PASSWORD_TOTP', null, null, 'admin-auth', 'LOGIN', 'INVALID_FACTOR', 'DENIED', '{}');
    return jsonb_build_object('outcome', 'FORBIDDEN');
  end if;

  select epoch into v_epoch from public.authority_epochs where account_id = v_account.id;
  insert into public.app_sessions(account_id, role_assignment_id, context_key, token_hash, authority_epoch, idle_expires_at, absolute_expires_at)
  values (v_account.id, v_role.id, v_role.context_key, p_token_hash, v_epoch, clock_timestamp() + interval '60 minutes', clock_timestamp() + interval '8 hours');
  perform public.record_audit_event(v_account.id, null, v_role.context_key, 'PASSWORD_TOTP', null, null, 'admin-auth', 'LOGIN', '', 'SUCCESS', '{}');
  return jsonb_build_object('outcome', 'AUTHORIZED', 'contextKey', v_role.context_key, 'role', 'QUAN_TRI');
end
$$;

create or replace function public.recover_privileged_factor(
  p_email text,
  p_recovery_code_hash text,
  p_new_totp_secret text,
  p_current_password text
)
returns text
language plpgsql
security definer
set search_path = public, pg_temp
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
    or v_credential.password_algorithm <> 'BCRYPT_V1'
    or v_code.id is null
    or length(trim(p_new_totp_secret)) < 48
    or extensions.crypt(p_current_password, v_credential.password_hash) <> v_credential.password_hash then
    perform public.record_audit_event(v_account.id, null, null, 'RECOVERY', null, null, 'admin-recovery', 'ROTATE_FACTOR', 'INVALID_OR_REPLAY', 'DENIED', '{}');
    return 'FORBIDDEN';
  end if;

  update public.privileged_recovery_codes set consumed_at = clock_timestamp() where id = v_code.id;
  update public.privileged_credentials
  set totp_secret_ciphertext = p_new_totp_secret,
      totp_secret_hash = encode(extensions.digest(p_new_totp_secret, 'sha256'), 'hex'),
      recovery_epoch = recovery_epoch + 1,
      updated_at = clock_timestamp()
  where account_id = v_account.id;
  update public.app_sessions
  set revoked_at = clock_timestamp(), revoke_reason = 'PRIVILEGED_RECOVERY'
  where account_id = v_account.id and revoked_at is null;
  perform public.bump_authority_epoch(v_account.id);
  perform public.record_audit_event(v_account.id, null, null, 'RECOVERY', null, null, 'admin-recovery', 'ROTATE_FACTOR', '', 'SUCCESS', '{}');
  return 'RECOVERED';
end
$$;

revoke all on function public.get_privileged_totp_secret(text) from service_role;
revoke all on function public.get_privileged_totp_ciphertext(text) from public;
revoke all on function public.activate_privileged_invitation(text, text, text, text, text) from public;
revoke all on function public.verify_privileged_password(text, text, text, text) from public;
revoke all on function public.recover_privileged_factor(text, text, text, text) from public;
grant execute on function public.get_privileged_totp_ciphertext(text) to service_role;
grant execute on function public.activate_privileged_invitation(text, text, text, text, text) to service_role;
grant execute on function public.verify_privileged_password(text, text, text, text) to service_role;
grant execute on function public.recover_privileged_factor(text, text, text, text) to service_role;
