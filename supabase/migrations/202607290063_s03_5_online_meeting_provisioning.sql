alter table public.meetings drop constraint if exists meetings_provisioning_state_check;
alter table public.meetings
  add constraint meetings_provisioning_state_check
  check (provisioning_state in (
    'PENDING',
    'ROOM_COMMITTED',
    'ONLINE_PENDING',
    'ONLINE_COMMITTED',
    'CONFIRMED',
    'CANCELLED'
  ));

create table public.calendar_event_projections (
  meeting_id uuid primary key references public.meetings(id) on delete cascade,
  provider_event_id text not null unique check (
    provider_event_id ~ '^[a-v0-9]+$'
    and char_length(provider_event_id) between 5 and 1024
  ),
  meet_url text not null check (meet_url ~ '^https://meet[.]google[.]com/[a-z-]+$'),
  generation integer not null default 1 check (generation > 0),
  status text not null default 'ACTIVE' check (status in ('ACTIVE', 'CANCELLED')),
  created_at timestamptz not null default clock_timestamp(),
  cancelled_at timestamptz
);

alter table public.calendar_event_projections enable row level security;
alter table public.calendar_event_projections force row level security;
revoke all on public.calendar_event_projections from anon, authenticated, service_role;

create or replace function public.start_online_meeting_provisioning(
  p_token_hash text,
  p_invitation_id uuid,
  p_expected_invitation_version integer,
  p_idempotency_key text
)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_execution jsonb;
  v_execution_id uuid;
  v_result jsonb;
  v_group uuid;
  v_invitation public.invitations%rowtype;
  v_request public.matching_requests%rowtype;
  v_starts_at timestamptz;
  v_ends_at timestamptz;
  v_meeting_id uuid;
  v_participants integer;
begin
  v_execution := public.reserve_idempotency(
    'online-meeting:' || p_invitation_id::text,
    p_idempotency_key
  );
  if v_execution->>'outcome' = 'REPLAY' then
    return coalesce(v_execution->'result', jsonb_build_object('outcome', 'MEETING_CONFLICT_OR_STALE'));
  end if;
  if v_execution->>'outcome' <> 'EXECUTE' then
    return jsonb_build_object('outcome', 'MEETING_CONFLICT_OR_STALE');
  end if;
  v_execution_id := (v_execution->>'executionId')::uuid;

  v_group := public.authorized_group_for_session(p_token_hash);
  select * into v_invitation from public.invitations where id = p_invitation_id for update;
  select * into v_request from public.matching_requests where id = v_invitation.request_id for update;
  begin
    v_starts_at := split_part(v_invitation.selected_slot, '|', 2)::timestamptz;
  exception when invalid_text_representation then
    v_starts_at := null;
  end;

  if v_group is null
    or v_invitation.id is null
    or v_request.group_id <> v_group
    or v_invitation.phase <> 'ACCEPTED'
    or v_invitation.phase_version <> p_expected_invitation_version
    or v_invitation.mode <> 'TRUC_TUYEN'
    or v_starts_at is null
    or v_starts_at <= clock_timestamp() + interval '12 hours' then
    v_result := jsonb_build_object('outcome', 'MEETING_CONFLICT_OR_STALE');
    perform public.complete_idempotency(v_execution_id, v_result);
    return v_result;
  end if;

  v_ends_at := v_starts_at + interval '90 minutes';
  select count(*) + 1 into v_participants
  from public.group_members
  where group_id = v_group and active;

  insert into public.meetings(
    invitation_id, starts_at, ends_at, mode, status, participant_count, provisioning_state
  ) values (
    v_invitation.id, v_starts_at, v_ends_at, 'TRUC_TUYEN', 'PROVISIONING',
    v_participants, 'ONLINE_PENDING'
  ) returning id into v_meeting_id;

  insert into public.professional_reservations(candidate_profile_id, time_range, meeting_id)
  values (
    v_invitation.candidate_profile_id,
    tstzrange(v_starts_at, v_ends_at, '[)'),
    v_meeting_id
  );

  insert into public.meeting_participants(meeting_id, email, participant_kind)
  select v_meeting_id, email, 'GROUP_MEMBER'
  from public.group_members
  where group_id = v_group and active;
  insert into public.meeting_participants(meeting_id, email, participant_kind)
  select v_meeting_id, a.email, 'PROFESSIONAL'
  from public.professional_profiles p
  join public.accounts a on a.id = p.account_id
  where p.id = v_invitation.candidate_profile_id;

  v_result := jsonb_build_object(
    'outcome', 'PROVISIONING',
    'meetingId', v_meeting_id,
    'projectTitle', (select title from public.projects where id = v_request.project_id),
    'startsAt', v_starts_at,
    'endsAt', v_ends_at,
    'attendees', coalesce((
      select jsonb_agg(email order by email)
      from public.meeting_participants
      where meeting_id = v_meeting_id
    ), '[]'::jsonb)
  );
  perform public.complete_idempotency(v_execution_id, v_result);
  return v_result;
