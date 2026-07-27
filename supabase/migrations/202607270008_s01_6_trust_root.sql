create table public.trust_root_state (id boolean primary key default true check(id), version integer not null default 1, owner_account_id uuid references public.accounts(id), bootstrapped_at timestamptz);
insert into public.trust_root_state(id) values(true) on conflict do nothing;
create or replace function public.bootstrap_owner(p_account_id uuid)
returns text language plpgsql security definer set search_path=public,pg_temp as $$
declare v_state public.trust_root_state%rowtype;
begin
  perform pg_advisory_xact_lock(hashtextextended('mentor-booking-trust-root',6));
  select * into v_state from public.trust_root_state where id=true for update;
  if v_state.owner_account_id is not null then return 'BOOTSTRAP_CONSUMED'; end if;
  if not exists(select 1 from public.accounts where id=p_account_id) then return 'FORBIDDEN'; end if;
  update public.trust_root_state set owner_account_id=p_account_id,bootstrapped_at=clock_timestamp(),version=version+1 where id=true;
  insert into public.role_assignments(account_id,role,context_key) values(p_account_id,'QUAN_TRI','owner') on conflict(account_id,role,context_key) do update set active=true;
  perform public.record_audit_event(p_account_id,null,'owner','BOOTSTRAP',null,null,'trust-root','BOOTSTRAP_OWNER','', 'SUCCESS','{}');
  return 'BOOTSTRAPPED';
end $$;
revoke all on public.trust_root_state from anon,authenticated,service_role;
revoke all on function public.bootstrap_owner(uuid) from public;
grant execute on function public.bootstrap_owner(uuid) to service_role;
