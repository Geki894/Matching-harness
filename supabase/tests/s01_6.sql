begin;
insert into public.accounts(id,auth_user_id,email) values('00000000-0000-0000-0000-000000000901','00000000-0000-0000-0000-000000000902','owner@example.test');
select plan(4);
select is(public.bootstrap_owner('00000000-0000-0000-0000-000000000901'),'BOOTSTRAPPED','bootstraps one owner');
select is(public.bootstrap_owner('00000000-0000-0000-0000-000000000901'),'BOOTSTRAP_CONSUMED','bootstrap replay denied');
select is(public.issue_privileged_invitation('00000000-0000-0000-0000-000000000901','new-admin@example.test',repeat('a',64)),'ISSUED','owner issues one privileged invitation');
select is(public.cancel_privileged_invitation('00000000-0000-0000-0000-000000000901',repeat('a',64)),'CANCELLED','owner cancels pending invitation');
select * from finish();
rollback;
