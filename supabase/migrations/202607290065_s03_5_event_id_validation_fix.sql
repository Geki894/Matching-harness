alter table public.calendar_event_projections
  drop constraint if exists calendar_event_projections_provider_event_id_check;
alter table public.calendar_event_projections
  add constraint calendar_event_projections_provider_event_id_check
  check (
    provider_event_id ~ '^[a-v0-9]+$'
    and char_length(provider_event_id) between 5 and 1024
  );

create or replace function public.commit_online_meeting_resource(
  p_meeting_id uuid,
  p_provider_event_id text,
  p_meet_url text
)
returns text
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_meeting public.meetings%rowtype;
  v_request public.matching_requests%rowtype;
begin
  select * into v_meeting from public.meetings where id = p_meeting_id for update;
  if v_meeting.id is null
    or v_meeting.mode <> 'TRUC_TUYEN'
    or v_meeting.status <> 'PROVISIONING'
    or v_meeting.provisioning_state <> 'ONLINE_PENDING'
    or p_provider_event_id !~ '^[a-v0-9]+$'
    or char_length(p_provider_event_id) not between 5 and 1024
    or p_meet_url !~ '^https://meet[.]google[.]com/[a-z-]+$' then
    return 'MEETING_CONFLICT_OR_STALE';
  end if;

  insert into public.calendar_event_projections(meeting_id, provider_event_id, meet_url)
  values (v_meeting.id, p_provider_event_id, p_meet_url);
  select mr.* into v_request
  from public.invitations i
  join public.matching_requests mr on mr.id = i.request_id
  where i.id = v_meeting.invitation_id
  for update;
  update public.meetings
  set status = 'CONFIRMED', provisioning_state = 'ONLINE_COMMITTED'
  where id = v_meeting.id;
  update public.matching_requests
  set status = 'FULFILLED', version = version + 1, updated_at = clock_timestamp()
  where id = v_request.id;
  perform public.enqueue_outbox_message(
    'notification.meeting-confirmed', 'meeting', v_meeting.id, gen_random_uuid(),
    'online-meeting:' || v_meeting.id::text || ':notice',
    jsonb_build_object('meeting_id', v_meeting.id)
  );
  perform public.record_audit_event(
    null, null, 'group', 'SERVER', null, null, 'meeting', 'CONFIRM_ONLINE',
    '', 'SUCCESS', jsonb_build_object('meeting_id', v_meeting.id)
  );
  return 'CONFIRMED';
exception when unique_violation then
  return 'MEETING_CONFLICT_OR_STALE';
end
$$;
