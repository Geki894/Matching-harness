create or replace function public.resolve_privileged_session(p_token_hash text)
returns jsonb
language plpgsql
security definer
set search_path=public, pg_temp
as $$
declare
  v_session public.app_sessions%rowtype;
  v_role public.role_assignments%rowtype;
begin
  select s.* into v_session
  from public.app_sessions s
  join public.authority_epochs e
    on e.account_id = s.account_id
   and e.epoch = s.authority_epoch
  where s.token_hash = p_token_hash
    and s.revoked_at is null
    and s.idle_expires_at > clock_timestamp()
    and s.absolute_expires_at > clock_timestamp()
  for update;

  if v_session.id is null then
    return jsonb_build_object('outcome', 'FORBIDDEN');
  end if;

  select * into v_role
  from public.role_assignments
  where id = v_session.role_assignment_id
    and account_id = v_session.account_id
    and active;

  if v_role.id is null or v_role.role <> 'QUAN_TRI' then
    return jsonb_build_object('outcome', 'FORBIDDEN');
  end if;

  update public.app_sessions
  set last_seen_at = clock_timestamp(),
      idle_expires_at = least(absolute_expires_at, clock_timestamp() + interval '60 minutes')
  where id = v_session.id;

  return jsonb_build_object(
    'outcome', 'AUTHORIZED',
    'contextKey', v_session.context_key,
    'role', v_role.role
  );
end
$$;

revoke all on function public.resolve_privileged_session(text) from public;
grant execute on function public.resolve_privileged_session(text) to service_role;
