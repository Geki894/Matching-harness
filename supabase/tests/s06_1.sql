begin;
select plan(8);

-- 1. Seed demo actors & sessions
select is(public.seed_matching_demo_actors(), 'SEEDED', 'seed demo actors for enforcement tests');

insert into public.app_sessions(account_id, role_assignment_id, context_key, token_hash, authority_epoch, idle_expires_at, absolute_expires_at)
select a.id, r.id, r.context_key, repeat('7', 64), e.epoch, clock_timestamp() + interval '1 day', clock_timestamp() + interval '7 days'
from public.accounts a
join public.role_assignments r on r.account_id = a.id and r.role = 'GROUP_LEADER'
join public.authority_epochs e on e.account_id = a.id
where a.email = 'leader.demo@mentor-booking.test';

-- Admin setup
insert into public.accounts(id, auth_user_id, email) values ('00000000-0000-0000-0000-000000008001', '00000000-0000-0000-0000-000000008002', 'admin.enf@example.test');
insert into public.authority_epochs(account_id) values ('00000000-0000-0000-0000-000000008001');
insert into public.role_assignments(id, account_id, role, context_key) values ('00000000-0000-0000-0000-000000008005', '00000000-0000-0000-0000-000000008001', 'ADMIN', 'admin');
insert into public.app_sessions(account_id, role_assignment_id, context_key, token_hash, authority_epoch, idle_expires_at, absolute_expires_at)
values ('00000000-0000-0000-0000-000000008001', '00000000-0000-0000-0000-000000008005', 'admin', repeat('9', 64), 1, clock_timestamp() + interval '1 day', clock_timestamp() + interval '7 days');

-- Test 1: Submit report
select is(
  (public.submit_user_report_v1(repeat('7', 64), 'PROFESSIONAL', (select id from public.professional_profiles limit 1), 'UNPROFESSIONAL', 'Mentor quen lich va vang mat khong bao truoic', 'https://drive.google.com/file/d/evidence/view')->>'outcome'),
  'OK',
  'leader can submit a report against professional'
);

-- Test 2: Report count in database
select is(
  (select count(*) from public.reports),
  1::bigint,
  'report is appended to database'
);

-- Test 3: Admin issues sanction (Warning)
select is(
  (public.issue_admin_sanction_v1(repeat('9', 64), 'PROFESSIONAL', (select id from public.professional_profiles limit 1), 'WARNING', 30, 'Canh cao vi pham quy dinh cuoc hop')->>'outcome'),
  'OK',
  'admin can issue warning sanction'
);

-- Test 4: Active sanction count
select is(
  (select count(*) from public.sanctions where status = 'ACTIVE'),
  1::bigint,
  'active sanction recorded'
);

-- Test 5: User submits appeal
select is(
  (public.submit_sanction_appeal_v1(repeat('7', 64), (select id from public.sanctions limit 1), 'Toi xin khang nghi vi ly do khach quan', 'https://drive.google.com/file/d/appeal/view')->>'outcome'),
  'OK',
  'user can submit appeal for active sanction'
);

-- Test 6: Admin decides appeal
select is(
  (public.decide_sanction_appeal_v1(repeat('9', 64), (select id from public.appeals limit 1), 'SHORTEN', 'Giam thoi han xu phat xuong 15 ngay', 15)->>'outcome'),
  'OK',
  'admin can shorten sanction upon appeal review'
);

-- Test 7: Read admin enforcement dashboard
select is(
  (public.read_admin_enforcement_dashboard_v1(repeat('9', 64))->>'outcome'),
  'OK',
  'admin can read enforcement dashboard metrics'
);

select * from finish();
rollback;
