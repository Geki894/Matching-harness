create table public.privileged_credentials (
  account_id uuid primary key references public.accounts(id) on delete cascade,
  password_hash text not null,
  totp_secret_hash text not null,
  recovery_epoch integer not null default 1,
  activated_at timestamptz not null default clock_timestamp(),
  updated_at timestamptz not null default clock_timestamp()
);
create table public.privileged_invitations (
  id uuid primary key default gen_random_uuid(),
  email text not null,
  target_role text not null check(target_role='QUAN_TRI'),
  token_hash text not null unique,
  expires_at timestamptz not null,
  consumed_at timestamptz,
  created_at timestamptz not null default clock_timestamp()
);
alter table public.privileged_credentials enable row level security;
alter table public.privileged_invitations enable row level security;
alter table public.privileged_credentials force row level security;
alter table public.privileged_invitations force row level security;
revoke all on public.privileged_credentials,public.privileged_invitations from anon,authenticated,service_role;

create or replace function public.verify_privileged_password(p_email text,p_password text,p_totp_hash text,p_token_hash text)
returns jsonb language plpgsql security definer set search_path=public,pg_temp as $$
declare v_account public.accounts%rowtype; v_credential public.privileged_credentials%rowtype; v_role public.role_assignments%rowtype; v_epoch integer;
begin
  select * into v_account from public.accounts where email=lower(trim(p_email));
  select * into v_credential from public.privileged_credentials where account_id=v_account.id;
  select * into v_role from public.role_assignments where account_id=v_account.id and role='QUAN_TRI' and active limit 1;
  if v_account.id is null or v_credential.account_id is null or v_role.id is null or encode(extensions.digest(p_password,'sha256'),'hex')<>v_credential.password_hash or v_credential.totp_secret_hash<>p_totp_hash then
    perform public.record_audit_event(v_account.id,null,null,'PASSWORD_TOTP',null,null,'admin-auth','LOGIN','INVALID_FACTOR','DENIED','{}');
    return jsonb_build_object('outcome','FORBIDDEN');
  end if;
  select epoch into v_epoch from public.authority_epochs where account_id=v_account.id;
  insert into public.app_sessions(account_id,role_assignment_id,context_key,token_hash,authority_epoch,idle_expires_at,absolute_expires_at)
    values(v_account.id,v_role.id,v_role.context_key,p_token_hash,v_epoch,clock_timestamp()+interval '60 minutes',clock_timestamp()+interval '8 hours');
  perform public.record_audit_event(v_account.id,null,v_role.context_key,'PASSWORD_TOTP',null,null,'admin-auth','LOGIN','', 'SUCCESS','{}');
  return jsonb_build_object('outcome','AUTHORIZED','contextKey',v_role.context_key,'role','QUAN_TRI');
end $$;
revoke all on function public.verify_privileged_password(text,text,text,text) from public;
grant execute on function public.verify_privileged_password(text,text,text,text) to service_role;
