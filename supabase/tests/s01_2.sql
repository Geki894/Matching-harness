begin;
delete from public.identity_audit where event_type in ('FORBIDDEN_SESSION_ACCESS', 'AUTHORIZED_SESSION_MUTATION', 'FORBIDDEN_SESSION_MUTATION', 'DENIED_SERVER_ADAPTER_ENTRYPOINT', 'DENIED_SERVICE_ROLE_RAW_ACCESS');

insert into public.accounts (id, auth_user_id, email) values
  ('00000000-0000-0000-0000-000000000101', '00000000-0000-0000-0000-000000000201', 'nhom-a@example.test'),
  ('00000000-0000-0000-0000-000000000102', '00000000-0000-0000-0000-000000000202', 'nhom-b@example.test');
insert into public.authority_epochs (account_id) values
  ('00000000-0000-0000-0000-000000000101'), ('00000000-0000-0000-0000-000000000102');
insert into public.role_assignments (id, account_id, role, context_key) values
  ('00000000-0000-0000-0000-000000000301', '00000000-0000-0000-0000-000000000101', 'GROUP_LEADER', 'team-a'),
  ('00000000-0000-0000-0000-000000000302', '00000000-0000-0000-0000-000000000102', 'MENTOR', 'mentor-b');

commit;
begin;
select plan(24);

set local role authenticated;
set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000000201';

select ok(public.create_app_session(repeat('a', 64), '00000000-0000-0000-0000-000000000301', 'team-a') is not null, 'creates an opaque hashed session bound to auth.uid');
set local role none;
select is((select count(*) from public.app_sessions where token_hash = repeat('a', 64)), 1::bigint, 'stores one session row only');
select is((select token_hash from public.app_sessions where token_hash = repeat('a', 64)), repeat('a', 64), 'stores the hash, never a raw token');
set local role authenticated;
set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000000201';
select is((select outcome from public.protected_identity_projection(repeat('a', 64), '00000000-0000-0000-0000-000000000101', 'team-a')), 'AUTHORIZED', 'same context is authorized');
select is((select outcome from public.protected_identity_projection(repeat('a', 64), '00000000-0000-0000-0000-000000000102', 'mentor-b')), 'FORBIDDEN', 'cross-account context returns forbidden');
set local role none;
select is((select count(*) from public.identity_audit where event_type = 'FORBIDDEN_SESSION_ACCESS'), 1::bigint, 'forbidden access has safe audit');
set local role authenticated;
set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000000201';

select public.create_app_session(repeat('b', 64), '00000000-0000-0000-0000-000000000301', 'team-a');
select public.create_app_session(repeat('c', 64), '00000000-0000-0000-0000-000000000301', 'team-a');
select public.create_app_session(repeat('d', 64), '00000000-0000-0000-0000-000000000301', 'team-a');
set local role none;
select is((select count(*) from public.app_sessions where account_id = '00000000-0000-0000-0000-000000000101' and revoked_at is null), 3::bigint, 'fourth ordinary session atomically revokes the oldest');
select is((select count(*) from public.app_sessions where account_id = '00000000-0000-0000-0000-000000000101' and revoke_reason = 'ORDINARY_SESSION_LIMIT'), 1::bigint, 'one oldest session has a safe revoke reason');