exception when exclusion_violation then
  v_result := jsonb_build_object('outcome', 'MEETING_CONFLICT_OR_STALE');
  if v_execution_id is not null then
    perform public.complete_idempotency(v_execution_id, v_result);
  end if;
  return v_result;
end
$$;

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
  set status = 'CONFIRMED',
      provisioning_state = 'ONLINE_COMMITTED'
  where id = v_meeting.id;
  update public.matching_requests
  set status = 'FULFILLED',
      version = version + 1,
      updated_at = clock_timestamp()
  where id = v_request.id;
  perform public.enqueue_outbox_message(
    'notification.meeting-confirmed',
    'meeting',
    v_meeting.id,
    gen_random_uuid(),
    'online-meeting:' || v_meeting.id::text || ':notice',
    jsonb_build_object('meeting_id', v_meeting.id)
  );
  perform public.record_audit_event(
    null, null, 'group', 'SERVER', null, null,
    'meeting', 'CONFIRM_ONLINE', '', 'SUCCESS',
    jsonb_build_object('meeting_id', v_meeting.id)
  );
  return 'CONFIRMED';
exception when unique_violation then
  return 'MEETING_CONFLICT_OR_STALE';
end
$$;

create or replace function public.read_online_meeting_for_group(
  p_token_hash text,
  p_meeting_id uuid
)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_group uuid;
begin
  v_group := public.authorized_group_for_session(p_token_hash);
  if v_group is null then return jsonb_build_object('outcome', 'FORBIDDEN'); end if;
  return coalesce((
    select jsonb_build_object(
      'outcome', 'PROVISIONING',
      'meetingId', m.id,
      'projectTitle', p.title,
      'startsAt', m.starts_at,
      'endsAt', m.ends_at,
      'attendees', coalesce((
        select jsonb_agg(mp.email order by mp.email)
        from public.meeting_participants mp where mp.meeting_id = m.id
      ), '[]'::jsonb)
    )
    from public.meetings m
    join public.invitations i on i.id = m.invitation_id
    join public.matching_requests mr on mr.id = i.request_id
    join public.projects p on p.id = mr.project_id
    where m.id = p_meeting_id
      and mr.group_id = v_group
      and m.mode = 'TRUC_TUYEN'
      and m.status = 'PROVISIONING'
  ), jsonb_build_object('outcome', 'MEETING_CONFLICT_OR_STALE'));
end
$$;

revoke all on function public.start_online_meeting_provisioning(text, uuid, integer, text) from public;
revoke all on function public.commit_online_meeting_resource(uuid, text, text) from public;
revoke all on function public.read_online_meeting_for_group(text, uuid) from public;
grant execute on function public.start_online_meeting_provisioning(text, uuid, integer, text) to service_role;
grant execute on function public.commit_online_meeting_resource(uuid, text, text) to service_role;
grant execute on function public.read_online_meeting_for_group(text, uuid) to service_role;
