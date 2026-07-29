create or replace function public.record_online_provisioning_failure(
  p_meeting_id uuid,
  p_error_code text
)
returns text
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_meeting public.meetings%rowtype;
  v_attempt integer;
begin
  select * into v_meeting from public.meetings where id = p_meeting_id for update;
  if v_meeting.id is null
    or v_meeting.mode <> 'TRUC_TUYEN'
    or v_meeting.status <> 'PROVISIONING'
    or v_meeting.provisioning_state <> 'ONLINE_PENDING'
    or p_error_code !~ '^[A-Z0-9_:-]{1,120}$' then
    return 'STALE_OR_FORBIDDEN';
  end if;
  insert into public.resource_recovery_incidents(
    meeting_id, attempt_count, status, last_error_code
  ) values (
    p_meeting_id, 1, 'RETRY_PENDING', p_error_code
  )
  on conflict(meeting_id) do update
    set attempt_count = least(3, public.resource_recovery_incidents.attempt_count + 1),
        status = case
          when public.resource_recovery_incidents.attempt_count + 1 >= 3 then 'OPEN'
          else 'RETRY_PENDING'
        end,
        last_error_code = excluded.last_error_code,
        updated_at = clock_timestamp()
  returning attempt_count into v_attempt;
  perform public.record_audit_event(
    null, null, 'server', 'SERVER', null, null,
    'meeting-recovery', 'PROVISION_FAILURE', p_error_code, 'SUCCESS',
    jsonb_build_object('meeting_id', p_meeting_id, 'attempt_count', v_attempt)
  );
  return case when v_attempt >= 3 then 'INCIDENT_OPEN' else 'RETRY_PENDING' end;
end
$$;
