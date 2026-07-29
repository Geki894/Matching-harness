create extension if not exists btree_gist;

create table public.taxonomy_nodes (
  id uuid primary key default gen_random_uuid(),
  code text not null unique check (code ~ '^[A-Z0-9_-]{2,48}$'),
  label_vi text not null check (length(trim(label_vi)) between 2 and 120),
  kind text not null check (kind in ('NGANH', 'CHUYEN_MON', 'QUAN_TAM')),
  active boolean not null default true,
  created_at timestamptz not null default clock_timestamp()
);

create table public.schedule_versions (
  id uuid primary key default gen_random_uuid(),
  version_no integer not null unique check (version_no > 0),
  timezone text not null default 'Asia/Ho_Chi_Minh' check (timezone = 'Asia/Ho_Chi_Minh'),
  active boolean not null default false,
  created_at timestamptz not null default clock_timestamp()
);

create unique index schedule_versions_one_active
  on public.schedule_versions ((active)) where active;

create table public.slot_versions (
  id uuid primary key default gen_random_uuid(),
  schedule_version_id uuid not null references public.schedule_versions(id) on delete cascade,
  weekday smallint not null check (weekday between 1 and 6),
  slot_number smallint not null check (slot_number between 1 and 4),
  starts_at time not null,
  ends_at time not null,
  supported_modes text[] not null default array['TRUC_TIEP', 'TRUC_TUYEN']::text[],
  active boolean not null default true,
  unique (schedule_version_id, weekday, slot_number),
  check (ends_at > starts_at),
  check (cardinality(supported_modes) between 1 and 2),
  check (supported_modes <@ array['TRUC_TIEP', 'TRUC_TUYEN']::text[])
);

create table public.rooms (
  id uuid primary key default gen_random_uuid(),
  code text not null unique,
  name text not null,
  capacity integer not null check (capacity between 1 and 500),
  active boolean not null default true,
  created_at timestamptz not null default clock_timestamp()
);

create table public.room_capabilities (
  room_id uuid not null references public.rooms(id) on delete cascade,
  capability text not null check (capability in ('MAY_CHIEU', 'BANG_VIET', 'VIDEO_CONFERENCE', 'ACCESSIBLE')),
  primary key (room_id, capability)
);

create table public.room_reservations (
  id uuid primary key default gen_random_uuid(),
  room_id uuid not null references public.rooms(id),
  time_range tstzrange not null,
  participant_count integer not null check (participant_count > 0),
  status text not null default 'HELD' check (status in ('HELD', 'CONFIRMED', 'CANCELLED')),
  created_at timestamptz not null default clock_timestamp(),
  check (not isempty(time_range))
);

alter table public.room_reservations add constraint room_reservations_no_overlap
  exclude using gist (room_id with =, time_range with &&)
  where (status in ('HELD', 'CONFIRMED'));

alter table public.taxonomy_nodes enable row level security;
alter table public.schedule_versions enable row level security;
alter table public.slot_versions enable row level security;
alter table public.rooms enable row level security;
alter table public.room_capabilities enable row level security;
alter table public.room_reservations enable row level security;
alter table public.taxonomy_nodes force row level security;
alter table public.schedule_versions force row level security;
alter table public.slot_versions force row level security;
alter table public.rooms force row level security;
alter table public.room_capabilities force row level security;
alter table public.room_reservations force row level security;
revoke all on public.taxonomy_nodes, public.schedule_versions, public.slot_versions, public.rooms, public.room_capabilities, public.room_reservations from anon, authenticated, service_role;

create or replace function public.seed_matching_foundation()
returns text
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_schedule_id uuid;
begin
  insert into public.taxonomy_nodes(code, label_vi, kind) values
    ('CONG_NGHE', 'Công nghệ', 'NGANH'),
    ('KINH_DOANH', 'Kinh doanh', 'NGANH'),
    ('MARKETING', 'Marketing', 'NGANH'),
    ('SAN_PHAM', 'Phát triển sản phẩm', 'CHUYEN_MON'),
    ('DAU_TU', 'Đầu tư khởi nghiệp', 'QUAN_TAM')
  on conflict (code) do update set label_vi = excluded.label_vi, kind = excluded.kind, active = true;

  insert into public.schedule_versions(version_no, active)
  values (1, true)
  on conflict (version_no) do update set active = true
  returning id into v_schedule_id;

  update public.schedule_versions set active = false where id <> v_schedule_id and active;

  insert into public.slot_versions(schedule_version_id, weekday, slot_number, starts_at, ends_at)
  select v_schedule_id, d.weekday, s.slot_number, s.starts_at, s.ends_at
  from (values (1::smallint), (2::smallint), (3::smallint), (4::smallint), (5::smallint), (6::smallint)) as d(weekday)
  cross join (values
    (1::smallint, time '08:00', time '09:30'),
    (2::smallint, time '10:00', time '11:30'),
    (3::smallint, time '13:30', time '15:00'),
    (4::smallint, time '15:30', time '17:00')
  ) as s(slot_number, starts_at, ends_at)
  on conflict (schedule_version_id, weekday, slot_number) do update
    set starts_at = excluded.starts_at, ends_at = excluded.ends_at, active = true;

  insert into public.rooms(code, name, capacity) values
    ('A-201', 'Phòng A-201', 12),
    ('B-304', 'Phòng B-304', 24),
    ('C-108', 'Phòng C-108', 40)
  on conflict (code) do update set name = excluded.name, capacity = excluded.capacity, active = true;

  insert into public.room_capabilities(room_id, capability)
  select r.id, c.capability
  from public.rooms r
  cross join (values ('MAY_CHIEU'::text), ('BANG_VIET'::text), ('VIDEO_CONFERENCE'::text)) as c(capability)
  on conflict do nothing;

  return 'SEEDED';
end
$$;

revoke all on function public.seed_matching_foundation() from public;
grant execute on function public.seed_matching_foundation() to service_role;
