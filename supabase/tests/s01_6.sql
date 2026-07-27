begin;
insert into public.accounts(id,auth_user_id,email) values('00000000-0000-0000-0000-000000000901','00000000-0000-0000-0000-000000000902','owner@example.test');
select plan(2);
select is(public.bootstrap_owner('00000000-0000-0000-0000-000000000901'),'BOOTSTRAPPED','bootstraps one owner');
select is(public.bootstrap_owner('00000000-0000-0000-0000-000000000901'),'BOOTSTRAP_CONSUMED','bootstrap replay denied');
select * from finish();
rollback;
