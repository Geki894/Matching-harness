alter table public.meetings drop constraint meetings_status_check;
alter table public.meetings add constraint meetings_status_check check (status in ('PROVISIONING','CONFIRMED','CANCELLED','COMPLETED','NO_SHOW'));
alter table public.meetings add column if not exists ends_at timestamptz;
alter table public.meetings add column if not exists version integer not null default 1;
alter table public.meetings add column if not exists participant_count integer;
alter table public.meetings add column if not exists provisioning_state text not null default 'ROOM_COMMITTED' check (provisioning_state in ('PENDING','ROOM_COMMITTED','CONFIRMED','CANCELLED'));

create table public.meeting_participants (
  meeting_id uuid not null references public.meetings(id) on delete cascade,
  email text not null,
  participant_kind text not null check (participant_kind in ('GROUP_MEMBER','PROFESSIONAL')),
  primary key (meeting_id, email)
);

create table public.professional_reservations (
  id uuid primary key default gen_random_uuid(),
  candidate_profile_id uuid not null references public.professional_profiles(id),
  time_range tstzrange not null,
  status text not null default 'CONFIRMED' check (status in ('CONFIRMED','CANCELLED')),
  meeting_id uuid unique references public.meetings(id) on delete cascade,
  check (not isempty(time_range))
);
alter table public.professional_reservations add constraint professional_reservations_no_overlap
  exclude using gist (candidate_profile_id with =, time_range with &&) where (status='CONFIRMED');

create table public.late_cancellation_requests (
  id uuid primary key default gen_random_uuid(),
  meeting_id uuid not null references public.meetings(id) on delete cascade,
  meeting_version integer not null,
  requested_by text not null check (requested_by in ('GROUP','PROFESSIONAL')),
  reason text not null check (length(trim(reason)) between 1 and 500),
  status text not null default 'PENDING' check (status in ('PENDING','APPROVED','DENIED','EXPIRED_AT_START','SUPERSEDED_BY_CANCELLATION')),
  idempotency_key text not null unique,
  created_at timestamptz not null default clock_timestamp(),
  resolved_at timestamptz
);
create unique index late_cancellation_one_active_per_side
  on public.late_cancellation_requests(meeting_id,meeting_version,requested_by) where status='PENDING';

alter table public.meeting_participants enable row level security; alter table public.meeting_participants force row level security;
alter table public.professional_reservations enable row level security; alter table public.professional_reservations force row level security;
alter table public.late_cancellation_requests enable row level security; alter table public.late_cancellation_requests force row level security;
revoke all on public.meeting_participants, public.professional_reservations, public.late_cancellation_requests from anon, authenticated, service_role;

create or replace function public.confirm_room_meeting_v2(
  p_token_hash text, p_invitation_id uuid, p_room_code text, p_starts_at timestamptz,
  p_expected_invitation_version integer, p_idempotency_key text
) returns jsonb language plpgsql security definer set search_path=public,pg_temp as $$
declare v_group uuid; v_invitation public.invitations%rowtype; v_request public.matching_requests%rowtype;
  v_room public.rooms%rowtype; v_participants integer; v_ends_at timestamptz := p_starts_at+interval '90 minutes';
  v_meeting_id uuid; v_execution jsonb; v_execution_id uuid; v_result jsonb;
