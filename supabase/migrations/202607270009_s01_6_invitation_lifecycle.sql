alter table public.privileged_invitations add column cancelled_at timestamptz;
create or replace function public.issue_privileged_invitation(p_owner_account_id uuid,p_email text,p_token_hash text)
returns text language plpgsql security definer set search_path=public,pg_temp as $$
begin
  perform pg_advisory_xact_lock(hashtextextended('mentor-booking-trust-root',6));
  if not exists(select 1 from public.trust_root_state where id=true and owner_account_id=p_owner_account_id)
     or lower(trim(p_email))=(select email from public.accounts where id=p_owner_account_id) then return 'FORBIDDEN'; end if;
  update public.privileged_invitations set cancelled_at=clock_timestamp() where email=lower(trim(p_email)) and consumed_at is null and cancelled_at is null;
  insert into public.privileged_invitations(email,target_role,token_hash,expires_at) values(lower(trim(p_email)),'QUAN_TRI',p_token_hash,clock_timestamp()+interval '24 hours');
  perform public.record_audit_event(p_owner_account_id,null,null,'STEP_UP',null,null,'trust-root','ISSUE_INVITATION','', 'SUCCESS','{}');
  return 'ISSUED';
end $$;
create or replace function public.cancel_privileged_invitation(p_owner_account_id uuid,p_token_hash text)
returns text language plpgsql security definer set search_path=public,pg_temp as $$
begin
  if not exists(select 1 from public.trust_root_state where id=true and owner_account_id=p_owner_account_id) then return 'FORBIDDEN'; end if;
  update public.privileged_invitations set cancelled_at=clock_timestamp() where token_hash=p_token_hash and consumed_at is null and cancelled_at is null;
  return case when found then 'CANCELLED' else 'FORBIDDEN' end;
end $$;
revoke all on function public.issue_privileged_invitation(uuid,text,text),public.cancel_privileged_invitation(uuid,text) from public;
grant execute on function public.issue_privileged_invitation(uuid,text,text),public.cancel_privileged_invitation(uuid,text) to service_role;
