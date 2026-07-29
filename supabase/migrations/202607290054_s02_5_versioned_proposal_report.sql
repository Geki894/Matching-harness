create or replace function public.report_proposal_problem(
  p_token_hash text,
  p_invitation_id uuid,
  p_reason text,
  p_expected_phase_version integer,
  p_idempotency_key text
)
returns text
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_execution jsonb;
  v_execution_id uuid;
  v_invitation public.invitations%rowtype;
  v_result text;
begin
  if p_expected_phase_version is null
    or coalesce(trim(p_idempotency_key), '') = '' then
    return 'PROPOSAL_REVIEW_STALE';
  end if;

  v_execution := public.reserve_idempotency(
    'proposal-problem:' || p_invitation_id::text,
    p_idempotency_key
  );
  if v_execution->>'outcome' = 'REPLAY' then
    return coalesce(v_execution->'result'->>'outcome', 'PROPOSAL_REVIEW_STALE');
  end if;
  if v_execution->>'outcome' <> 'EXECUTE' then
    return 'PROPOSAL_REVIEW_STALE';
  end if;

  v_execution_id := (v_execution->>'executionId')::uuid;
  select * into v_invitation
  from public.invitations
  where id = p_invitation_id
  for update;

  if v_invitation.id is null
    or v_invitation.phase_version <> p_expected_phase_version then
    v_result := 'PROPOSAL_REVIEW_STALE';
  else
    v_result := public.report_proposal_problem(
      p_token_hash,
      p_invitation_id,
      p_reason
    );
  end if;

  perform public.complete_idempotency(
    v_execution_id,
    jsonb_build_object('outcome', v_result)
  );
  return v_result;
end
$$;

revoke all on function public.report_proposal_problem(text, uuid, text, integer, text) from public;
grant execute on function public.report_proposal_problem(text, uuid, text, integer, text) to service_role;
