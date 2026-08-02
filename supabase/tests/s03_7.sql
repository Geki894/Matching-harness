begin;
select plan(7);
select is(public.seed_matching_demo_actors(), 'SEEDED', 'ledger fixture has active roster and professional');
insert into public.app_sessions(account_id, role_assignment_id, context_key, token_hash, authority_epoch, idle_expires_at, absolute_expires_at)
select a.id,r.id,r.context_key,repeat('9',64),e.epoch,clock_timestamp()+interval '1 day',clock_timestamp()+interval '7 days'
from public.accounts a join public.role_assignments r on r.account_id=a.id and r.role='GROUP_LEADER' join public.authority_epochs e on e.account_id=a.id
where a.email='leader.demo@mentor-booking.test';
insert into public.projects(leader_account_id,group_id,title,domain_code,description,requested_participant_type,supported_modes)
select g.leader_account_id,g.id,'Delivery ledger fixture ' || txid_current()::text,'CONG_NGHE','Mo ta du dai cho delivery ledger fixture.','MENTOR',array['TRUC_TUYEN']::text[]
from public.groups g where g.code='MB-DEMO-01';
insert into public.matching_requests(project_id,group_id,status)
select p.id,p.group_id,'OFFERED' from public.projects p where p.title='Delivery ledger fixture ' || txid_current()::text;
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
where pr.title='Delivery ledger fixture ' || txid_current()::text;
select is(
  (public.start_online_meeting_provisioning(repeat('9',64),
    (select i.id from public.invitations i join public.matching_requests mr on mr.id=i.request_id join public.projects p on p.id=mr.project_id where p.title='Delivery ledger fixture ' || txid_current()::text),
    1,'ledger-fixture-001')->>'outcome'),
  'PROVISIONING','online meeting has a frozen participant snapshot before ledger projection'
);
create temporary table s03_7_fixture(meeting_id uuid not null);
insert into s03_7_fixture
select m.id from public.meetings m
join public.invitations i on i.id=m.invitation_id
join public.matching_requests mr on mr.id=i.request_id
join public.projects p on p.id=mr.project_id
where p.title='Delivery ledger fixture ' || txid_current()::text;
select is(
  public.commit_online_meeting_resource(
    (select meeting_id from s03_7_fixture),
    'mb11111111111111111111111111111111',
    'https://meet.google.com/abc-defg-hij'
  ),
  'CONFIRMED','online resource commit confirms the meeting'
);
select is(
  (select count(*) from public.recipient_delivery_ledger where meeting_id=(select meeting_id from s03_7_fixture)),
  5::bigint,
  'recipient ledger keeps email for all snapshot members and in-app delivery for account holders'
);
select ok(public.process_fake_outbox(20) >= 5,'fake provider processes all five fixture recipient messages without assuming an empty outbox');
select is(
  public.reconcile_recipient_delivery_ledger((select meeting_id from s03_7_fixture)),
  'RECONCILED','ledger reconciliation consumes provider receipts without changing meeting status'
);
select is(
  (public.read_meeting_delivery_ledger(repeat('9',64))->>'outcome'),
  'OK','leader can read only the delivery ledger for its own meetings'
);
select * from finish();
rollback;
