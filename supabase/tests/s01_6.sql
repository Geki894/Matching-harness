begin;
-- This fixture owns only its transaction; local demo bootstrap state is restored by rollback.
update public.trust_root_state
set owner_account_id = null,
    bootstrapped_at = null
where id = true;
insert into public.accounts(id,auth_user_id,email) values('00000000-0000-0000-0000-000000000901','00000000-0000-0000-0000-000000000902','owner@example.test');
insert into public.authority_epochs(account_id) values('00000000-0000-0000-0000-000000000901');
select plan(11);
select ok(
  (select relrowsecurity from pg_class where oid = 'public.trust_root_state'::regclass),
  'trust-root state has RLS enabled'
);
select ok(
  (select relforcerowsecurity from pg_class where oid = 'public.trust_root_state'::regclass),
  'trust-root state forces RLS even for its table owner'
);
select throws_ok(
  $$ set local role authenticated; select * from public.trust_root_state; $$,
  '42501',
  'permission denied for table trust_root_state',
  'authenticated callers cannot read trust-root state directly'
);
select is(public.bootstrap_owner('00000000-0000-0000-0000-000000000901'),'BOOTSTRAPPED','bootstraps one owner');
select is(public.bootstrap_owner('00000000-0000-0000-0000-000000000901'),'BOOTSTRAP_CONSUMED','bootstrap replay denied');
select is(public.issue_privileged_invitation('00000000-0000-0000-0000-000000000901','new-admin@example.test',repeat('a',64)),'ISSUED','owner issues one privileged invitation');
select is(public.cancel_privileged_invitation('00000000-0000-0000-0000-000000000901',repeat('a',64)),'CANCELLED','owner cancels pending invitation');
select is(public.issue_privileged_invitation('00000000-0000-0000-0000-000000000901','claim-admin@example.test',repeat('b',64)),'ISSUED','owner issues claimable invitation');
insert into public.accounts(id,auth_user_id,email) values('00000000-0000-0000-0000-000000000904','00000000-0000-0000-0000-000000000905','claim-admin@example.test');
select is(public.claim_privileged_invitation('claim-admin@example.test',repeat('b',64),'00000000-0000-0000-0000-000000000904'),'CLAIMED','exact identity claims invitation once');
insert into public.accounts(id,auth_user_id,email) values('00000000-0000-0000-0000-000000000906','00000000-0000-0000-0000-000000000907','next-owner@example.test');
insert into public.authority_epochs(account_id) values('00000000-0000-0000-0000-000000000906');
select is(public.transfer_owner('00000000-0000-0000-0000-000000000901','00000000-0000-0000-0000-000000000906'),'TRANSFERRED','current owner transfers trust root atomically');
select is(public.transfer_owner('00000000-0000-0000-0000-000000000901','00000000-0000-0000-0000-000000000906'),'TRUST_ROOT_VERSION_CONFLICT','former owner cannot transfer again');
select * from finish();
rollback;
