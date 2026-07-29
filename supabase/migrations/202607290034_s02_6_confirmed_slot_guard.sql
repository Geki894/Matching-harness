-- Defense in depth for every room-confirmation path.  The invitation keeps
-- the canonical slot token; a client-provided start instant may never replace
-- that decision after final acceptance.
create or replace function public.guard_confirmed_meeting_slot()
returns trigger language plpgsql security definer set search_path=public,pg_temp as $$
declare v_slot text; v_start timestamptz;
begin
  select selected_slot into v_slot from public.invitations where id=new.invitation_id;
  if v_slot like '%|%' then
    begin
      v_start := split_part(v_slot,'|',2)::timestamptz;
    exception when invalid_text_representation then
      raise exception 'MEETING_CONFLICT_OR_STALE' using errcode='23P01';
    end;
    if v_start is distinct from new.starts_at then
      raise exception 'MEETING_CONFLICT_OR_STALE' using errcode='23P01';
    end if;
  end if;
  return new;
end $$;

drop trigger if exists meetings_confirmed_slot_guard on public.meetings;
create trigger meetings_confirmed_slot_guard
  before insert on public.meetings
  for each row execute function public.guard_confirmed_meeting_slot();
