create table public.fixture_cohorts (
  id text primary key,
  label text not null,
  egress_armed boolean not null default false,
  created_at timestamptz not null default clock_timestamp()
);
create table public.fixture_executions (
  id uuid primary key default gen_random_uuid(),
  cohort_id text not null references public.fixture_cohorts(id) on delete cascade,
  action text not null,
  created_at timestamptz not null default clock_timestamp()
);
alter table public.fixture_cohorts enable row level security;
alter table public.fixture_executions enable row level security;
alter table public.fixture_cohorts force row level security;
alter table public.fixture_executions force row level security;
revoke all on public.fixture_cohorts, public.fixture_executions from anon, authenticated, service_role;

create or replace function public.seed_course_fixture(p_cohort_id text default 'mentor-booking-demo')
returns text language plpgsql security definer set search_path = public, pg_temp as $$
begin
  insert into public.fixture_cohorts(id,label) values(coalesce(nullif(trim(p_cohort_id),''),'mentor-booking-demo'),'Dữ liệu demo Mentor Booking')
    on conflict(id) do update set label=excluded.label;
  insert into public.fixture_executions(cohort_id,action) values(coalesce(nullif(trim(p_cohort_id),''),'mentor-booking-demo'),'SEED');
  return 'SEEDED';
end $$;
create or replace function public.fixture_egress_mode(p_cohort_id text default 'mentor-booking-demo')
returns text language sql security definer set search_path = public, pg_temp as $$
  select case when exists(select 1 from public.fixture_cohorts where id=p_cohort_id and egress_armed) then 'ARMED' else 'FAKE_ONLY' end;
$$;
revoke all on function public.seed_course_fixture(text), public.fixture_egress_mode(text) from public;
grant execute on function public.seed_course_fixture(text), public.fixture_egress_mode(text) to service_role;
