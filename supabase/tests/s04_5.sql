begin;
select plan(5);
insert into public.accounts(id,auth_user_id,email) values('00000000-0000-0000-0000-000000009201','00000000-0000-0000-0000-000000009202','config.admin@test');
insert into public.authority_epochs(account_id) values('00000000-0000-0000-0000-000000009201');
insert into public.role_assignments(account_id,role,context_key) values('00000000-0000-0000-0000-000000009201','QUAN_TRI','config-admin');
insert into public.app_sessions(account_id,role_assignment_id,context_key,token_hash,authority_epoch,idle_expires_at,absolute_expires_at)
select a.id,r.id,r.context_key,repeat('a',64),e.epoch,clock_timestamp()+interval '1 day',clock_timestamp()+interval '7 days'
from public.accounts a join public.role_assignments r on r.account_id=a.id join public.authority_epochs e on e.account_id=a.id where a.email='config.admin@test';
select is(public.seed_matching_foundation(),'SEEDED','schedule fixture starts with current active version');
select is(public.upsert_admin_taxonomy(repeat('a',64),1,'AI','Trí tuệ nhân tạo','NGANH',true),'UPDATED','Admin can version and add future taxonomy choice');
select is(public.upsert_admin_room(repeat('a',64),2,'D-101','Phòng D-101',18,array['MAY_CHIEU','ACCESSIBLE']),'UPDATED','Admin can version and add room with capabilities');
select is(public.replace_admin_schedule(repeat('a',64),3,'[{"weekday":1,"slot_number":1,"starts_at":"08:00","ends_at":"09:30","modes":["TRUC_TIEP","TRUC_TUYEN"]}]'::jsonb),'UPDATED','Admin schedule change creates a new active schedule version');
select is(public.replace_admin_schedule(repeat('a',64),3,'[{"weekday":1,"slot_number":1,"starts_at":"08:00","ends_at":"09:30","modes":["TRUC_TIEP"]}]'::jsonb),'STALE_OR_INVALID','stale config version cannot overwrite newer schedule');
select * from finish();
rollback;
