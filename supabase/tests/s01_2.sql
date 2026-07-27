begin;
select plan(11);

insert into public.accounts (id, auth_user_id, email) values
  ('00000000-0000-0000-0000-000000000101', '00000000-0000-0000-0000-000000000201', 'nhom-a@example.test'),
  ('00000000-0000-0000-0000-000000000102', '00000000-0000-0000-0000-000000000202', 'nhom-b@example.test');
insert into public.authority_epochs (account_id) values
  ('00000000-0000-0000-0000-000000000101'), ('00000000-0000-0000-0000-000000000102');
insert into public.role_assignments (id, account_id, role, context_key) values
  ('00000000-0000-0000-0000-000000000301', '00000000-0000-0000-0000-000000000101', 'NHOM', 'team-a'),
  ('00000000-0000-0000-0000-000000000302', '00000000-0000-0000-0000-000000000102', 'MENTOR', 'mentor-b');

select ok(public.create_app_session('00000000-0000-0000-0000-000000000201', repeat('a', 64), '00000000-0000-0000-0000-000000000301', 'team-a') is not null, 'creates an opaque hashed session');
select is((select count(*) from public.app_sessions where token_hash = repeat('a', 64)), 1::bigint, 'stores one session row only');
select is((select token_hash from public.app_sessions where token_hash = repeat('a', 64)), repeat('a', 64), 'stores the hash, never a raw token');
select is((select outcome from public.protected_identity_projection(repeat('a', 64), '00000000-0000-0000-0000-000000000101', 'team-a')), 'AUTHORIZED', 'same context is authorized');
select is((select outcome from public.protected_identity_projection(repeat('a', 64), '00000000-0000-0000-0000-000000000102', 'mentor-b')), 'FORBIDDEN', 'cross-account context returns forbidden');
select is((select count(*) from public.identity_audit where event_type = 'FORBIDDEN_SESSION_ACCESS'), 1::bigint, 'forbidden access has safe audit');

select public.create_app_session('00000000-0000-0000-0000-000000000201', repeat('b', 64), '00000000-0000-0000-0000-000000000301', 'team-a');
select public.create_app_session('00000000-0000-0000-0000-000000000201', repeat('c', 64), '00000000-0000-0000-0000-000000000301', 'team-a');
select public.create_app_session('00000000-0000-0000-0000-000000000201', repeat('d', 64), '00000000-0000-0000-0000-000000000301', 'team-a');
select is((select count(*) from public.app_sessions where account_id = '00000000-0000-0000-0000-000000000101' and revoked_at is null), 3::bigint, 'fourth ordinary session atomically revokes the oldest');
select is((select count(*) from public.app_sessions where account_id = '00000000-0000-0000-0000-000000000101' and revoke_reason = 'ORDINARY_SESSION_LIMIT'), 1::bigint, 'one oldest session has a safe revoke reason');
select ok(public.bump_authority_epoch('00000000-0000-0000-0000-000000000101') > 1, 'authority epoch increments');
select is((select outcome from public.protected_identity_projection(repeat('d', 64), '00000000-0000-0000-0000-000000000101', 'team-a')), 'FORBIDDEN', 'stale authority epoch is forbidden');
select throws_ok($$ set local role authenticated; select * from public.accounts; $$, '42501', 'permission denied for table accounts', 'authenticated cannot read raw domain table');

select * from finish();
rollback;
