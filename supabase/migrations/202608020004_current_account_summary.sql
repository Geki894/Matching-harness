-- Provide a session-bound account summary for the application header and profile.
create or replace function public.read_current_account_summary(p_token_hash text)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_session public.app_sessions%rowtype;
  v_role public.role_assignments%rowtype;
  v_account public.accounts%rowtype;
  v_name text;
begin
  select s.* into v_session
  from public.app_sessions s
  join public.authority_epochs e on e.account_id=s.account_id and e.epoch=s.authority_epoch
  where s.token_hash=p_token_hash and s.revoked_at is null
    and s.idle_expires_at>clock_timestamp() and s.absolute_expires_at>clock_timestamp();

  select * into v_role from public.role_assignments
  where id=v_session.role_assignment_id and account_id=v_session.account_id and active;
  select * into v_account from public.accounts where id=v_session.account_id;

  if v_session.id is null or v_role.id is null or v_account.id is null then
    return jsonb_build_object('outcome','FORBIDDEN');
  end if;

  if v_role.role='GROUP_LEADER' then
    select nullif(trim(g.name),'') into v_name
    from public.groups g where g.leader_account_id=v_account.id and g.active limit 1;
  elsif v_role.role in ('MENTOR','INVESTOR') then
    select nullif(trim(p.display_name),'') into v_name
    from public.professional_profiles p
    where p.account_id=v_account.id and p.profile_type=v_role.role
    order by p.created_at desc limit 1;
  end if;

  return jsonb_build_object(
    'outcome','AUTHORIZED',
    'email',v_account.email,
    'role',v_role.role,
    'contextKey',v_role.context_key,
    'displayName',coalesce(v_name, split_part(v_account.email,'@',1))
  );
end
$$;

revoke all on function public.read_current_account_summary(text) from public;
grant execute on function public.read_current_account_summary(text) to service_role;
