create or replace function public.cancel_room_meeting_v2(p_token_hash text,p_meeting_id uuid,p_reason text,p_idempotency_key text)
returns text language plpgsql security definer set search_path=public,pg_temp as $$
declare v public.meetings%rowtype; v_invitation public.invitations%rowtype; v_request public.matching_requests%rowtype;
  v_group uuid; v_account uuid; v_profile uuid; v_side text; v_late_id uuid;
begin
  select * into v from public.meetings where id=p_meeting_id for update;
  select * into v_invitation from public.invitations where id=v.invitation_id;
  select * into v_request from public.matching_requests where id=v_invitation.request_id;
  v_group:=public.authorized_group_for_session(p_token_hash);
  select s.account_id into v_account from public.app_sessions s join public.authority_epochs e on e.account_id=s.account_id and e.epoch=s.authority_epoch
    where s.token_hash=p_token_hash and s.revoked_at is null and s.idle_expires_at>clock_timestamp() and s.absolute_expires_at>clock_timestamp();
  select id into v_profile from public.professional_profiles where account_id=v_account and active;
  if v.id is null or v.status<>'CONFIRMED' or length(trim(coalesce(p_reason,'')))=0 then return 'MEETING_CONFLICT_OR_STALE'; end if;
  if v_group=v_request.group_id then v_side:='GROUP'; elsif v_profile=v_invitation.candidate_profile_id then v_side:='PROFESSIONAL'; else return 'MEETING_CONFLICT_OR_STALE'; end if;
  if clock_timestamp()>=v.starts_at then return 'MEETING_CONFLICT_OR_STALE'; end if;
  if clock_timestamp()>v.starts_at-interval '12 hours' then
    select id into v_late_id from public.late_cancellation_requests
      where meeting_id=v.id and meeting_version=v.version and requested_by=v_side and status='PENDING' for update;
    if v_late_id is not null then return 'LATE_CANCELLATION_REQUESTED'; end if;
    insert into public.late_cancellation_requests(meeting_id,meeting_version,requested_by,reason,idempotency_key)
    values(v.id,v.version,v_side,left(trim(p_reason),500),p_idempotency_key);
    return 'LATE_CANCELLATION_REQUESTED';
  end if;
  update public.meetings set status='CANCELLED',cancellation_reason=left(trim(p_reason),500),provisioning_state='CANCELLED',version=version+1 where id=v.id;
  update public.room_reservations set status='CANCELLED' where room_id=v.room_id and status='CONFIRMED' and time_range @> v.starts_at;
  update public.professional_reservations set status='CANCELLED' where meeting_id=v.id and status='CONFIRMED';
  perform public.enqueue_outbox_message('notification.meeting-cancelled','meeting',v.id,gen_random_uuid(),p_idempotency_key||':notice',jsonb_build_object('meeting_id',v.id));
  return 'CANCELLED';
end $$;

revoke all on function public.cancel_room_meeting_v2(text,uuid,text,text) from public;
grant execute on function public.cancel_room_meeting_v2(text,uuid,text,text) to service_role;
