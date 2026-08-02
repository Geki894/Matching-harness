-- When a group declines a professional's counter-proposal, the original
-- request must become selectable again; otherwise the group is stranded with
-- no active invitation and no way to choose another candidate.
create or replace function public.respond_to_counter_as_group(
  p_token_hash text,
  p_invitation_id uuid,
  p_action text,
  p_expected_phase_version integer,
  p_idempotency_key text
)
returns text
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v public.invitations%rowtype;
  v_group uuid;
  v_request public.matching_requests%rowtype;
  v_execution jsonb;
  v_execution_id uuid;
  v_result jsonb;
begin
  v_execution := public.reserve_idempotency(
    'counter-response:' || p_invitation_id::text,
    p_idempotency_key
  );
  if v_execution->>'outcome' = 'REPLAY' then
    return coalesce(v_execution->'result'->>'outcome', 'COUNTER_UNAVAILABLE');
  end if;
  if v_execution->>'outcome' <> 'EXECUTE' then
    return 'COUNTER_UNAVAILABLE';
  end if;

  v_execution_id := (v_execution->>'executionId')::uuid;
  v_group := public.authorized_group_for_session(p_token_hash);
  select * into v from public.invitations where id = p_invitation_id for update;
  select * into v_request from public.matching_requests where id = v.request_id;

  if v_group is null
    or v.id is null
    or v_request.group_id <> v_group
    or v.phase <> 'COUNTERED'
    or v.phase_version <> p_expected_phase_version
    or clock_timestamp() >= v.expires_at then
    v_result := jsonb_build_object('outcome', 'COUNTER_UNAVAILABLE');
  elsif p_action = 'ACCEPT' then
    update public.invitations
    set phase = 'ACCEPTED', phase_version = phase_version + 1
    where id = v.id;
    perform public.append_invitation_phase(v.id, 'ACCEPTED', null, 'GROUP');
    v_result := jsonb_build_object('outcome', 'ACCEPTED');
  elsif p_action = 'REJECT' then
    update public.invitations
    set phase = 'REJECTED',
        rejection_reason = 'GROUP_REJECTED_COUNTER',
        phase_version = phase_version + 1
    where id = v.id;
    insert into public.candidate_cooldowns(group_id, candidate_profile_id, reason, expires_at)
    values (
      v_request.group_id,
      v.candidate_profile_id,
      'GROUP_REJECTED_COUNTER',
      clock_timestamp() + interval '7 days'
    )
    on conflict(group_id, candidate_profile_id) do update
      set reason = excluded.reason, expires_at = excluded.expires_at;
    update public.matching_requests
    set status = 'PENDING_SELECTION',
        version = version + 1,
        updated_at = clock_timestamp()
    where id = v.request_id and status = 'OFFERED';
    perform public.append_invitation_phase(v.id, 'REJECTED', null, 'GROUP');
    v_result := jsonb_build_object('outcome', 'REJECTED');
  else
    v_result := jsonb_build_object('outcome', 'COUNTER_UNAVAILABLE');
  end if;

  perform public.complete_idempotency(v_execution_id, v_result);
  return v_result->>'outcome';
end
$$;

revoke all on function public.respond_to_counter_as_group(text, uuid, text, integer, text) from public;
grant execute on function public.respond_to_counter_as_group(text, uuid, text, integer, text) to service_role;
