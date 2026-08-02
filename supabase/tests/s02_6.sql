begin;
select plan(16);
select is(public.seed_matching_demo_actors(),'SEEDED','room meeting fixture has a real group and professional');
insert into public.app_sessions(account_id,role_assignment_id,context_key,token_hash,authority_epoch,idle_expires_at,absolute_expires_at)
select a.id,r.id,r.context_key,repeat('7',64),e.epoch,clock_timestamp()+interval '1 day',clock_timestamp()+interval '7 days'
from public.accounts a join public.role_assignments r on r.account_id=a.id and r.role='GROUP_LEADER' join public.authority_epochs e on e.account_id=a.id where a.email='leader.demo@mentor-booking.test';
insert into public.projects(leader_account_id,group_id,title,domain_code,description,requested_participant_type,supported_modes)
select g.leader_account_id,g.id,'Room confirmation fixture','CONG_NGHE','Mo ta du dai cho room confirmation fixture.','MENTOR',array['TRUC_TIEP']::text[] from public.groups g where g.code='MB-DEMO-01';
insert into public.matching_requests(project_id,group_id,status)
select p.id,p.group_id,'OFFERED' from public.projects p where p.title='Room confirmation fixture';
insert into public.invitations(request_id,candidate_name,candidate_profile_id,phase,selected_slot,mode,expires_at)
select r.id,p.display_name,p.id,'ACCEPTED','fixture-slot','TRUC_TIEP',clock_timestamp()+interval '2 days'
from public.matching_requests r join public.projects pr on pr.id=r.project_id join public.professional_profiles p on p.profile_type='MENTOR'
where pr.title='Room confirmation fixture';
select is((public.confirm_room_meeting_v2(repeat('7',64),(select id from public.invitations order by created_at desc limit 1),'A-201',clock_timestamp()+interval '2 days',1,'room-fixture-001')->>'outcome'),'CONFIRMED','room confirmation locks group, professional and room before confirming');
select is((select status from public.meetings order by created_at desc limit 1),'CONFIRMED','meeting moves to confirmed only after room resource commits');
select is((select count(*) from public.meeting_participants where meeting_id=(select id from public.meetings order by created_at desc limit 1)),3::bigint,'participant snapshot contains every active group member and professional');
insert into public.app_sessions(account_id,role_assignment_id,context_key,token_hash,authority_epoch,idle_expires_at,absolute_expires_at)
select a.id,r.id,r.context_key,repeat('8',64),e.epoch,clock_timestamp()+interval '1 day',clock_timestamp()+interval '7 days'
from public.accounts a join public.role_assignments r on r.account_id=a.id and r.role='MENTOR' join public.authority_epochs e on e.account_id=a.id where a.email='mentor.demo@mentor-booking.test';
select is(jsonb_array_length(public.read_profile_confirmed_meetings(repeat('8',64))->'confirmedMeetings'),1,'invited mentor can read the same confirmed meeting for cancellation or logistics');
insert into public.projects(leader_account_id,group_id,title,domain_code,description,requested_participant_type,supported_modes)
select g.leader_account_id,g.id,'Room conflict fixture','CONG_NGHE','Mo ta du dai cho room conflict fixture.','MENTOR',array['TRUC_TIEP']::text[] from public.groups g where g.code='MB-DEMO-01';
insert into public.matching_requests(project_id,group_id,status) select p.id,p.group_id,'OFFERED' from public.projects p where p.title='Room conflict fixture';
insert into public.invitations(request_id,candidate_name,candidate_profile_id,phase,selected_slot,mode,expires_at)
select r.id,p.display_name,p.id,'ACCEPTED','fixture-slot','TRUC_TIEP',clock_timestamp()+interval '2 days' from public.matching_requests r join public.projects pr on pr.id=r.project_id join public.professional_profiles p on p.profile_type='MENTOR' where pr.title='Room conflict fixture';
select is((public.confirm_room_meeting_v2(repeat('7',64),(select id from public.invitations where request_id=(select mr.id from public.matching_requests mr join public.projects p on p.id=mr.project_id where p.title='Room conflict fixture')),'A-201',clock_timestamp()+interval '2 days',1,'room-conflict-001')->>'outcome'),'MEETING_CONFLICT_OR_STALE','overlapping room and professional reservation rolls back atomically');
select is((select count(*) from public.meetings),1::bigint,'conflict does not leave a partial second meeting');
select is(public.cancel_room_meeting_v2(repeat('7',64),(select id from public.meetings order by created_at desc limit 1),'Doi lich hoc dot xuat','room-cancel-001'),'CANCELLED','leader can cancel a confirmed room meeting before the twelve hour cutoff');
select is((select status from public.professional_reservations order by id desc limit 1),'CANCELLED','ordinary cancellation releases the professional reservation');
insert into public.projects(leader_account_id,group_id,title,domain_code,description,requested_participant_type,supported_modes)
select g.leader_account_id,g.id,'Professional cancellation fixture','CONG_NGHE','Mo ta du dai cho professional cancellation fixture.','MENTOR',array['TRUC_TIEP']::text[] from public.groups g where g.code='MB-DEMO-01';
insert into public.matching_requests(project_id,group_id,status)
select p.id,p.group_id,'FULFILLED' from public.projects p where p.title='Professional cancellation fixture';
insert into public.invitations(request_id,candidate_name,candidate_profile_id,phase,selected_slot,mode,expires_at)
select r.id,p.display_name,p.id,'ACCEPTED','fixture-slot','TRUC_TIEP',clock_timestamp()+interval '4 days'
from public.matching_requests r
join public.projects pr on pr.id=r.project_id
join public.professional_profiles p on p.profile_type='MENTOR'
where pr.title='Professional cancellation fixture';
insert into public.meetings(invitation_id,room_id,starts_at,ends_at,mode,status,participant_count)
select i.id,r.id,clock_timestamp()+interval '4 days',clock_timestamp()+interval '4 days 90 minutes','TRUC_TIEP','CONFIRMED',3
from public.invitations i cross join public.rooms r
where i.request_id=(select mr.id from public.matching_requests mr join public.projects p on p.id=mr.project_id where p.title='Professional cancellation fixture')
  and r.code='A-201';
