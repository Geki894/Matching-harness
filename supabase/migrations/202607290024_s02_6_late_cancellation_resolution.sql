create or replace function public.resolve_late_cancellation_as_admin(
  p_admin_token_hash text, p_late_request_id uuid, p_decision text, p_reason text default null
) returns text language plpgsql security definer set search_path=public,pg_temp as $$
declare v_request public.late_cancellation_requests%rowtype; v_meeting public.meetings%rowtype;
  v_admin_account uuid; v_is_admin boolean;
begin
  select s.account_id into v_admin_account from public.app_sessions s join public.authority_epochs e on e.account_id=s.account_id and e.epoch=s.authority_epoch
    where s.token_hash=p_admin_token_hash and s.revoked_at is null and s.idle_expires_at>clock_timestamp() and s.absolute_expires_at>clock_timestamp();
  select exists(select 1 from public.role_assignments where account_id=v_admin_account and role='QUAN_TRI' and active) into v_is_admin;
  if not v_is_admin then return 'FORBIDDEN'; end if;
  select * into v_request from public.late_cancellation_requests where id=p_late_request_id for update;
  select * into v_meeting from public.meetings where id=v_request.meeting_id for update;
  if v_request.id is null or v_request.status<>'PENDING' or v_meeting.id is null or v_meeting.status<>'CONFIRMED' then return 'LATE_REQUEST_STALE'; end if;
  if clock_timestamp()>=v_meeting.starts_at then
    update public.late_cancellation_requests set status='EXPIRED_AT_START',resolved_at=clock_timestamp() where meeting_id=v_meeting.id and status='PENDING';
    return 'LATE_REQUEST_EXPIRED';
  end if;
  if p_decision='DENY' then
    update public.late_cancellation_requests set status='DENIED',resolved_at=clock_timestamp() where id=v_request.id;
    return 'DENIED';
  end if;
  if p_decision<>'APPROVE' then return 'LATE_REQUEST_STALE'; end if;
  update public.meetings set status='CANCELLED',cancellation_reason=left(coalesce(nullif(trim(p_reason),''),'Admin phe duyet huy muon'),500),provisioning_state='CANCELLED',version=version+1 where id=v_meeting.id and status='CONFIRMED';
  if not found then return 'LATE_REQUEST_STALE'; end if;
  update public.room_reservations set status='CANCELLED' where room_id=v_meeting.room_id and status='CONFIRMED' and time_range @> v_meeting.starts_at;
  update public.professional_reservations set status='CANCELLED' where meeting_id=v_meeting.id and status='CONFIRMED';
  update public.late_cancellation_requests set status='SUPERSEDED_BY_CANCELLATION',resolved_at=clock_timestamp() where meeting_id=v_meeting.id and status='PENDING' and id<>v_request.id;
  update public.late_cancellation_requests set status='APPROVED',resolved_at=clock_timestamp() where id=v_request.id;
  perform public.enqueue_outbox_message('notification.meeting-cancelled','meeting',v_meeting.id,gen_random_uuid(),'late-cancellation:'||v_request.id::text,jsonb_build_object('meeting_id',v_meeting.id));
  perform public.record_audit_event(v_admin_account,null,'admin','SERVER',null,null,'meeting','APPROVE_LATE_CANCELLATION','', 'SUCCESS',jsonb_build_object('meeting_id',v_meeting.id,'late_request_id',v_request.id));
  return 'APPROVED';
end $$;

revoke all on function public.resolve_late_cancellation_as_admin(text,uuid,text,text) from public;
grant execute on function public.resolve_late_cancellation_as_admin(text,uuid,text,text) to service_role;
