begin;
update public.trust_root_state set owner_account_id = null, bootstrapped_at = null where id = true;
select plan(3);
select is(public.bootstrap_initial_owner_invitation('first-owner@example.test', repeat('a', 64)), 'BOOTSTRAPPED_INVITATION', 'an explicit local bootstrap creates one owner invitation');
select is((select owner_account_id is not null from public.trust_root_state where id = true)::text, 'true', 'trust root has an owner after bootstrap');
select is(public.bootstrap_initial_owner_invitation('second-owner@example.test', repeat('b', 64)), 'BOOTSTRAP_CONSUMED', 'a second bootstrap is denied');
select * from finish();
rollback;
