begin;
select plan(5);
select public.seed_matching_demo_actors();
insert into public.app_sessions(account_id,role_assignment_id,context_key,token_hash,authority_epoch,idle_expires_at,absolute_expires_at)
select a.id,r.id,r.context_key,repeat('3',64),e.epoch,clock_timestamp()+interval '1 day',clock_timestamp()+interval '7 days' from public.accounts a join public.role_assignments r on r.account_id=a.id and r.role='GROUP_LEADER' join public.authority_epochs e on e.account_id=a.id where a.email='leader.demo@mentor-booking.test';
insert into public.app_sessions(account_id,role_assignment_id,context_key,token_hash,authority_epoch,idle_expires_at,absolute_expires_at)
select a.id,r.id,r.context_key,repeat('4',64),e.epoch,clock_timestamp()+interval '1 day',clock_timestamp()+interval '7 days' from public.accounts a join public.role_assignments r on r.account_id=a.id and r.role='MENTOR' join public.authority_epochs e on e.account_id=a.id where a.email='mentor.demo@mentor-booking.test';
insert into public.projects(leader_account_id,group_id,title,domain_code,description,requested_participant_type,supported_modes) select g.leader_account_id,g.id,'Replacement fixture','CONG_NGHE','Mo ta du dai cho replacement fixture.','MENTOR',array['TRUC_TUYEN']::text[] from public.groups g where g.code='MB-DEMO-01';
insert into public.matching_requests(project_id,group_id,status) select p.id,p.group_id,'OFFERED' from public.projects p where p.title='Replacement fixture';
insert into public.invitations(request_id,candidate_name,candidate_profile_id,phase,phase_version,selected_slot,mode,expires_at) select r.id,p.display_name,p.id,'ACCEPTED',1,'fixture|'||(clock_timestamp()+interval '2 days')::text,'TRUC_TUYEN',clock_timestamp()+interval '2 days' from public.matching_requests r join public.projects pr on pr.id=r.project_id join public.professional_profiles p on p.profile_type='MENTOR' where pr.title='Replacement fixture';
select public.start_online_meeting_provisioning(repeat('3',64),(select id from public.invitations order by created_at desc limit 1),1,'replace-a');
select public.commit_online_meeting_resource((select id from public.meetings order by created_at desc limit 1),'mbreplacement','https://meet.google.com/abc-defg-hij');
update public.meetings set status='CANCELLED',provisioning_state='CANCELLED' where id=(select id from public.meetings order by created_at desc limit 1);
update public.professional_reservations set status='CANCELLED' where meeting_id=(select id from public.meetings order by created_at desc limit 1);
select is((select status from public.professional_reservations order by id desc limit 1),'CANCELLED','old professional reservation is released before replacement');
insert into public.meeting_replacements(failed_meeting_id,expires_at) values((select id from public.meetings order by created_at desc limit 1),clock_timestamp()+interval '24 hours');
select is((public.propose_meeting_replacement(repeat('3',64),(select failed_meeting_id from public.meeting_replacements),clock_timestamp()+interval '4 days','TRUC_TUYEN')->>'outcome'),'PROPOSED','group can propose replacement during 24h window');
select is((public.accept_meeting_replacement(repeat('4',64),(select id from public.meeting_replacement_proposals))->>'outcome'),'REPLACEMENT_PROVISIONING','professional acceptance creates a new pending meeting');
select is((select status from public.meetings order by created_at asc limit 1),'CANCELLED','old meeting remains cancelled');
select is((select provisioning_state from public.meetings order by created_at desc limit 1),'ONLINE_PENDING','new meeting owns a fresh online provisioning lifecycle');
select * from finish(); rollback;
