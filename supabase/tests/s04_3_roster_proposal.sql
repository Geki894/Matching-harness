begin;
insert into public.accounts(id,auth_user_id,email) values
  ('00000000-0000-0000-0000-000000006101','00000000-0000-0000-0000-000000006102','proposal-leader@example.test'),
  ('00000000-0000-0000-0000-000000006111','00000000-0000-0000-0000-000000006112','proposal-member@example.test'),
  ('00000000-0000-0000-0000-000000006121','00000000-0000-0000-0000-000000006122','proposal-admin@example.test');
insert into public.authority_epochs(account_id) values
  ('00000000-0000-0000-0000-000000006101'),('00000000-0000-0000-0000-000000006121');
insert into public.role_assignments(id,account_id,role,context_key) values
  ('00000000-0000-0000-0000-000000006103','00000000-0000-0000-0000-000000006101','GROUP_LEADER','group:00000000-0000-0000-0000-000000006104'),
  ('00000000-0000-0000-0000-000000006123','00000000-0000-0000-0000-000000006121','ADMIN','admin');
insert into public.app_sessions(account_id,role_assignment_id,context_key,token_hash,authority_epoch,idle_expires_at,absolute_expires_at) values
  ('00000000-0000-0000-0000-000000006101','00000000-0000-0000-0000-000000006103','group:00000000-0000-0000-0000-000000006104',repeat('1',64),1,clock_timestamp()+interval '1 hour',clock_timestamp()+interval '8 hours'),
  ('00000000-0000-0000-0000-000000006121','00000000-0000-0000-0000-000000006123','admin',repeat('2',64),1,clock_timestamp()+interval '1 hour',clock_timestamp()+interval '8 hours');
insert into public.groups(id,code,name,leader_account_id) values('00000000-0000-0000-0000-000000006104','MB-PROPOSAL','Proposal group','00000000-0000-0000-0000-000000006101');
insert into public.group_members(group_id,email,full_name,member_role,active) values
  ('00000000-0000-0000-0000-000000006104','proposal-leader@example.test','Leader','LEADER',true),
  ('00000000-0000-0000-0000-000000006104','proposal-member@example.test','Member old','MEMBER',true);
insert into public.roster_revisions(group_id,content_hash) values('00000000-0000-0000-0000-000000006104',repeat('0',64));
create temporary table proposal_ref(id uuid not null);
insert into proposal_ref
select (public.create_leader_roster_proposal_preview(
  repeat('1',64),'SNAPSHOT',repeat('a',64),'roster-v1','roster-template-v1',
  jsonb_build_object('issues','[]'::jsonb,'rows',jsonb_build_array(
    jsonb_build_object('group_code','MB-PROPOSAL','member_student_id','SE1','member_full_name','Leader','member_role','LEADER','member_email','proposal-leader@example.test'),
    jsonb_build_object('group_code','MB-PROPOSAL','member_student_id','SE2','member_full_name','Member new','member_role','MEMBER','member_email','proposal-member@example.test')
  ))) ->> 'proposalId')::uuid;
select plan(5);
select ok((select id from proposal_ref) is not null,'leader gets a bound roster proposal preview');
select is((select full_name from public.group_members where group_id='00000000-0000-0000-0000-000000006104' and email='proposal-member@example.test'),'Member old','preview leaves active roster unchanged');
select is(public.submit_leader_roster_proposal(repeat('1',64),(select id from proposal_ref)),'PENDING','leader submits proposal without applying it');
select is(public.review_leader_roster_proposal(repeat('2',64),(select id from proposal_ref),'APPROVE','approved'), 'APPROVED','Admin approval applies the proposal atomically');
select is((select full_name from public.group_members where group_id='00000000-0000-0000-0000-000000006104' and email='proposal-member@example.test'),'Member new','active roster changes only after Admin approval');
select * from finish();
rollback;
