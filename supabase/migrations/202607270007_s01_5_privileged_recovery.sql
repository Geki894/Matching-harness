create table public.privileged_recovery_codes (
  id uuid primary key default gen_random_uuid(),
  account_id uuid not null references public.accounts(id) on delete cascade,
  code_hash text not null,
  consumed_at timestamptz,
  created_at timestamptz not null default clock_timestamp(),
  unique(account_id,code_hash)
);
alter table public.privileged_recovery_codes enable row level security;
alter table public.privileged_recovery_codes force row level security;
revoke all on public.privileged_recovery_codes from anon,authenticated,service_role;

create or replace function public.recover_privileged_factor(p_email text,p_recovery_code_hash text,p_new_totp_hash text)
returns text language plpgsql security definer set search_path=public,pg_temp as $$
declare v_account public.accounts%rowtype; v_code public.privileged_recovery_codes%rowtype;
begin
  select * into v_account from public.accounts where email=lower(trim(p_email));
  perform pg_advisory_xact_lock(hashtextextended(coalesce(v_account.id::text,p_email),5));
  select * into v_code from public.privileged_recovery_codes where account_id=v_account.id and code_hash=p_recovery_code_hash and consumed_at is null for update;
  if v_account.id is null or v_code.id is null or coalesce(nullif(p_new_totp_hash,''),'')='' then
    perform public.record_audit_event(v_account.id,null,null,'RECOVERY',null,null,'admin-recovery','ROTATE_FACTOR','INVALID_OR_REPLAY','DENIED','{}');
    return 'FORBIDDEN';
  end if;
  update public.privileged_recovery_codes set consumed_at=clock_timestamp() where id=v_code.id;
  update public.privileged_credentials set totp_secret_hash=p_new_totp_hash,recovery_epoch=recovery_epoch+1,updated_at=clock_timestamp() where account_id=v_account.id;
  update public.app_sessions set revoked_at=clock_timestamp(),revoke_reason='PRIVILEGED_RECOVERY' where account_id=v_account.id and revoked_at is null;
  perform public.bump_authority_epoch(v_account.id);
  perform public.record_audit_event(v_account.id,null,null,'RECOVERY',null,null,'admin-recovery','ROTATE_FACTOR','', 'SUCCESS','{}');
  return 'RECOVERED';
end $$;
revoke all on function public.recover_privileged_factor(text,text,text) from public;
grant execute on function public.recover_privileged_factor(text,text,text) to service_role;