begin
  v_execution:=public.reserve_idempotency('room-confirmation:'||p_invitation_id::text,p_idempotency_key);
  if v_execution->>'outcome'='REPLAY' then return coalesce(v_execution->'result',jsonb_build_object('outcome','MEETING_CONFLICT_OR_STALE')); end if;
  if v_execution->>'outcome'<>'EXECUTE' then return jsonb_build_object('outcome','MEETING_CONFLICT_OR_STALE'); end if;
  v_execution_id:=(v_execution->>'executionId')::uuid;
  v_group:=public.authorized_group_for_session(p_token_hash);
  select * into v_invitation from public.invitations where id=p_invitation_id for update;
  select * into v_request from public.matching_requests where id=v_invitation.request_id for update;
  select * into v_room from public.rooms where code=upper(trim(p_room_code)) and active for update;
  if v_group is null or v_invitation.id is null or v_request.group_id<>v_group or v_invitation.phase<>'ACCEPTED'
    or v_invitation.phase_version<>p_expected_invitation_version or v_invitation.mode<>'TRUC_TIEP'
    or v_room.id is null or p_starts_at<=clock_timestamp()+interval '12 hours' then
    v_result:=jsonb_build_object('outcome','MEETING_CONFLICT_OR_STALE'); perform public.complete_idempotency(v_execution_id,v_result); return v_result;
  end if;
  select count(*)+1 into v_participants from public.group_members where group_id=v_group and active;
  if v_room.capacity<v_participants then
    v_result:=jsonb_build_object('outcome','MEETING_CONFLICT_OR_STALE'); perform public.complete_idempotency(v_execution_id,v_result); return v_result;
  end if;
  insert into public.room_reservations(room_id,time_range,participant_count,status)
  values(v_room.id,tstzrange(p_starts_at,v_ends_at,'[)'),v_participants,'CONFIRMED');
  insert into public.meetings(invitation_id,room_id,starts_at,ends_at,mode,status,participant_count,provisioning_state)
  values(v_invitation.id,v_room.id,p_starts_at,v_ends_at,'TRUC_TIEP','PROVISIONING',v_participants,'ROOM_COMMITTED') returning id into v_meeting_id;
  insert into public.professional_reservations(candidate_profile_id,time_range,meeting_id)
  values(v_invitation.candidate_profile_id,tstzrange(p_starts_at,v_ends_at,'[)'),v_meeting_id);
  insert into public.meeting_participants(meeting_id,email,participant_kind)
  select v_meeting_id,email,'GROUP_MEMBER' from public.group_members where group_id=v_group and active;
  insert into public.meeting_participants(meeting_id,email,participant_kind)
  select v_meeting_id,a.email,'PROFESSIONAL' from public.professional_profiles p join public.accounts a on a.id=p.account_id where p.id=v_invitation.candidate_profile_id;
  update public.meetings set status='CONFIRMED',provisioning_state='CONFIRMED' where id=v_meeting_id;
  update public.matching_requests set status='FULFILLED',version=version+1,updated_at=clock_timestamp() where id=v_request.id;
  perform public.enqueue_outbox_message('notification.meeting-confirmed','meeting',v_meeting_id,gen_random_uuid(),p_idempotency_key||':notice',jsonb_build_object('meeting_id',v_meeting_id));
  perform public.record_audit_event(null,null,'group','SERVER',null,p_idempotency_key,'meeting','CONFIRM_ROOM','', 'SUCCESS',jsonb_build_object('meeting_id',v_meeting_id));
  v_result:=jsonb_build_object('outcome','CONFIRMED','meetingId',v_meeting_id); perform public.complete_idempotency(v_execution_id,v_result); return v_result;
exception when exclusion_violation then
  v_result:=jsonb_build_object('outcome','MEETING_CONFLICT_OR_STALE');
  if v_execution_id is not null then perform public.complete_idempotency(v_execution_id,v_result); end if;
  return v_result;
end $$;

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
    insert into public.late_cancellation_requests(meeting_id,meeting_version,requested_by,reason,idempotency_key)
    values(v.id,v.version,v_side,left(trim(p_reason),500),p_idempotency_key)
    on conflict(idempotency_key) do update set idempotency_key=excluded.idempotency_key returning id into v_late_id;
    return case when v_late_id is null then 'LATE_CANCELLATION_REQUIRED' else 'LATE_CANCELLATION_REQUESTED' end;
  end if;
  update public.meetings set status='CANCELLED',cancellation_reason=left(trim(p_reason),500),provisioning_state='CANCELLED',version=version+1 where id=v.id;
  update public.room_reservations set status='CANCELLED' where room_id=v.room_id and status='CONFIRMED' and time_range @> v.starts_at;
  update public.professional_reservations set status='CANCELLED' where meeting_id=v.id and status='CONFIRMED';
  perform public.enqueue_outbox_message('notification.meeting-cancelled','meeting',v.id,gen_random_uuid(),p_idempotency_key||':notice',jsonb_build_object('meeting_id',v.id));
  return 'CANCELLED';
end $$;

revoke all on function public.confirm_room_meeting_v2(text,uuid,text,timestamptz,integer,text), public.cancel_room_meeting_v2(text,uuid,text,text) from public;
grant execute on function public.confirm_room_meeting_v2(text,uuid,text,timestamptz,integer,text), public.cancel_room_meeting_v2(text,uuid,text,text) to service_role;
