create or replace function public.read_schedule_foundation()
returns jsonb
language sql
security definer
set search_path = public, pg_temp
as $$
  select jsonb_build_object(
    'timezone', coalesce((select timezone from public.schedule_versions where active limit 1), 'Asia/Ho_Chi_Minh'),
    'slots', coalesce((
      select jsonb_agg(jsonb_build_object(
        'weekday', s.weekday,
        'slotNumber', s.slot_number,
        'startsAt', to_char(s.starts_at, 'HH24:MI'),
        'endsAt', to_char(s.ends_at, 'HH24:MI')
      ) order by s.weekday, s.slot_number)
      from public.slot_versions s
      join public.schedule_versions v on v.id = s.schedule_version_id and v.active
      where s.active
    ), '[]'::jsonb),
    'rooms', coalesce((
      select jsonb_agg(jsonb_build_object(
        'code', r.code,
        'name', r.name,
        'capacity', r.capacity,
        'capabilities', coalesce((select jsonb_agg(c.capability order by c.capability) from public.room_capabilities c where c.room_id = r.id), '[]'::jsonb)
      ) order by r.code)
      from public.rooms r where r.active
    ), '[]'::jsonb)
  );
$$;

revoke all on function public.read_schedule_foundation() from public;
grant execute on function public.read_schedule_foundation() to service_role;
