begin;
select plan(49);
select is(public.seed_matching_demo_actors(),'SEEDED','demo actors are ready for a leader-owned request');
insert into public.app_sessions(account_id,role_assignment_id,context_key,token_hash,authority_epoch,idle_expires_at,absolute_expires_at)
select a.id,r.id,r.context_key,repeat('9',64),e.epoch,clock_timestamp()+interval '1 day',clock_timestamp()+interval '7 days'
from public.accounts a join public.role_assignments r on r.account_id=a.id and r.role='GROUP_LEADER' join public.authority_epochs e on e.account_id=a.id where a.email='leader.demo@mentor-booking.test';
select is((public.create_matching_request_draft(repeat('9',64),'Nền tảng ghép mentor','CONG_NGHE','Mô tả đề tài đủ dài để tạo draft thật.','MENTOR','https://drive.google.com/file/d/proposal-demo/view',array['TRUC_TIEP']::text[])->>'outcome'),'CREATED','leader creates an authorized persisted request draft');
select is(public.update_matching_request_draft(repeat('9',64),(select id from public.matching_requests where group_id=(select id from public.groups where code='MB-DEMO-01') order by created_at desc limit 1),1,'Nền tảng ghép mentor cập nhật','Mô tả đề tài đủ dài đã được leader cập nhật.','https://drive.google.com/file/d/proposal-demo/view',array['TRUC_TIEP']::text[]),'UPDATED','leader autosave uses expected version');
select is(public.update_matching_request_draft(repeat('9',64),(select id from public.matching_requests where group_id=(select id from public.groups where code='MB-DEMO-01') order by created_at desc limit 1),1,'Sai version','Mô tả đề tài đủ dài nhưng version đã cũ.','https://drive.google.com/file/d/proposal-demo/view',array['TRUC_TIEP']::text[]),'DRAFT_STALE_OR_INVALID','stale draft mutation is rejected');
select is((public.create_slot_selection_set(repeat('9',64),(select id from public.matching_requests where group_id=(select id from public.groups where code='MB-DEMO-01') order by created_at desc limit 1))->>'outcome'),'CREATED','leader creates server-side slot selection set');
select is((public.update_slot_selection_set(repeat('9',64),(select id from public.slot_selection_sets order by created_at desc limit 1),1,array[(select id from public.slot_versions order by weekday,slot_number limit 1)]::uuid[],array[]::uuid[])->>'outcome'),'UPDATED','leader adds an active schedule slot with CAS');
select is((public.update_slot_selection_set(repeat('9',64),(select id from public.slot_selection_sets order by created_at desc limit 1),1,array[]::uuid[],array[]::uuid[])->>'outcome'),'STALE_OR_INVALID','stale slot batch is rejected');
select is(public.freeze_slot_selection_set(repeat('9',64),(select id from public.slot_selection_sets order by created_at desc limit 1),2,(select content_hash from public.slot_selection_sets order by created_at desc limit 1)),'FROZEN','freeze binds slot selection to matching request');
select is((select status from public.matching_requests where group_id=(select id from public.groups where code='MB-DEMO-01') order by created_at desc limit 1),'PENDING_SELECTION','frozen selection advances request to candidate selection');
select is((public.refresh_matching_suggestions(repeat('9',64),(select id from public.matching_requests where group_id=(select id from public.groups where code='MB-DEMO-01') order by created_at desc limit 1))->>'outcome'),'RANKED','leader receives deterministic ranked professional suggestions');
select is((select count(*) from public.matching_suggestions where candidate_profile_id is not null),1::bigint,'ranking filters profiles by the requested Mentor type instead of hard-coded names');
select is(public.evaluate_matching_suggestion(repeat('9',64),(select id from public.matching_suggestions where candidate_profile_id is not null order by fit_score desc limit 1),'RELEVANT','Đúng chuyên môn'),'EVALUATED','leader records candidate relevance with provenance');
insert into public.app_sessions(account_id,role_assignment_id,context_key,token_hash,authority_epoch,idle_expires_at,absolute_expires_at)
select a.id,r.id,r.context_key,repeat('8',64),e.epoch,clock_timestamp()+interval '1 day',clock_timestamp()+interval '7 days'
from public.accounts a join public.role_assignments r on r.account_id=a.id and r.role='MENTOR' join public.authority_epochs e on e.account_id=a.id where a.email='mentor.demo@mentor-booking.test';
select is((public.dispatch_matching_invitation(repeat('9',64),(select id from public.matching_suggestions where candidate_profile_id is not null order by fit_score desc limit 1),'invite-no-ack',false)->>'outcome'),'PROPOSAL_ACKNOWLEDGEMENT_REQUIRED','dispatch is blocked until the leader acknowledges the proposal declaration');
select is((public.dispatch_matching_invitation(repeat('9',64),(select id from public.matching_suggestions where candidate_profile_id is not null order by fit_score desc limit 1),'invite-demo-1',true)->>'outcome'),'PENDING_DELIVERY','leader confirms and freezes the proposal before dispatch');
select is((select count(*) from public.proposal_declarations),1::bigint,'first valid dispatch creates exactly one immutable proposal declaration');
select is(public.record_dispatch_accepted((select id from public.invitations where candidate_profile_id is not null order by created_at desc limit 1),'fixture-receipt-001',clock_timestamp()+interval '7 days'),'OFFERED','candidate deadline starts only after delivery receipt');
select ok((select expires_at < clock_timestamp()+interval '37 hours' from public.invitations where candidate_profile_id is not null order by created_at desc limit 1),'delivery deadline uses PostgreSQL clock instead of caller-supplied time');
select is(public.respond_to_profile_invitation(repeat('8',64),(select id from public.invitations where candidate_profile_id is not null order by created_at desc limit 1),'REJECT',null,null,'Lich cong tac da kin'),'REJECTED','only the invited active professional can reject with a reason');
delete from public.candidate_cooldowns;
select is((select count(*) from public.outbox_messages where topic='notification.invitation'),1::bigint,'dispatch records a durable fake notification for later delivery');
select is((public.dispatch_matching_invitation(repeat('9',64),(select id from public.matching_suggestions where candidate_profile_id is not null order by fit_score desc limit 1),'invite-demo-2',true)->>'outcome'),'PENDING_DELIVERY','group can make a fresh offer after the prior candidate response closes');
select is(public.record_dispatch_accepted((select id from public.invitations where candidate_profile_id is not null order by created_at desc limit 1),'fixture-receipt-002',clock_timestamp()),'OFFERED','second delivery receipt starts its own candidate deadline');
select is(public.respond_to_profile_invitation(repeat('8',64),(select id from public.invitations where candidate_profile_id is not null order by created_at desc limit 1),'COUNTER',(select (item->>'slotVersionId')||'|'||(item->>'startsAt') from jsonb_array_elements(public.read_eligible_slot_occurrences()) item limit 1),'TRUC_TIEP',null,(select phase_version from public.invitations where candidate_profile_id is not null order by created_at desc limit 1),'counter-response-001'),'COUNTERED','candidate counter commits once with the expected phase version and idempotency key');
select is((select deadline_at from public.invitation_phase_versions where invitation_id=(select id from public.invitations where candidate_profile_id is not null order by created_at desc limit 1) order by version desc limit 1),(select expires_at from public.invitations where candidate_profile_id is not null order by created_at desc limit 1),'counter deadline is anchored exactly once for state and phase history');
select is(public.respond_to_profile_invitation(repeat('8',64),(select id from public.invitations where candidate_profile_id is not null order by created_at desc limit 1),'COUNTER',(select (item->>'slotVersionId')||'|'||(item->>'startsAt') from jsonb_array_elements(public.read_eligible_slot_occurrences()) item limit 1),'TRUC_TIEP',null,(select phase_version from public.invitations where candidate_profile_id is not null order by created_at desc limit 1),'counter-response-repeat'),'SLOT_OR_MODE_INVALID','candidate cannot extend a pending group decision by countering again');
select is(public.respond_to_counter_as_group(repeat('9',64),(select id from public.invitations where candidate_profile_id is not null order by created_at desc limit 1),'ACCEPT',3,'counter-demo-001'),'ACCEPTED','leader can accept the versioned counter exactly once');
insert into public.projects(leader_account_id,group_id,title,domain_code,description,requested_participant_type,supported_modes)
select g.leader_account_id,g.id,'Terminal delivery fixture','CONG_NGHE','Mo ta du dai cho terminal delivery fixture.','MENTOR',array['TRUC_TIEP']::text[] from public.groups g where g.code='MB-DEMO-01';
insert into public.matching_requests(project_id,group_id,status)
select p.id,p.group_id,'OFFERED' from public.projects p where p.title='Terminal delivery fixture';
insert into public.invitations(request_id,candidate_name,candidate_profile_id,phase)
select r.id,p.display_name,p.id,'PENDING_DELIVERY'
from public.matching_requests r
join public.projects pr on pr.id=r.project_id
join public.professional_profiles p on p.profile_type='MENTOR'
where pr.title='Terminal delivery fixture'
limit 1;
select is(public.record_dispatch_terminal_unsent((select i.id from public.invitations i join public.matching_requests r on r.id=i.request_id join public.projects p on p.id=r.project_id where p.title='Terminal delivery fixture'),'fake-bounce-001','Mailbox rejected'),'SYSTEM_FAILURE','terminal unsent delivery closes the pending invitation without a candidate deadline');
select is((select status from public.matching_requests r join public.projects p on p.id=r.project_id where p.title='Terminal delivery fixture'),'PENDING_SELECTION','terminal unsent delivery returns the group to candidate selection');
select is((select count(*) from public.candidate_cooldowns c join public.invitations i on i.candidate_profile_id=c.candidate_profile_id join public.matching_requests r on r.id=i.request_id join public.projects p on p.id=r.project_id where p.title='Terminal delivery fixture'),0::bigint,'terminal unsent delivery creates no candidate cooldown');
delete from public.invitations where candidate_profile_id is not null;
insert into public.projects(leader_account_id,group_id,title,domain_code,description,requested_participant_type,supported_modes)
select g.leader_account_id,g.id,'Proposal review fixture','CONG_NGHE','Mo ta du dai cho proposal review fixture.','MENTOR',array['TRUC_TIEP']::text[] from public.groups g where g.code='MB-DEMO-01';
insert into public.matching_requests(project_id,group_id,status) select p.id,p.group_id,'OFFERED' from public.projects p where p.title='Proposal review fixture';
insert into public.invitations(request_id,candidate_name,candidate_profile_id,phase,expires_at)
select r.id,p.display_name,p.id,'OFFERED',clock_timestamp()+interval '36 hours' from public.matching_requests r join public.projects pr on pr.id=r.project_id join public.professional_profiles p on p.profile_type='MENTOR' where pr.title='Proposal review fixture';
select is(public.report_proposal_problem(repeat('9',64),(select id from public.invitations where candidate_profile_id is not null order by created_at desc limit 1),'Khong the mo proposal',(select phase_version from public.invitations where candidate_profile_id is not null order by created_at desc limit 1),'proposal-problem-001'),'PROPOSAL_REVIEW_OPENED','group can pause one invitation for a proposal access problem with version and idempotency');
select is((select phase from public.invitations where candidate_profile_id is not null order by created_at desc limit 1),'PROPOSAL_UNAVAILABLE','proposal review removes the active response deadline while Admin investigates');
insert into public.accounts(id,auth_user_id,email) values('00000000-0000-0000-0000-000000006101','00000000-0000-0000-0000-000000006102','admin.proposal.fixture@test');
insert into public.authority_epochs(account_id) values('00000000-0000-0000-0000-000000006101');
insert into public.role_assignments(account_id,role,context_key) values('00000000-0000-0000-0000-000000006101','ADMIN','proposal-fixture-admin');
insert into public.app_sessions(account_id,role_assignment_id,context_key,token_hash,authority_epoch,idle_expires_at,absolute_expires_at)
select a.id,r.id,r.context_key,repeat('5',64),e.epoch,clock_timestamp()+interval '1 day',clock_timestamp()+interval '7 days' from public.accounts a join public.role_assignments r on r.account_id=a.id join public.authority_epochs e on e.account_id=a.id where a.email='admin.proposal.fixture@test';
select is(public.resolve_proposal_problem_as_admin(repeat('5',64),(select id from public.proposal_problem_reviews order by created_at desc limit 1),true),'RESUMED','Admin can resume the paused invitation from its remaining deadline budget');
select is((select phase from public.invitations where candidate_profile_id is not null order by created_at desc limit 1),'OFFERED','resume restores the source invitation phase instead of creating a new offer');
delete from public.invitations where candidate_profile_id is not null;
insert into public.projects(leader_account_id,group_id,title,domain_code,description,requested_participant_type,supported_modes)
select g.leader_account_id,g.id,'Expiry fixture','CONG_NGHE','Mo ta du dai cho expiry fixture.','MENTOR',array['TRUC_TIEP']::text[] from public.groups g where g.code='MB-DEMO-01';
insert into public.matching_requests(project_id,group_id,status) select p.id,p.group_id,'OFFERED' from public.projects p where p.title='Expiry fixture';
insert into public.invitations(request_id,candidate_name,candidate_profile_id,phase,expires_at)
select r.id,p.display_name,p.id,'OFFERED',clock_timestamp()-interval '1 second' from public.matching_requests r join public.projects pr on pr.id=r.project_id join public.professional_profiles p on p.profile_type='MENTOR' where pr.title='Expiry fixture';
select is(public.expire_invitation((select id from public.invitations where candidate_profile_id is not null order by created_at desc limit 1)),'EXPIRED','deadline worker closes a due invitation once');
select is((select status from public.matching_requests where project_id=(select id from public.projects where title='Expiry fixture')),'PENDING_SELECTION','expired invitation returns the group to candidate selection');
insert into public.invitations(request_id,candidate_name,candidate_profile_id,phase,expires_at)
select r.id,p.display_name,p.id,'COUNTERED',clock_timestamp()-interval '1 second' from public.matching_requests r join public.projects pr on pr.id=r.project_id join public.professional_profiles p on p.profile_type='MENTOR' where pr.title='Expiry fixture';
select is(public.expire_invitation((select id from public.invitations where phase='COUNTERED' order by created_at desc limit 1)),'EXPIRED','counter deadline closes once at the server boundary');
select is((select reason from public.candidate_cooldowns order by created_at desc limit 1),'GROUP_COUNTER_RESPONSE_TIMEOUT','counter timeout is attributed to the group, not candidate non-response');
insert into public.projects(leader_account_id,group_id,title,domain_code,description,requested_participant_type,supported_modes)
select g.leader_account_id,g.id,'Tried candidate rematch fixture','CONG_NGHE','Mo ta du dai cho tried candidate rematch fixture.','MENTOR',array['TRUC_TIEP']::text[] from public.groups g where g.code='MB-DEMO-01';
insert into public.matching_requests(project_id,group_id,status)
select p.id,p.group_id,'PENDING_SELECTION' from public.projects p where p.title='Tried candidate rematch fixture';
insert into public.matching_suggestions(request_id,candidate_name,candidate_type,candidate_profile_id,fit_score,explanation,relevance,tried)
select r.id,p.display_name,'Mentor',p.id,100,'Da duoc thu truoc do','RELEVANT',true
from public.matching_requests r
join public.projects pr on pr.id=r.project_id
join public.professional_profiles p on p.profile_type='MENTOR'
where pr.title='Tried candidate rematch fixture'
limit 1;
select is((public.refresh_matching_suggestions(repeat('9',64),(select r.id from public.matching_requests r join public.projects p on p.id=r.project_id where p.title='Tried candidate rematch fixture'))->>'outcome'),'WAITLISTED','rematch excludes a candidate already tried for the same request');
delete from public.invitations where candidate_profile_id is not null;
select is(public.seed_epic_two_demo(),'SEEDED','seeds an Epic 2 request');
select is((select status from public.matching_requests order by created_at desc limit 1),'PENDING_SELECTION','request starts ready for matching');
select ok((select count(*) from public.matching_suggestions) >= 3,'seed keeps its fixture candidates alongside ranked profile evidence');
select lives_ok($$insert into public.invitations(request_id,candidate_name) select id,'TS. Nguyễn Hải An' from public.matching_requests order by created_at desc limit 1$$,'one active invitation is created');
select throws_ok($$insert into public.invitations(request_id,candidate_name) select id,'Lê Thanh Vy' from public.matching_requests order by created_at desc limit 1$$,'23505',null,'second active invitation is prevented');
select ok((select bool_and(expires_at > created_at) from public.invitations),'invitation has a response deadline');
select is(public.respond_to_invitation((select id from public.invitations limit 1),'COUNTER','Thứ Năm · Ca 1','TRUC_TIEP'),'COUNTERED','candidate can counter with room mode');
select is(public.respond_to_invitation((select id from public.invitations limit 1),'ACCEPT','Thứ Năm · Ca 1','TRUC_TIEP'),'ACCEPTED','candidate can accept slot and mode');
select is(public.confirm_room_meeting((select id from public.invitations limit 1),'A-201',clock_timestamp()+interval '3 days',8),'CONFIRMED','accepted invitation creates room-confirmed meeting');
select is(public.cancel_room_meeting((select id from public.meetings limit 1),'Nhóm thay đổi lịch học'),'CANCELLED','group can cancel with reason before 12 hour cutoff');
update public.professional_profiles set accepting_requests=false where profile_type='MENTOR';
insert into public.projects(leader_account_id,group_id,title,domain_code,description,requested_participant_type,supported_modes)
select g.leader_account_id,g.id,'Opt-out exclusion fixture','CONG_NGHE','Mo ta du dai cho opt-out exclusion fixture.','MENTOR',array['TRUC_TIEP']::text[] from public.groups g where g.code='MB-DEMO-01';
insert into public.matching_requests(project_id,group_id,status) select p.id,p.group_id,'PENDING_SELECTION' from public.projects p where p.title='Opt-out exclusion fixture';
insert into public.candidate_opt_outs(group_id,candidate_profile_id,expires_at)
select g.id,p.id,clock_timestamp()+interval '30 days' from public.groups g join public.professional_profiles p on p.profile_type='MENTOR' where g.code='MB-DEMO-01' limit 1;
select is((public.refresh_matching_suggestions(repeat('9',64),(select r.id from public.matching_requests r join public.projects p on p.id=r.project_id where p.title='Opt-out exclusion fixture'))->>'outcome'),'WAITLISTED','an active 30-day candidate opt-out privately excludes the profile');
delete from public.candidate_opt_outs;
insert into public.projects(leader_account_id,group_id,title,domain_code,description,requested_participant_type,supported_modes)
select g.leader_account_id,g.id,'Sanction exclusion fixture','CONG_NGHE','Mo ta du dai cho sanction exclusion fixture.','MENTOR',array['TRUC_TIEP']::text[] from public.groups g where g.code='MB-DEMO-01';
insert into public.matching_requests(project_id,group_id,status) select p.id,p.group_id,'PENDING_SELECTION' from public.projects p where p.title='Sanction exclusion fixture';
insert into public.profile_matching_sanctions(candidate_profile_id,effective_until)
select p.id,clock_timestamp()+interval '7 days' from public.professional_profiles p where p.profile_type='MENTOR' limit 1;
select is((public.refresh_matching_suggestions(repeat('9',64),(select r.id from public.matching_requests r join public.projects p on p.id=r.project_id where p.title='Sanction exclusion fixture'))->>'outcome'),'WAITLISTED','an active matching sanction privately excludes the profile');
select * from finish(); rollback;
