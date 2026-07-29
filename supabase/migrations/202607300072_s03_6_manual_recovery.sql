alter table public.calendar_event_projections
  add column if not exists provider_kind text not null default 'GOOGLE'
  check (provider_kind in ('GOOGLE', 'MANUAL'));

create table public.meeting_replacements (
  failed_meeting_id uuid primary key references public.meetings(id) on delete cascade,
  status text not null default 'OPEN' check (status in ('OPEN', 'EXPIRED', 'REPLACED')),
  expires_at timestamptz not null,
  created_at timestamptz not null default clock_timestamp()
);
alter table public.meeting_replacements enable row level security;
alter table public.meeting_replacements force row level security;
revoke all on public.meeting_replacements from anon, authenticated, service_role;

create or replace function public.resolve_online_recovery_with_manual_meet(
  p_admin_token_hash text,
  p_incident_id uuid,
  p_meet_url text
)
returns text
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_session public.app_sessions%rowtype;
  v_role public.role_assignments%rowtype;
  v_incident public.resource_recovery_incidents%rowtype;
  v_result text;
  v_event_id text;
begin
  select s.* into v_session
  from public.app_sessions s
  join public.authority_epochs e
    on e.account_id = s.account_id and e.epoch = s.authority_epoch
  where s.token_hash = p_admin_token_hash
    and s.revoked_at is null
    and s.idle_expires_at > clock_timestamp()
    and s.absolute_expires_at > clock_timestamp();
  select * into v_role from public.role_assignments
  where id = v_session.role_assignment_id and active;
  select * into v_incident
  from public.resource_recovery_incidents
  where id = p_incident_id
  for update;
  if v_session.id is null
    or v_role.role <> 'QUAN_TRI'
    or v_incident.id is null
    or v_incident.status <> 'OPEN'
    or p_meet_url !~ '^https://meet[.]google[.]com/[a-z-]+$' then
    return 'FORBIDDEN';
  end if;
  v_event_id := 'manual' || replace(v_incident.id::text, '-', '');
  v_result := public.commit_online_meeting_resource(
    v_incident.meeting_id, v_event_id, p_meet_url
  );
  if v_result <> 'CONFIRMED' then return v_result; end if;
  update public.calendar_event_projections
  set provider_kind = 'MANUAL'
  where meeting_id = v_incident.meeting_id;
  update public.resource_recovery_incidents
  set status = 'RESOLVED', resolved_at = clock_timestamp(), updated_at = clock_timestamp()
  where id = v_incident.id;
  perform public.record_audit_event(
    v_session.account_id, null, v_role.context_key, 'SERVER', null, null,
    'meeting-recovery', 'MANUAL_MEET', '', 'SUCCESS',
    jsonb_build_object('incident_id', v_incident.id, 'meeting_id', v_incident.meeting_id)
  );
  return 'CONFIRMED';
end
$$;

create or replace function public.cancel_final_online_recovery(
  p_admin_token_hash text,
  p_incident_id uuid
)
returns text
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_session public.app_sessions%rowtype;
  v_role public.role_assignments%rowtype;
  v_incident public.resource_recovery_incidents%rowtype;
  v_meeting public.meetings%rowtype;
begin
  select s.* into v_session
  from public.app_sessions s
  join public.authority_epochs e
    on e.account_id = s.account_id and e.epoch = s.authority_epoch
  where s.token_hash = p_admin_token_hash
    and s.revoked_at is null
    and s.idle_expires_at > clock_timestamp()
    and s.absolute_expires_at > clock_timestamp();
  select * into v_role from public.role_assignments
  where id = v_session.role_assignment_id and active;
  select * into v_incident
  from public.resource_recovery_incidents
  where id = p_incident_id
  for update;
  select * into v_meeting from public.meetings
  where id = v_incident.meeting_id
  for update;
  if v_session.id is null
    or v_role.role <> 'QUAN_TRI'
    or v_incident.id is null
    or v_incident.status <> 'OPEN'
    or v_meeting.status <> 'PROVISIONING'
    or v_meeting.starts_at <= clock_timestamp()
    or v_meeting.starts_at > clock_timestamp() + interval '6 hours' then
    return 'FORBIDDEN';
  end if;
  update public.meetings
  set status = 'CANCELLED',
      provisioning_state = 'CANCELLED',
      cancellation_reason = 'Không thể cấp tài nguyên cuộc họp'
  where id = v_meeting.id;
  update public.professional_reservations
  set status = 'CANCELLED'
  where meeting_id = v_meeting.id and status = 'CONFIRMED';
  update public.resource_recovery_incidents
  set status = 'CANCELLED', resolved_at = clock_timestamp(), updated_at = clock_timestamp()
  where id = v_incident.id;
  insert into public.meeting_replacements(failed_meeting_id, expires_at)
  values (v_meeting.id, clock_timestamp() + interval '24 hours')
  on conflict(failed_meeting_id) do nothing;
  perform public.enqueue_outbox_message(
    'notification.meeting-cancelled', 'meeting', v_meeting.id, gen_random_uuid(),
    'resource-failure:' || v_meeting.id::text,
    jsonb_build_object('meeting_id', v_meeting.id, 'reason', 'SYSTEM_RESOURCE_FAILURE')
  );
  perform public.record_audit_event(
    v_session.account_id, null, v_role.context_key, 'SERVER', null, null,
    'meeting-recovery', 'FINAL_NO_FAULT_CANCEL', '', 'SUCCESS',
    jsonb_build_object('incident_id', v_incident.id, 'meeting_id', v_meeting.id)
  );
  return 'CANCELLED_WITH_REPLACEMENT_WINDOW';
end
$$;

revoke all on function public.resolve_online_recovery_with_manual_meet(text, uuid, text) from public;
revoke all on function public.cancel_final_online_recovery(text, uuid) from public;
grant execute on function public.resolve_online_recovery_with_manual_meet(text, uuid, text) to service_role;
grant execute on function public.cancel_final_online_recovery(text, uuid) to service_role;