commit;
begin;
set local role none;
select dblink_connect('epoch_race', 'host=host.docker.internal port=55329 dbname=postgres user=supabase_admin password=postgres');
select dblink_send_query('epoch_race', $$begin; select pg_advisory_xact_lock(hashtextextended('00000000-0000-0000-0000-000000000101', 0)); select pg_sleep(0.25); select public.bump_authority_epoch('00000000-0000-0000-0000-000000000101'); commit;$$);
select pg_sleep(0.05);
set local role authenticated;
set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000000201';
select is(public.protected_session_mutation(repeat('d', 64), '00000000-0000-0000-0000-000000000101', 'team-a', 1), 'FORBIDDEN', 'concurrent epoch revocation wins over a waiting mutation');
set local role none;
select dblink_get_result('epoch_race');
select dblink_disconnect('epoch_race');
set local role authenticated;
set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000000201';
select is((select outcome from public.protected_identity_projection(repeat('d', 64), '00000000-0000-0000-0000-000000000101', 'team-a')), 'FORBIDDEN', 'stale authority epoch is forbidden');
select is(public.protected_session_mutation(repeat('d', 64), '00000000-0000-0000-0000-000000000101', 'team-a', 1), 'FORBIDDEN', 'stale epoch cannot commit a protected mutation');
select public.create_app_session(repeat('e', 64), '00000000-0000-0000-0000-000000000301', 'team-a');
commit;
begin;
set local role authenticated;
set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000000201';
select is(public.protected_session_mutation(repeat('e', 64), '00000000-0000-0000-0000-000000000101', 'team-a', 2), 'AUTHORIZED', 'epoch-guarded mutation commits at its current epoch before later revocation');
set local role none;
select dblink_connect('epoch_mutation_first', 'host=host.docker.internal port=55329 dbname=postgres user=supabase_admin password=postgres');
select dblink_send_query('epoch_mutation_first', $$begin; select pg_advisory_xact_lock(hashtextextended('00000000-0000-0000-0000-000000000101', 0)); select public.bump_authority_epoch('00000000-0000-0000-0000-000000000101'); commit;$$);
select pg_sleep(0.05);
select is(dblink_is_busy('epoch_mutation_first'), 1, 'later epoch revocation is waiting on the committed mutation lock');
commit;
begin;
select dblink_get_result('epoch_mutation_first');
select dblink_disconnect('epoch_mutation_first');
select ok((select count(*) from public.identity_audit where account_id = '00000000-0000-0000-0000-000000000101' and event_type = 'AUTHORIZED_SESSION_MUTATION' and safe_detail = 'epoch=2') = 1, 'mutation has durable epoch-2 audit evidence before the later epoch bump');
set local role authenticated;
set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000000201';
select is(public.guard_server_adapter_entrypoint('unapproved-page-handler'), false, 'unapproved server adapter entrypoint is denied');
set local role service_role;
select is(public.attempt_server_adapter_raw_read(), 'FORBIDDEN', 'service role raw table read is actually denied and audited');
set local role none;
select ok((select count(*) from public.identity_audit where event_type = 'DENIED_SERVER_ADAPTER_ENTRYPOINT') = 1, 'denied server adapter is safely audited');
select ok((select count(*) from public.identity_audit where event_type = 'DENIED_SERVICE_ROLE_RAW_ACCESS') = 1, 'service role denial is safely audited');
set local role authenticated;
set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000000201';
select throws_ok($$ set local role authenticated; select * from public.accounts; $$, '42501', 'permission denied for table accounts', 'authenticated cannot read raw domain table');
select throws_ok($$ set local role service_role; select * from public.accounts; $$, '42501', 'permission denied for table accounts', 'service role cannot read raw domain table');
select public.create_app_session(repeat('f', 64), '00000000-0000-0000-0000-000000000301', 'team-a');
set local role none;
select is(public.revoke_current_app_session(repeat('e', 64)), 'REVOKED', 'logout revokes only the current opaque session');
select is((select revoke_reason from public.app_sessions where token_hash = repeat('e',64)), 'USER_LOGOUT', 'current logout leaves an audited revoke reason');
set local role none;
select is(public.revoke_all_app_sessions(repeat('d', 64)), 'REVOKED_ALL', 'logout all revokes every session for the same account');
select is((select count(*) from public.app_sessions where account_id = '00000000-0000-0000-0000-000000000101' and token_hash in (repeat('d',64),repeat('f',64)) and revoked_at is not null), 2::bigint, 'logout all includes sibling sessions');

select * from finish();
rollback;

begin;
delete from public.app_sessions where account_id in ('00000000-0000-0000-0000-000000000101', '00000000-0000-0000-0000-000000000102');
delete from public.identity_audit where account_id in ('00000000-0000-0000-0000-000000000101', '00000000-0000-0000-0000-000000000102') or event_type in ('FORBIDDEN_SESSION_ACCESS', 'AUTHORIZED_SESSION_MUTATION', 'FORBIDDEN_SESSION_MUTATION', 'DENIED_SERVER_ADAPTER_ENTRYPOINT', 'DENIED_SERVICE_ROLE_RAW_ACCESS');
delete from public.role_assignments where id in ('00000000-0000-0000-0000-000000000301', '00000000-0000-0000-0000-000000000302');
delete from public.authority_epochs where account_id in ('00000000-0000-0000-0000-000000000101', '00000000-0000-0000-0000-000000000102');
delete from public.accounts where id in ('00000000-0000-0000-0000-000000000101', '00000000-0000-0000-0000-000000000102');
commit;
