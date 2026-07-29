create or replace function public.confirm_room_meeting_for_group(p_token_hash text,p_invitation_id uuid,p_room_code text,p_expected_invitation_version integer,p_idempotency_key text)
returns jsonb language plpgsql security definer set search_path=public,pg_temp as $$
declare v_slot text; v_starts_at timestamptz;
begin
  select selected_slot into v_slot from public.invitations where id=p_invitation_id;
  if v_slot not like '%|%' then return jsonb_build_object('outcome','MEETING_CONFLICT_OR_STALE'); end if;
  begin v_starts_at:=split_part(v_slot,'|',2)::timestamptz; exception when invalid_text_representation then return jsonb_build_object('outcome','MEETING_CONFLICT_OR_STALE'); end;
  return public.confirm_room_meeting_v2(p_token_hash,p_invitation_id,p_room_code,v_starts_at,p_expected_invitation_version,p_idempotency_key);
end $$;

create or replace function public.read_group_room_confirmations(p_token_hash text)
returns jsonb language plpgsql security definer set search_path=public,pg_temp as $$
declare v_group uuid;
begin
  v_group:=public.authorized_group_for_session(p_token_hash);
  if v_group is null then return jsonb_build_object('outcome','FORBIDDEN'); end if;
  return jsonb_build_object('outcome','OK','meetings',coalesce((
    select jsonb_agg(jsonb_build_object('invitationId',i.id,'phaseVersion',i.phase_version,'projectTitle',p.title,'candidateName',i.candidate_name,'mode',i.mode,'selectedSlot',i.selected_slot) order by i.created_at desc)
    from public.invitations i join public.matching_requests mr on mr.id=i.request_id join public.projects p on p.id=mr.project_id
    where mr.group_id=v_group and i.phase='ACCEPTED' and i.mode='TRUC_TIEP'
  ),'[]'::jsonb),'rooms',coalesce((select jsonb_agg(jsonb_build_object('code',code,'name',name,'capacity',capacity) order by code) from public.rooms where active),'[]'::jsonb));
end $$;

revoke all on function public.confirm_room_meeting_for_group(text,uuid,text,integer,text), public.read_group_room_confirmations(text) from public;
grant execute on function public.confirm_room_meeting_for_group(text,uuid,text,integer,text), public.read_group_room_confirmations(text) to service_role;