select is(public.cancel_room_meeting_v2(repeat('8',64),(select id from public.meetings order by created_at desc limit 1),'Mentor can cancel this meeting','professional-cancel-001'),'CANCELLED','the invited professional can cancel a confirmed meeting before the cutoff');
insert into public.accounts(id,auth_user_id,email) values('00000000-0000-0000-0000-000000006001','00000000-0000-0000-0000-000000006002','admin.room.fixture@test');
insert into public.authority_epochs(account_id) values('00000000-0000-0000-0000-000000006001');
insert into public.role_assignments(account_id,role,context_key) values('00000000-0000-0000-0000-000000006001','ADMIN','room-fixture-admin');
insert into public.app_sessions(account_id,role_assignment_id,context_key,token_hash,authority_epoch,idle_expires_at,absolute_expires_at)
select a.id,r.id,r.context_key,repeat('6',64),e.epoch,clock_timestamp()+interval '1 day',clock_timestamp()+interval '7 days'
from public.accounts a join public.role_assignments r on r.account_id=a.id join public.authority_epochs e on e.account_id=a.id where a.email='admin.room.fixture@test';
insert into public.projects(leader_account_id,group_id,title,domain_code,description,requested_participant_type,supported_modes)
select g.leader_account_id,g.id,'Late cancellation fixture','CONG_NGHE','Mo ta du dai cho late cancellation fixture.','MENTOR',array['TRUC_TIEP']::text[] from public.groups g where g.code='MB-DEMO-01';
insert into public.matching_requests(project_id,group_id,status) select p.id,p.group_id,'FULFILLED' from public.projects p where p.title='Late cancellation fixture';
insert into public.invitations(request_id,candidate_name,candidate_profile_id,phase,selected_slot,mode,expires_at)
select r.id,p.display_name,p.id,'ACCEPTED','fixture-slot','TRUC_TIEP',clock_timestamp()+interval '2 days' from public.matching_requests r join public.projects pr on pr.id=r.project_id join public.professional_profiles p on p.profile_type='MENTOR' where pr.title='Late cancellation fixture';
insert into public.meetings(invitation_id,room_id,starts_at,ends_at,mode,status,participant_count)
select i.id,r.id,clock_timestamp()+interval '6 hours',clock_timestamp()+interval '7 hours 30 minutes','TRUC_TIEP','CONFIRMED',3 from public.invitations i cross join public.rooms r where i.request_id=(select mr.id from public.matching_requests mr join public.projects p on p.id=mr.project_id where p.title='Late cancellation fixture') and r.code='A-201';
select is(public.cancel_room_meeting_v2(repeat('7',64),(select id from public.meetings order by created_at desc limit 1),'Can admin xem xet huy muon','late-fixture-001'),'LATE_CANCELLATION_REQUESTED','a cancellation inside twelve hours enters the Admin queue without cancelling the meeting');
select is(public.cancel_room_meeting_v2(repeat('7',64),(select id from public.meetings order by created_at desc limit 1),'Can admin xem xet huy muon','late-fixture-001'),'LATE_CANCELLATION_REQUESTED','late cancellation replay is idempotent for the same side and meeting version');
select is(jsonb_array_length(public.read_late_cancellation_queue_as_admin(repeat('6',64))->'requests'),1,'active Admin can read the pending late-cancellation queue');
select is(public.resolve_late_cancellation_as_admin(repeat('6',64),(select id from public.late_cancellation_requests order by created_at desc limit 1),'APPROVE','Da kiem tra ly do'),'APPROVED','active Admin can decide a pending late cancellation before meeting start');
select is((select status from public.late_cancellation_requests order by created_at desc limit 1),'APPROVED','approved late request records one terminal decision');
insert into public.projects(leader_account_id,group_id,title,domain_code,description,requested_participant_type,supported_modes)
select g.leader_account_id,g.id,'Final window fixture','CONG_NGHE','Mo ta du dai cho final window fixture.','MENTOR',array['TRUC_TIEP']::text[] from public.groups g where g.code='MB-DEMO-01';
insert into public.matching_requests(project_id,group_id,status) select p.id,p.group_id,'FULFILLED' from public.projects p where p.title='Final window fixture';
insert into public.invitations(request_id,candidate_name,candidate_profile_id,phase,selected_slot,mode,expires_at)
select r.id,p.display_name,p.id,'ACCEPTED','fixture-slot','TRUC_TIEP',clock_timestamp()+interval '5 hours' from public.matching_requests r join public.projects pr on pr.id=r.project_id join public.professional_profiles p on p.profile_type='MENTOR' where pr.title='Final window fixture';
insert into public.meetings(invitation_id,room_id,starts_at,ends_at,mode,status,participant_count)
select i.id,r.id,clock_timestamp()+interval '5 hours',clock_timestamp()+interval '6 hours 30 minutes','TRUC_TIEP','CONFIRMED',3 from public.invitations i cross join public.rooms r where i.request_id=(select mr.id from public.matching_requests mr join public.projects p on p.id=mr.project_id where p.title='Final window fixture') and r.code='A-201';
select throws_ok($$update public.meetings set mode='TRUC_TUYEN' where id=(select id from public.meetings order by created_at desc limit 1)$$,'23P01','FINAL_WINDOW_IMMUTABLE','final six hours reject mode changes without side effect');
select * from finish();
rollback;
