create or replace function public.transfer_owner(p_current_owner uuid,p_next_owner uuid)
returns text language plpgsql security definer set search_path=public,pg_temp as $$
begin
  perform pg_advisory_xact_lock(hashtextextended('mentor-booking-trust-root',6));
  if not exists(select 1 from public.trust_root_state where id=true and owner_account_id=p_current_owner) or p_current_owner=p_next_owner or not exists(select 1 from public.accounts where id=p_next_owner) then return 'TRUST_ROOT_VERSION_CONFLICT'; end if;
  update public.trust_root_state set owner_account_id=p_next_owner,version=version+1 where id=true;
  insert into public.role_assignments(account_id,role,context_key) values(p_next_owner,'QUAN_TRI','owner') on conflict(account_id,role,context_key) do update set active=true;
  update public.app_sessions set revoked_at=clock_timestamp(),revoke_reason='OWNER_TRANSFER' where account_id in (p_current_owner,p_next_owner) and revoked_at is null;
  perform public.bump_authority_epoch(p_current_owner); perform public.bump_authority_epoch(p_next_owner);
  perform public.record_audit_event(p_current_owner,p_next_owner,'owner','STEP_UP',null,null,'trust-root','TRANSFER_OWNER','', 'SUCCESS','{}');
  return 'TRANSFERRED';
end $$;
revoke all on function public.transfer_owner(uuid,uuid) from public;
grant execute on function public.transfer_owner(uuid,uuid) to service_role;
