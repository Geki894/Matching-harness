begin;
select plan(3);
select public.seed_matching_demo_actors();
insert into public.app_sessions(account_id,role_assignment_id,context_key,token_hash,authority_epoch,idle_expires_at,absolute_expires_at)
select a.id,r.id,r.context_key,repeat('3',64),e.epoch,clock_timestamp()+interval '1 day',clock_timestamp()+interval '7 days' from public.accounts a join public.role_assignments r on r.account_id=a.id and r.role='GROUP_LEADER' join public.authority_epochs e on e.account_id=a.id where a.email='leader.demo@mentor-booking.test';
insert into public.projects(leader_account_id,group_id,title,domain_code,description,requested_participant_type,supported_modes)
select g.leader_account_id,g.id,'Reconciliation fixture','CONG_NGHE','Mo ta du dai cho Calendar reconciliation fixture.','MENTOR',array['TRUC_TUYEN']::text[] from public.groups g where g.code='MB-DEMO-01';
insert into public.matching_requests(project_id,group_id,status) select p.id,p.group_id,'OFFERED' from public.projects p where p.title='Reconciliation fixture';
insert into public.invitations(request_id,candidate_name,candidate_profile_id,phase,phase_version,selected_slot,mode,expires_at)
select r.id,p.display_name,p.id,'ACCEPTED',1,'fixture|'||(clock_timestamp()+interval '2 days')::text,'TRUC_TUYEN',clock_timestamp()+interval '2 days' from public.matching_requests r join public.projects pr on pr.id=r.project_id join public.professional_profiles p on p.profile_type='MENTOR' where pr.title='Reconciliation fixture';
select is((public.start_online_meeting_provisioning(repeat('3',64),(select id from public.invitations order by created_at desc limit 1),1,'reconcile-a')->>'outcome'),'PROVISIONING','online meeting reserves for reconciliation');
select is(public.commit_online_meeting_resource((select id from public.meetings order by created_at desc limit 1),'mbreconcile','https://meet.google.com/abc-defg-hij'),'CONFIRMED','calendar projection committed');
select is(public.reconcile_calendar_projection(repeat('3',64),(select id from public.meetings order by created_at desc limit 1),2,'mbreconcile','https://meet.google.com/abc-defg-hij',true),'STALE_PROVIDER_GENERATION','late provider callback is fenced by generation');
select * from finish(); rollback;
