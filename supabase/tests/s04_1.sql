begin;
insert into public.accounts(id,auth_user_id,email) values
  ('00000000-0000-0000-0000-000000004101','00000000-0000-0000-0000-000000004102','roster-admin@example.test');
insert into public.authority_epochs(account_id) values('00000000-0000-0000-0000-000000004101');
insert into public.role_assignments(id,account_id,role,context_key) values
  ('00000000-0000-0000-0000-000000004103','00000000-0000-0000-0000-000000004101','ADMIN','roster-admin');
insert into public.app_sessions(account_id,role_assignment_id,context_key,token_hash,authority_epoch,idle_expires_at,absolute_expires_at)
values('00000000-0000-0000-0000-000000004101','00000000-0000-0000-0000-000000004103','roster-admin',repeat('a',64),1,clock_timestamp()+interval '1 hour',clock_timestamp()+interval '8 hours');

select plan(10);
select is((public.create_roster_import_preview(repeat('a',64),'roster.csv','CSV','SNAPSHOT',repeat('b',64),'roster-v1','roster-template-v1',repeat('c',64),repeat('d',64),'{"groups":[{"code":"MB-2026-01"}]}'::jsonb)->>'outcome'),'PREVIEW_CREATED','Admin can persist bound roster preview');
select ok(exists(select 1 from public.import_previews where source_hash=repeat('b',64) and expires_at > clock_timestamp()),'preview binds source hash and expiration');
select ok(exists(select 1 from public.audit_events where source='roster-import' and action='CREATE_PREVIEW' and result='SUCCESS'),'preview has audit evidence');
select is((public.create_roster_import_preview(repeat('e',64),'roster.csv','CSV','SNAPSHOT',repeat('b',64),'roster-v1','roster-template-v1',repeat('c',64),repeat('d',64),'{}'::jsonb)->>'outcome'),'FORBIDDEN','unknown token cannot create preview');
insert into public.import_jobs(id,created_by,source_name,source_kind,import_mode,source_hash,parser_version,schema_version)
values('00000000-0000-0000-0000-000000004104','00000000-0000-0000-0000-000000004101','apply.csv','CSV','SNAPSHOT',repeat('f',64),'roster-v1','roster-template-v1');
insert into public.import_previews(id,job_id,source_hash,parser_version,schema_version,base_hash,graph_hash,preview,expires_at)
values('00000000-0000-0000-0000-000000004105','00000000-0000-0000-0000-000000004104',repeat('f',64),'roster-v1','roster-template-v1',repeat('a',64),repeat('b',64),'{"issues":[],"rows":[{"group_code":"MB-APPLY-01","member_student_id":"SE1","member_full_name":"Leader","member_role":"LEADER","member_email":"leader@apply.test"},{"group_code":"MB-APPLY-01","member_student_id":"SE2","member_full_name":"Member","member_role":"MEMBER","member_email":"member@apply.test"}]}'::jsonb,clock_timestamp()+interval '30 minutes');
select is((public.apply_roster_import_component(repeat('a',64),'00000000-0000-0000-0000-000000004105','MB-APPLY-01')->>'outcome'),'APPLIED','valid component applies independently');
select is((select count(*)::text from public.group_members m join public.groups g on g.id=m.group_id where g.code='MB-APPLY-01' and m.active),'2','component applies all roster members');
select is((select a.email from public.groups g join public.accounts a on a.id=g.leader_account_id where g.code='MB-APPLY-01'),'leader@apply.test','import binds the active Leader to the group account');
select ok(exists(select 1 from public.role_assignments r join public.groups g on r.context_key='group:'||g.id and r.role='GROUP_LEADER' and r.active where g.code='MB-APPLY-01'),'import creates an active group-leader context');
select is((public.apply_roster_import_component(repeat('a',64),'00000000-0000-0000-0000-000000004105','MB-APPLY-01')->>'outcome'),'ALREADY_APPLIED','component replay does not duplicate roster');
select is((select revision::text from public.roster_revisions r join public.groups g on g.id=r.group_id where g.code='MB-APPLY-01'),'1','applied component receives roster revision');
select * from finish();
rollback;
