create or replace function public.read_group_room_confirmations(p_token_hash text)
returns jsonb language plpgsql security definer set search_path=public,pg_temp as $$
declare v_group uuid;
begin
  v_group:=public.authorized_group_for_session(p_token_hash);
  if v_group is null then return jsonb_build_object('outcome','FORBIDDEN'); end if;
  return jsonb_build_object('outcome','OK',
    'meetings',coalesce((select jsonb_agg(jsonb_build_object('invitationId',i.id,'phaseVersion',i.phase_version,'projectTitle',p.title,'candidateName',i.candidate_name,'mode',i.mode) order by i.created_at desc) from public.invitations i join public.matching_requests mr on mr.id=i.request_id join public.projects p on p.id=mr.project_id where mr.group_id=v_group and i.phase='ACCEPTED' and i.mode='TRUC_TIEP'),'[]'::jsonb),
    'confirmedMeetings',coalesce((select jsonb_agg(jsonb_build_object('meetingId',m.id,'projectTitle',p.title,'roomName',r.name,'startsAt',m.starts_at) order by m.starts_at) from public.meetings m join public.invitations i on i.id=m.invitation_id join public.matching_requests mr on mr.id=i.request_id join public.projects p on p.id=mr.project_id join public.rooms r on r.id=m.room_id where mr.group_id=v_group and m.status='CONFIRMED'),'[]'::jsonb),
    'rooms',coalesce((select jsonb_agg(jsonb_build_object('code',code,'name',name,'capacity',capacity) order by code) from public.rooms where active),'[]'::jsonb));
end $$;
