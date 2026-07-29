create or replace function public.reserve_idempotency(
  p_scope_key text,
  p_idempotency_key text
)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v public.idempotency_executions%rowtype;
begin
  if coalesce(trim(p_scope_key), '') = ''
    or coalesce(trim(p_idempotency_key), '') = '' then
    return jsonb_build_object('outcome', 'INVALID');
  end if;

  insert into public.idempotency_executions(scope_key, idempotency_key, lease_expires_at)
  values (p_scope_key, p_idempotency_key, clock_timestamp() + interval '5 minutes')
  on conflict(scope_key, idempotency_key) do nothing;

  select * into v
  from public.idempotency_executions
  where scope_key = p_scope_key
    and idempotency_key = p_idempotency_key
  for update;

  if v.completed_at is not null then
    return jsonb_build_object('outcome', 'REPLAY', 'result', v.result);
  end if;

  if v.lease_expires_at <= clock_timestamp() then
    update public.idempotency_executions
    set lease_expires_at = clock_timestamp() + interval '5 minutes',
        created_at = clock_timestamp()
    where id = v.id;
  end if;

  return jsonb_build_object('outcome', 'EXECUTE', 'executionId', v.id);
end
$$;

revoke all on function public.reserve_idempotency(text, text) from public;
grant execute on function public.reserve_idempotency(text, text) to service_role;
