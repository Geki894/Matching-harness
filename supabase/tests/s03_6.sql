begin;
select plan(5);
select is(public.seed_matching_demo_actors(), 'SEEDED', 'recovery fixture has actors');
insert into public.app_sessions(account_id, role_assignment_id, context_key, token_hash, authority_epoch, idle_expires_at, absolute_expires_at)
select a.id, r.id, r.context_key, repeat('4',64), e.epoch, clock_timestamp()+interval '1 day', clock_timestamp()+interval '7 days'
from public.accounts a
join public.role_assignments r on r.account_id=a.id and r.role='NHOM'
join public.authority_epochs e on e.account_id=a.id
where a.email='leader.demo@mentor-booking.test';
insert into public.projects(leader_account_id,group_id,title,domain_code,description,requested_participant_type,supported_modes)
select g.leader_account_id,g.id,'Recovery fixture','CONG_NGHE','Mo ta du dai cho recovery fixture.','MENTOR',array['TRUC_TUYEN']::text[]
from public.groups g where g.code='MB-DEMO-01';
insert into public.matching_requests(project_id,group_id,status)
select p.id,p.group_id,'OFFERED' from public.projects p where p.title='Recovery fixture';
insert into public.invitations(request_id,candidate_name,candidate_profile_id,phase,phase_version,selected_slot,mode,expires_at)
select r.id,p.display_name,p.id,'ACCEPTED',1,'fixture|' || (clock_timestamp()+interval '2 days')::text,'TRUC_TUYEN',clock_timestamp()+interval '2 days'
from public.matching_requests r join public.projects pr on pr.id=r.project_id join public.professional_profiles p on p.profile_type='MENTOR'
where pr.title='Recovery fixture';
select is(
  (public.start_online_meeting_provisioning(repeat('4',64),
    (select i.id from public.invitations i join public.matching_requests mr on mr.id=i.request_id join public.projects p on p.id=mr.project_id where p.title='Recovery fixture'),
    1,'recovery-fixture-001')->>'outcome'),
  'PROVISIONING','online pairing remains reserved while provider retries'
);
select is(
  public.record_online_provisioning_failure((select id from public.meetings order by created_at desc limit 1),'GOOGLE_MEET_NOT_READY'),
  'RETRY_PENDING','first provider error does not open an incident prematurely'
);
select is(
  public.record_online_provisioning_failure((select id from public.meetings order by created_at desc limit 1),'GOOGLE_MEET_NOT_READY'),
  'RETRY_PENDING','second provider error remains retryable'
);
select is(
  public.record_online_provisioning_failure((select id from public.meetings order by created_at desc limit 1),'GOOGLE_MEET_NOT_READY'),
  'INCIDENT_OPEN','third provider error opens one Admin recovery incident'
);
select * from finish();
rollback;
