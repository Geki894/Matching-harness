begin;
select plan(8);

-- 1. Seed demo actors & create sessions
select is(public.seed_matching_demo_actors(), 'SEEDED', 'seed demo actors for feedback tests');

insert into public.app_sessions(account_id, role_assignment_id, context_key, token_hash, authority_epoch, idle_expires_at, absolute_expires_at)
select a.id, r.id, r.context_key, repeat('7', 64), e.epoch, clock_timestamp() + interval '1 day', clock_timestamp() + interval '7 days'
from public.accounts a
join public.role_assignments r on r.account_id = a.id and r.role = 'GROUP_LEADER'
join public.authority_epochs e on e.account_id = a.id
where a.email = 'leader.demo@mentor-booking.test';

insert into public.app_sessions(account_id, role_assignment_id, context_key, token_hash, authority_epoch, idle_expires_at, absolute_expires_at)
select a.id, r.id, r.context_key, repeat('8', 64), e.epoch, clock_timestamp() + interval '1 day', clock_timestamp() + interval '7 days'
from public.accounts a
join public.role_assignments r on r.account_id = a.id and r.role = 'MENTOR'
join public.authority_epochs e on e.account_id = a.id
where a.email = 'mentor.demo@mentor-booking.test';

-- 2. Setup project, request, invitation, and meeting
insert into public.projects(leader_account_id, group_id, title, domain_code, description, requested_participant_type, supported_modes)
select g.leader_account_id, g.id, 'Feedback test project', 'CONG_NGHE', 'Mo ta dai cho feedback test project.', 'MENTOR', array['TRUC_TIEP']::text[]
from public.groups g where g.code = 'MB-DEMO-01';

insert into public.matching_requests(project_id, group_id, status)
select p.id, p.group_id, 'FULFILLED' from public.projects p where p.title = 'Feedback test project';

insert into public.invitations(request_id, candidate_name, candidate_profile_id, phase, selected_slot, mode, expires_at)
select r.id, p.display_name, p.id, 'ACCEPTED', 'fixture-slot', 'TRUC_TIEP', clock_timestamp() + interval '2 days'
from public.matching_requests r
join public.projects pr on pr.id = r.project_id
join public.professional_profiles p on p.profile_type = 'MENTOR'
where pr.title = 'Feedback test project';

insert into public.meetings(invitation_id, room_id, status, starts_at, mode)
select i.id, (select id from public.rooms limit 1), 'CONFIRMED', clock_timestamp() - interval '2 hours', 'TRUC_TIEP'
from public.invitations i
join public.matching_requests r on r.id = i.request_id
join public.projects p on p.id = r.project_id
where p.title = 'Feedback test project';

-- Test 1: Leader submits COMPLETED feedback
select is(
  (public.submit_meeting_feedback_v1(repeat('7', 64), (select id from public.meetings order by created_at desc limit 1), 'COMPLETED', 5, 'Buoi hop rat tot', 'fb-001')->>'outcome'),
  'OK',
  'leader can submit feedback for finished meeting'
);

-- Test 2: Status is AWAITING_FEEDBACK while only one side submitted
select is(
  (select status from public.meetings order by created_at desc limit 1),
  'AWAITING_FEEDBACK',
  'meeting remains awaiting feedback until professional responds'
);

-- Test 3: Mentor submits COMPLETED feedback -> meeting becomes COMPLETED
select is(
  (public.submit_meeting_feedback_v1(repeat('8', 64), (select id from public.meetings order by created_at desc limit 1), 'COMPLETED', 5, 'Nhom chuan bi tot', 'fb-002')->>'outcome'),
  'OK',
  'mentor can submit feedback'
);

select is(
  (select status from public.meetings order by created_at desc limit 1),
  'COMPLETED',
  'both sides reporting COMPLETED resolves meeting to COMPLETED'
);

-- Test 4: Create note
select is(
  (public.create_or_update_meeting_note_v1(repeat('7', 64), (select id from public.meetings order by created_at desc limit 1), 'PRIVATE_ADMIN', 'Ghi chu nhom')->>'outcome'),
  'OK',
  'leader can save private note'
);

-- Test 5: Read feedback & notes
select is(
  (public.read_meeting_feedback_and_notes_v1(repeat('7', 64), (select id from public.meetings order by created_at desc limit 1))->>'outcome'),
  'OK',
  'leader can read feedback and notes'
);

-- Test 6: Unauthorized user is denied
select is(
  (public.submit_meeting_feedback_v1(repeat('9', 64), (select id from public.meetings order by created_at desc limit 1), 'COMPLETED', 5, 'bad', 'fb-003')->>'outcome'),
  'FORBIDDEN',
  'unauthorized user cannot submit feedback'
);

select * from finish();
rollback;
