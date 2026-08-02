begin;
select plan(7);
select is(public.seed_matching_demo_actors(), 'SEEDED', 'recovery fixture has actors');
insert into public.app_sessions(account_id, role_assignment_id, context_key, token_hash, authority_epoch, idle_expires_at, absolute_expires_at)
select a.id, r.id, r.context_key, repeat('4',64), e.epoch, clock_timestamp()+interval '1 day', clock_timestamp()+interval '7 days'
from public.accounts a
join public.role_assignments r on r.account_id=a.id and r.role='GROUP_LEADER'
join public.authority_epochs e on e.account_id=a.id
where a.email='leader.demo@mentor-booking.test';
insert into public.projects(leader_account_id,group_id,title,domain_code,description,requested_participant_type,supported_modes)
select g.leader_account_id,g.id,'Recovery fixture ' || txid_current()::text,'CONG_NGHE','Mo ta du dai cho recovery fixture.','MENTOR',array['TRUC_TUYEN']::text[]
from public.groups g where g.code='MB-DEMO-01';
insert into public.matching_requests(project_id,group_id,status)
select p.id,p.group_id,'OFFERED' from public.projects p where p.title='Recovery fixture ' || txid_current()::text;
insert into public.invitations(request_id,candidate_name,candidate_profile_id,phase,phase_version,selected_slot,mode,expires_at)
select r.id,p.display_name,p.id,'ACCEPTED',1,'fixture|' || (clock_timestamp()+interval '2 days')::text,'TRUC_TUYEN',clock_timestamp()+interval '2 days'
from public.matching_requests r
join public.projects pr on pr.id=r.project_id
cross join lateral (
  select * from public.professional_profiles
  where profile_type='MENTOR'
  order by created_at, id
  limit 1
) p
where pr.title='Recovery fixture ' || txid_current()::text;
select is(
  (public.start_online_meeting_provisioning(repeat('4',64),
    (select i.id from public.invitations i join public.matching_requests mr on mr.id=i.request_id join public.projects p on p.id=mr.project_id where p.title='Recovery fixture ' || txid_current()::text),
    1,'recovery-fixture-001')->>'outcome'),
  'PROVISIONING','online pairing remains reserved while provider retries'
);
create temporary table s03_6_fixture(meeting_id uuid not null);
insert into s03_6_fixture
select m.id from public.meetings m
join public.invitations i on i.id=m.invitation_id
join public.matching_requests mr on mr.id=i.request_id
join public.projects p on p.id=mr.project_id
where p.title='Recovery fixture ' || txid_current()::text;
select is(
  public.record_online_provisioning_failure((select meeting_id from s03_6_fixture),'GOOGLE_MEET_NOT_READY'),
  'RETRY_PENDING','first provider error does not open an incident prematurely'
);
select is(
  public.record_online_provisioning_failure((select meeting_id from s03_6_fixture),'GOOGLE_MEET_NOT_READY'),
  'RETRY_PENDING','second provider error remains retryable'
);
select is(
  public.record_online_provisioning_failure((select meeting_id from s03_6_fixture),'GOOGLE_MEET_NOT_READY'),
  'INCIDENT_OPEN','third provider error opens one Admin recovery incident'
);
insert into public.accounts(id,auth_user_id,email)
values('00000000-0000-0000-0000-000000009101','00000000-0000-0000-0000-000000009102','recovery.admin@test');
insert into public.authority_epochs(account_id)
values('00000000-0000-0000-0000-000000009101');
insert into public.role_assignments(account_id,role,context_key)
values('00000000-0000-0000-0000-000000009101','ADMIN','recovery-admin');
insert into public.app_sessions(account_id,role_assignment_id,context_key,token_hash,authority_epoch,idle_expires_at,absolute_expires_at)
select a.id,r.id,r.context_key,repeat('5',64),e.epoch,clock_timestamp()+interval '1 day',clock_timestamp()+interval '7 days'
from public.accounts a join public.role_assignments r on r.account_id=a.id join public.authority_epochs e on e.account_id=a.id
where a.email='recovery.admin@test';
select is(
  public.resolve_online_recovery_with_manual_meet(
    repeat('5',64),
    (select id from public.resource_recovery_incidents where meeting_id=(select meeting_id from s03_6_fixture)),
    'https://meet.google.com/abc-defg-hij'
  ),
  'CONFIRMED','Admin can resolve an open incident with a verified manual Meet link'
);
select is(
  (select provider_kind from public.calendar_event_projections where meeting_id=(select meeting_id from s03_6_fixture)),
  'MANUAL','manual recovery records a distinct provider projection kind'
);
select * from finish();
rollback;
