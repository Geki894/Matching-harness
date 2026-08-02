create or replace function public.read_leader_roster(p_token_hash text)
returns jsonb language plpgsql security definer set search_path=public,pg_temp as $$
declare v_session public.app_sessions%rowtype; v_group public.groups%rowtype;
begin
  select s.* into v_session from public.app_sessions s join public.authority_epochs e on e.account_id=s.account_id and e.epoch=s.authority_epoch join public.role_assignments r on r.id=s.role_assignment_id and r.active
  where s.token_hash=p_token_hash and r.role='GROUP_LEADER' and s.revoked_at is null and s.idle_expires_at>clock_timestamp() and s.absolute_expires_at>clock_timestamp();
  select * into v_group from public.groups where leader_account_id=v_session.account_id and active;
  if v_session.id is null or v_group.id is null then return jsonb_build_object('outcome','FORBIDDEN'); end if;
  return jsonb_build_object('outcome','AUTHORIZED','groupCode',v_group.code,'groupName',v_group.name,'members',coalesce((select jsonb_agg(jsonb_build_object('email',m.email,'name',m.full_name,'role',m.member_role) order by m.member_role desc,m.full_name) from public.group_members m where m.group_id=v_group.id and m.active),'[]'::jsonb));
end $$;
revoke all on function public.read_leader_roster(text) from public;
grant execute on function public.read_leader_roster(text) to service_role;
