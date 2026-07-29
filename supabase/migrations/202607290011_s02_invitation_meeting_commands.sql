create or replace function public.respond_to_invitation(p_invitation_id uuid,p_action text,p_slot text default null,p_mode text default null)
returns text language plpgsql security definer set search_path=public,pg_temp as $$
declare v public.invitations%rowtype;
begin
 select * into v from public.invitations where id=p_invitation_id for update;
 if v.id is null or v.phase not in ('OFFERED','COUNTERED') or v.expires_at<=clock_timestamp() then return 'INVITATION_UNAVAILABLE'; end if;
 if p_action='REJECT' then update public.invitations set phase='REJECTED' where id=v.id; return 'REJECTED'; end if;
 if p_action='COUNTER' then update public.invitations set phase='COUNTERED',selected_slot=p_slot,mode=p_mode,expires_at=clock_timestamp()+interval '12 hours' where id=v.id; return 'COUNTERED'; end if;
 if p_action='ACCEPT' and p_slot is not null and p_mode in ('TRUC_TIEP','TRUC_TUYEN') then update public.invitations set phase='ACCEPTED',selected_slot=p_slot,mode=p_mode where id=v.id; return 'ACCEPTED'; end if;
 return 'SLOT_OR_MODE_INVALID';
end $$;

create or replace function public.confirm_room_meeting(p_invitation_id uuid,p_room_code text,p_starts_at timestamptz,p_participants integer)
returns text language plpgsql security definer set search_path=public,pg_temp as $$
declare v public.invitations%rowtype; room_uuid uuid; meeting_uuid uuid;
begin
 select * into v from public.invitations where id=p_invitation_id for update;
 if v.id is null or v.phase<>'ACCEPTED' then return 'MEETING_CONFLICT_OR_STALE'; end if;
 select id into room_uuid from public.rooms where code=p_room_code and active and capacity>=p_participants;
 if room_uuid is null then return 'MEETING_CONFLICT_OR_STALE'; end if;
 insert into public.room_reservations(room_id,time_range,participant_count,status) values(room_uuid,tstzrange(p_starts_at,p_starts_at+interval '90 minutes','[)'),p_participants,'CONFIRMED');
 insert into public.meetings(invitation_id,room_id,starts_at,mode) values(v.id,room_uuid,p_starts_at,v.mode) returning id into meeting_uuid;
 update public.matching_requests set status='FULFILLED',updated_at=clock_timestamp(),version=version+1 where id=v.request_id;
 return 'CONFIRMED';
exception when exclusion_violation then return 'MEETING_CONFLICT_OR_STALE';
end $$;

create or replace function public.cancel_room_meeting(p_meeting_id uuid,p_reason text)
returns text language plpgsql security definer set search_path=public,pg_temp as $$
declare v public.meetings%rowtype;
begin
 select * into v from public.meetings where id=p_meeting_id for update;
 if v.id is null or v.status<>'CONFIRMED' then return 'MEETING_CONFLICT_OR_STALE'; end if;
 if v.starts_at-clock_timestamp()<interval '12 hours' then return 'LATE_CANCELLATION_REQUIRED'; end if;
 if length(trim(coalesce(p_reason,'')))=0 then return 'CANCELLATION_REASON_REQUIRED'; end if;
 update public.meetings set status='CANCELLED',cancellation_reason=left(trim(p_reason),500) where id=v.id;
 update public.room_reservations set status='CANCELLED' where room_id=v.room_id and status='CONFIRMED' and time_range @> v.starts_at;
 return 'CANCELLED';
end $$;
revoke all on function public.respond_to_invitation(uuid,text,text,text),public.confirm_room_meeting(uuid,text,timestamptz,integer),public.cancel_room_meeting(uuid,text) from public;
grant execute on function public.respond_to_invitation(uuid,text,text,text),public.confirm_room_meeting(uuid,text,timestamptz,integer),public.cancel_room_meeting(uuid,text) to service_role;
