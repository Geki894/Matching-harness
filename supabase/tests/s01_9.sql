begin;
select plan(4);
select is(public.seed_course_fixture(), 'SEEDED', 'creates deterministic course fixture');
select is(public.seed_course_fixture(), 'SEEDED', 'seed is retry-safe');
select is((select count(*) from public.fixture_cohorts where id='mentor-booking-demo'), 1::bigint, 'only one fixture cohort exists');
select is(public.fixture_egress_mode(), 'FAKE_ONLY', 'fixture egress remains disarmed');
select * from finish();
rollback;
