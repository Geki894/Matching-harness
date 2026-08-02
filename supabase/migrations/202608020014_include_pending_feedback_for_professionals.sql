-- Keep a meeting visible to the Mentor/Investor until both sides have submitted feedback.
-- AWAITING_FEEDBACK means the other participant has already reported and this participant still can act.
create or replace function public.read_profile_confirmed_meetings(p_token_hash text)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_account uuid;
  v_profile uuid;
begin
  select s.account_id into v_account
  from public.app_sessions s
  join public.authority_epochs e
    on e.account_id = s.account_id
   and e.epoch = s.authority_epoch
  where s.token_hash = p_token_hash
    and s.revoked_at is null
    and s.idle_expires_at > clock_timestamp()
    and s.absolute_expires_at > clock_timestamp();

  select id into v_profile
  from public.professional_profiles
  where account_id = v_account
    and active;

  if v_profile is null then
    return jsonb_build_object('outcome', 'FORBIDDEN');
  end if;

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
        'mode', m.mode,
        'status', m.status
      ) order by m.starts_at)
      from public.meetings m
      join public.invitations i on i.id = m.invitation_id
      join public.matching_requests mr on mr.id = i.request_id
      join public.projects p on p.id = mr.project_id
      join public.groups g on g.id = mr.group_id
      left join public.rooms r on r.id = m.room_id
      left join public.calendar_event_projections cep
        on cep.meeting_id = m.id
       and cep.status = 'ACTIVE'
      where i.candidate_profile_id = v_profile
        and m.status in ('CONFIRMED', 'AWAITING_FEEDBACK')
    ), '[]'::jsonb)
  );
end
$$;
