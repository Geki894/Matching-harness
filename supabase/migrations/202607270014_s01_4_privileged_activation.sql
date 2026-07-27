alter table public.privileged_credentials
  add column totp_secret text;

create or replace function public.get_privileged_totp_secret(p_email text)
returns text
language plpgsql
security definer
set search_path=public, pg_temp
as $$
declare
  v_secret text;
begin
  select c.totp_secret into v_secret
  from public.accounts a
  join public.privileged_credentials c on c.account_id = a.id
  join public.role_assignments r
    on r.account_id = a.id
   and r.role = 'QUAN_TRI'
   and r.active
  where a.email = lower(trim(p_email))
  limit 1;
  return v_secret;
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
set search_path=public, pg_temp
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
    or p_password_hash !~ '^[a-f0-9]{64}$'
    or p_recovery_code_hash !~ '^[a-f0-9]{64}$'
    or length(trim(p_totp_secret)) < 16 then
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
    totp_secret_hash,
    totp_secret,
    activated_at,
    updated_at
  ) values (
    v_account_id,
    p_password_hash,
    encode(extensions.digest(p_totp_secret, 'sha256'), 'hex'),
    p_totp_secret,
    clock_timestamp(),
    clock_timestamp()
  ) on conflict(account_id) do nothing;

  if not found then
    return 'INVITATION_CONSUMED_OR_STALE';
  end if;

  insert into public.privileged_recovery_codes(account_id, code_hash)
  values (v_account_id, p_recovery_code_hash);

  perform public.record_audit_event(
    v_account_id,
    null,
    'admin',
    'PASSWORD_TOTP',
    null,
    null,
    'admin-activation',
    'ACTIVATE_INVITATION',
    '',
    'SUCCESS',
    '{}'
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
set search_path=public, pg_temp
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
    or encode(extensions.digest(p_password, 'sha256'), 'hex') <> v_credential.password_hash
    or (
      v_credential.totp_secret is null
      and v_credential.totp_secret_hash <> p_totp_hash
    )
    or (
      v_credential.totp_secret is not null
      and p_totp_hash <> 'SERVER_TOTP_VERIFIED'
    ) then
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

revoke all on function public.get_privileged_totp_secret(text) from public;
revoke all on function public.activate_privileged_invitation(text, text, text, text, text) from public;
revoke all on function public.verify_privileged_password(text, text, text, text) from public;
grant execute on function public.get_privileged_totp_secret(text) to service_role;
grant execute on function public.activate_privileged_invitation(text, text, text, text, text) to service_role;
grant execute on function public.verify_privileged_password(text, text, text, text) to service_role;
