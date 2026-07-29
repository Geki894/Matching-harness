create or replace function public.record_dispatch_terminal_unsent(
  p_invitation_id uuid,
  p_provider_receipt text,
  p_reason text
)
returns text
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v public.invitations%rowtype;
  v_reason text := left(trim(coalesce(p_reason, '')), 500);
begin
  select * into v
  from public.invitations
  where id = p_invitation_id
  for update;

  if v.id is null
    or length(trim(coalesce(p_provider_receipt, ''))) < 4
    or v_reason = '' then
    return 'DELIVERY_INVALID';
  end if;

  if v.phase = 'CANCELLED'
    and v.dispatch_receipt = p_provider_receipt
    and v.rejection_reason = 'DELIVERY_TERMINAL_UNSENT' then
    return 'SYSTEM_FAILURE';
  end if;

  if v.phase <> 'PENDING_DELIVERY' then
    return 'DELIVERY_STALE';
  end if;

  update public.invitations
  set phase = 'CANCELLED',
      dispatch_receipt = left(trim(p_provider_receipt), 160),
      rejection_reason = 'DELIVERY_TERMINAL_UNSENT',
      phase_version = phase_version + 1
  where id = v.id;

  update public.matching_requests
  set status = 'PENDING_SELECTION',
      version = version + 1,
      updated_at = clock_timestamp()
  where id = v.request_id
    and status = 'OFFERED';

  update public.outbox_messages
  set status = 'DEAD',
      updated_at = clock_timestamp()
  where aggregate_type = 'invitation'
    and aggregate_id = v.id
    and status in ('PENDING', 'LEASED');

  perform public.append_invitation_phase(v.id, 'CANCELLED', null, 'SYSTEM');
  perform public.record_audit_event(
    null,
    null,
    'system',
    'SERVER',
    null,
    null,
    'invitation-delivery',
    'TERMINAL_UNSENT',
    'DELIVERY_TERMINAL_UNSENT',
    'SUCCESS',
    jsonb_build_object('invitation_id', v.id)
  );

  return 'SYSTEM_FAILURE';
end
$$;

revoke all on function public.record_dispatch_terminal_unsent(uuid, text, text) from public;
grant execute on function public.record_dispatch_terminal_unsent(uuid, text, text) to service_role;
