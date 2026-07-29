create or replace function public.guard_meeting_final_window()
returns trigger language plpgsql security definer set search_path=public,pg_temp as $$
begin
  if old.status='CONFIRMED'
    and clock_timestamp() >= old.starts_at - interval '6 hours'
    and clock_timestamp() < old.starts_at
    and (
      new.mode is distinct from old.mode
      or new.room_id is distinct from old.room_id
      or new.starts_at is distinct from old.starts_at
      or new.ends_at is distinct from old.ends_at
    ) then
    raise exception 'FINAL_WINDOW_IMMUTABLE' using errcode='23P01';
  end if;
  return new;
end $$;

drop trigger if exists meetings_final_window_guard on public.meetings;
create trigger meetings_final_window_guard
before update of mode, room_id, starts_at, ends_at on public.meetings
for each row execute function public.guard_meeting_final_window();
