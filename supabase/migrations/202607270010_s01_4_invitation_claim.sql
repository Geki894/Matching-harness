create or replace function public.claim_privileged_invitation(p_email text,p_token_hash text,p_account_id uuid)
returns text language plpgsql security definer set search_path=public,pg_temp as $$
declare v public.privileged_invitations%rowtype;
begin
  select * into v from public.privileged_invitations where token_hash=p_token_hash for update;
  if v.id is null or v.email<>lower(trim(p_email)) or v.consumed_at is not null or v.cancelled_at is not null or v.expires_at<=clock_timestamp() then return 'INVITATION_CONSUMED_OR_STALE'; end if;
  if not exists(select 1 from public.accounts where id=p_account_id and email=lower(trim(p_email))) then return 'INVITATION_CONSUMED_OR_STALE'; end if;
  update public.privileged_invitations set consumed_at=clock_timestamp() where id=v.id;
  insert into public.role_assignments(account_id,role,context_key) values(p_account_id,'QUAN_TRI','admin') on conflict(account_id,role,context_key) do update set active=true;
  perform public.record_audit_event(p_account_id,null,'admin','INVITATION_CLAIM',null,null,'admin-activation','CLAIM_INVITATION','', 'SUCCESS','{}');
  return 'CLAIMED';
end $$;
revoke all on function public.claim_privileged_invitation(text,text,uuid) from public;
grant execute on function public.claim_privileged_invitation(text,text,uuid) to service_role;
