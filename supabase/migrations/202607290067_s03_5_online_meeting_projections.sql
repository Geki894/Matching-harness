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
        'mode', i.mode
      ) order by i.created_at desc)
      from public.invitations i
      join public.matching_requests mr on mr.id = i.request_id
      join public.projects p on p.id = mr.project_id
      where mr.group_id = v_group
        and i.phase = 'ACCEPTED'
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

create or replace function public.read_profile_confirmed_meetings(p_token_hash text)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare v_account uuid; v_profile uuid;
begin
  select s.account_id into v_account
  from public.app_sessions s
  join public.authority_epochs e
    on e.account_id = s.account_id and e.epoch = s.authority_epoch
  where s.token_hash = p_token_hash
    and s.revoked_at is null
    and s.idle_expires_at > clock_timestamp()
    and s.absolute_expires_at > clock_timestamp();
  select id into v_profile
  from public.professional_profiles
  where account_id = v_account and active;
  if v_profile is null then return jsonb_build_object('outcome', 'FORBIDDEN'); end if;
  return jsonb_build_object(
    'outcome', 'OK',
    'confirmedMeetings', coalesce((
      select jsonb_agg(jsonb_build_object(
        'meetingId', m.id,
        'projectTitle', p.title,
        'groupCode', g.code,
        'roomName', r.name,
        'meetUrl', cep.meet_url,
        'startsAt', m.starts_at,
        'mode', m.mode
      ) order by m.starts_at)
      from public.meetings m
      join public.invitations i on i.id = m.invitation_id
      join public.matching_requests mr on mr.id = i.request_id
      join public.projects p on p.id = mr.project_id
      join public.groups g on g.id = mr.group_id
      left join public.rooms r on r.id = m.room_id
      left join public.calendar_event_projections cep
        on cep.meeting_id = m.id and cep.status = 'ACTIVE'
      where i.candidate_profile_id = v_profile and m.status = 'CONFIRMED'
    ), '[]'::jsonb)
  );
end
$$;
