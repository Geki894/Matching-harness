begin;
select plan(5);
select is(public.seed_matching_demo_actors(),'SEEDED','delivery target fixture has a professional account');
insert into public.projects(leader_account_id,group_id,title,domain_code,description,requested_participant_type,supported_modes)
select g.leader_account_id,g.id,'Delivery target ' || txid_current()::text,'CONG_NGHE','Mo ta du dai cho delivery target fixture.','MENTOR',array['TRUC_TUYEN']::text[] from public.groups g where g.code='MB-DEMO-01';
insert into public.matching_requests(project_id,group_id,status)
select p.id,p.group_id,'OFFERED' from public.projects p where p.title='Delivery target ' || txid_current()::text;
insert into public.invitations(request_id,candidate_name,candidate_profile_id,phase,phase_version,selected_slot,mode)
select r.id,p.display_name,p.id,'PENDING_DELIVERY',1,'fixture|' || clock_timestamp()::text,'TRUC_TUYEN'
from public.matching_requests r join public.projects pr on pr.id=r.project_id
cross join lateral (select * from public.professional_profiles where profile_type='MENTOR' order by created_at,id limit 1) p
where pr.title='Delivery target ' || txid_current()::text;
select public.enqueue_outbox_message(
  'notification.invitation','invitation',
  (select i.id from public.invitations i join public.matching_requests r on r.id=i.request_id join public.projects p on p.id=r.project_id where p.title='Delivery target ' || txid_current()::text),
  gen_random_uuid(),'delivery-target:' || txid_current()::text,'{}'::jsonb
);
select is((public.read_matching_invitation_delivery_target((select i.id from public.invitations i join public.matching_requests r on r.id=i.request_id join public.projects p on p.id=r.project_id where p.title='Delivery target ' || txid_current()::text))->>'outcome'),'PENDING_DELIVERY','server resolves a recipient only while matching invitation is pending delivery');
select is(
  (public.read_matching_invitation_delivery_target((select i.id from public.invitations i join public.matching_requests r on r.id=i.request_id join public.projects p on p.id=r.project_id where p.title='Delivery target ' || txid_current()::text))->>'email'),
  (select a.email from public.invitations i join public.professional_profiles pp on pp.id=i.candidate_profile_id join public.accounts a on a.id=pp.account_id join public.matching_requests r on r.id=i.request_id join public.projects p on p.id=r.project_id where p.title='Delivery target ' || txid_current()::text),
  'delivery target is the candidate email, never proposal content'
);
select is(public.record_matching_invitation_delivery_result((select i.id from public.invitations i join public.matching_requests r on r.id=i.request_id join public.projects p on p.id=r.project_id where p.title='Delivery target ' || txid_current()::text),'brevo-rejected-fixture','REJECTED','EMAIL_REJECTED'),'SYSTEM_FAILURE','terminal provider rejection returns the group to a selectable state');
select is((select status from public.outbox_messages where idempotency_key='delivery-target:' || txid_current()::text),'DEAD','provider rejection closes the durable outbox item');
select * from finish();
rollback;
