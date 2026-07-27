begin;
select plan(15);

insert into public.accounts (id, auth_user_id, email) values
  ('00000000-0000-0000-0000-000000000101', '00000000-0000-0000-0000-000000000201', 'nhom-a@example.test'),
  ('00000000-0000-0000-0000-000000000102', '00000000-0000-0000-0000-000000000202', 'nhom-b@example.test');
insert into public.authority_epochs (account_id) values
  ('00000000-0000-0000-0000-000000000101'), ('00000000-0000-0000-0000-000000000102');
insert into public.role_assignments (id, account_id, role, context_key) values
  ('00000000-0000-0000-0000-000000000301', '00000000-0000-0000-0000-000000000101', 'NHOM', 'team-a'),
  ('00000000-0000-0000-0000-000000000302', '00000000-0000-0000-0000-000000000102', 'MENTOR', 'mentor-b');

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
set local role authenticated;
set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000000201';
select is(public.protected_session_mutation(repeat('d', 64), '00000000-0000-0000-0000-000000000101', 'team-a', 1), 'AUTHORIZED', 'epoch-guarded mutation accepts the current session');
set local role none;
select ok(public.bump_authority_epoch('00000000-0000-0000-0000-000000000101') > 1, 'authority epoch increments under the same advisory lock');
set local role authenticated;
set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000000201';
select is((select outcome from public.protected_identity_projection(repeat('d', 64), '00000000-0000-0000-0000-000000000101', 'team-a')), 'FORBIDDEN', 'stale authority epoch is forbidden');
select is(public.protected_session_mutation(repeat('d', 64), '00000000-0000-0000-0000-000000000101', 'team-a', 1), 'FORBIDDEN', 'stale epoch cannot commit a protected mutation');
select is(public.guard_server_adapter_entrypoint('unapproved-page-handler'), false, 'unapproved server adapter entrypoint is denied');
set local role none;
select ok((select count(*) from public.identity_audit where event_type = 'DENIED_SERVER_ADAPTER_ENTRYPOINT') = 1, 'denied server adapter is safely audited');
set local role authenticated;
set local request.jwt.claim.sub = '00000000-0000-0000-0000-000000000201';
select throws_ok($$ set local role authenticated; select * from public.accounts; $$, '42501', 'permission denied for table accounts', 'authenticated cannot read raw domain table');

select * from finish();
rollback;
