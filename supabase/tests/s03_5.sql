begin;
select plan(10);

select is(public.seed_matching_demo_actors(), 'SEEDED', 'online fixture has a real group and professional');
insert into public.app_sessions(account_id, role_assignment_id, context_key, token_hash, authority_epoch, idle_expires_at, absolute_expires_at)
select a.id, r.id, r.context_key, repeat('3',64), e.epoch, clock_timestamp()+interval '1 day', clock_timestamp()+interval '7 days'
from public.accounts a
join public.role_assignments r on r.account_id=a.id and r.role='NHOM'
join public.authority_epochs e on e.account_id=a.id
where a.email='leader.demo@mentor-booking.test';

insert into public.projects(leader_account_id,group_id,title,domain_code,description,requested_participant_type,supported_modes)
select g.leader_account_id,g.id,'Online meeting fixture','CONG_NGHE','Mo ta du dai cho online meeting fixture.','MENTOR',array['TRUC_TUYEN']::text[]
from public.groups g where g.code='MB-DEMO-01';
insert into public.matching_requests(project_id,group_id,status)
select p.id,p.group_id,'OFFERED' from public.projects p where p.title='Online meeting fixture';
insert into public.invitations(request_id,candidate_name,candidate_profile_id,phase,phase_version,selected_slot,mode,expires_at)
select r.id,p.display_name,p.id,'ACCEPTED',1,'fixture|' || (clock_timestamp()+interval '2 days')::text,'TRUC_TUYEN',clock_timestamp()+interval '2 days'
from public.matching_requests r
join public.projects pr on pr.id=r.project_id
join public.professional_profiles p on p.profile_type='MENTOR'
where pr.title='Online meeting fixture';

select is(
  (public.start_online_meeting_provisioning(
    repeat('3',64),
    (select i.id from public.invitations i join public.matching_requests mr on mr.id=i.request_id join public.projects p on p.id=mr.project_id where p.title='Online meeting fixture'),
    1,
    'online-fixture-001'
  )->>'outcome'),
  'PROVISIONING',
  'online meeting reserves the professional but does not confirm before Calendar returns Meet'
);
select is((select status from public.meetings order by created_at desc limit 1),'PROVISIONING','meeting remains provisioning before provider commit');
select is((select provisioning_state from public.meetings order by created_at desc limit 1),'ONLINE_PENDING','online projection has explicit pending state');
select is(
  public.commit_online_meeting_resource(
    (select id from public.meetings order by created_at desc limit 1),
    'mb0123456789abcdef0123456789abcdef',
    'https://meet.google.com/abc-defg-hij'
  ),
  'CONFIRMED',
  'a usable Google Meet projection confirms the meeting'
);
select is((select status from public.meetings order by created_at desc limit 1),'CONFIRMED','database confirms only after online resource is durable');
select is((select meet_url from public.calendar_event_projections order by created_at desc limit 1),'https://meet.google.com/abc-defg-hij','meeting stores only the provider event reference and Meet URL');
select is(
  (public.read_calendar_projection_for_session(
    repeat('3',64),
    (select id from public.meetings order by created_at desc limit 1)
  )->>'providerEventId'),
  'mb0123456789abcdef0123456789abcdef',
  'group can read only its own provider event reference for cancellation'
);
select is(
  public.mark_calendar_cancellation_pending((select id from public.meetings order by created_at desc limit 1)),
  'PENDING',
  'app cancellation keeps provider cleanup visibly pending until Google confirms'
);
select is(
  public.complete_calendar_cancellation((select id from public.meetings order by created_at desc limit 1)),
  'CANCELLED',
  'provider cleanup can commit a terminal cancelled projection'
);

select * from finish();
rollback;
