create or replace function public.read_calendar_capability_status()
returns jsonb language plpgsql security definer set search_path=public, pg_temp as $$
declare v public.integration_gate_results%rowtype;
begin
  select * into v from public.integration_gate_results where gate_name = 'GATE-CAL-01';
  if v.gate_name is null then
    return jsonb_build_object('outcome', 'UNAVAILABLE', 'reason', 'Chưa kết nối Google Calendar.');
  end if;
  return jsonb_build_object('outcome', v.outcome, 'reason', v.reason, 'updatedAt', v.updated_at);
end $$;

revoke all on function public.read_calendar_capability_status() from public;
grant execute on function public.read_calendar_capability_status() to service_role;
