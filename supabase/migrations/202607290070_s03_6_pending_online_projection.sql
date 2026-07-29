create or replace function public.read_group_room_confirmations(p_token_hash text)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare v_group uuid;
begin
  v_group := public.authorized_group_for_session(p_token_hash);
  if v_group is null then return jsonb_build_object('outcome', 'FORBIDDEN'); end if;
  return jsonb_build_object(
    'outcome', 'OK',
    'meetings', coalesce((
      select jsonb_agg(jsonb_build_object(
        'invitationId', i.id,
        'phaseVersion', i.phase_version,
        'projectTitle', p.title,
        'candidateName', i.candidate_name,
        'mode', i.mode,
        'pendingMeetingId', pending.id,
        'recoveryAttempts', coalesce(ri.attempt_count, 0)
      ) order by i.created_at desc)
      from public.invitations i
      join public.matching_requests mr on mr.id = i.request_id
      join public.projects p on p.id = mr.project_id
      left join public.meetings pending
        on pending.invitation_id = i.id
       and pending.status = 'PROVISIONING'
      left join public.resource_recovery_incidents ri on ri.meeting_id = pending.id
      where mr.group_id = v_group
        and i.phase = 'ACCEPTED'
        and not exists (
          select 1 from public.meetings confirmed
          where confirmed.invitation_id = i.id and confirmed.status = 'CONFIRMED'
        )
    ), '[]'::jsonb),
    'confirmedMeetings', coalesce((
      select jsonb_agg(jsonb_build_object(
        'meetingId', m.id,
        'projectTitle', p.title,
        'roomName', r.name,
        'meetUrl', cep.meet_url,
        'startsAt', m.starts_at,
        'mode', m.mode
      ) order by m.starts_at)
      from public.meetings m
      join public.invitations i on i.id = m.invitation_id
      join public.matching_requests mr on mr.id = i.request_id
      join public.projects p on p.id = mr.project_id
      left join public.rooms r on r.id = m.room_id
      left join public.calendar_event_projections cep
        on cep.meeting_id = m.id and cep.status = 'ACTIVE'
      where mr.group_id = v_group and m.status = 'CONFIRMED'
    ), '[]'::jsonb),
    'rooms', coalesce((
      select jsonb_agg(jsonb_build_object(
        'code', code, 'name', name, 'capacity', capacity
      ) order by code)
      from public.rooms where active
    ), '[]'::jsonb)
  );
end
$$;
