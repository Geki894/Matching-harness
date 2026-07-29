begin;
insert into public.accounts(id,auth_user_id,email) values('00000000-0000-0000-0000-000000000801','00000000-0000-0000-0000-000000000802','recovery-admin@example.test');
insert into public.authority_epochs(account_id) values('00000000-0000-0000-0000-000000000801');
insert into public.role_assignments(id,account_id,role,context_key) values('00000000-0000-0000-0000-000000000803','00000000-0000-0000-0000-000000000801','QUAN_TRI','recovery-admin');
insert into public.privileged_credentials(account_id,password_hash,password_algorithm,totp_secret_hash,totp_secret_ciphertext) values('00000000-0000-0000-0000-000000000801',extensions.crypt('MatKhau123',extensions.gen_salt('bf',12)),'BCRYPT_V1',repeat('b',64),repeat('d',64));
insert into public.privileged_recovery_codes(account_id,code_hash) values('00000000-0000-0000-0000-000000000801',repeat('c',64));
insert into public.accounts(id,auth_user_id,email) values
  ('00000000-0000-0000-0000-000000000811','00000000-0000-0000-0000-000000000812','recovery-requester@example.test'),
  ('00000000-0000-0000-0000-000000000821','00000000-0000-0000-0000-000000000822','recovery-approver@example.test'),
  ('00000000-0000-0000-0000-000000000831','00000000-0000-0000-0000-000000000832','recovery-member@example.test');
insert into public.role_assignments(id,account_id,role,context_key) values
  ('00000000-0000-0000-0000-000000000823','00000000-0000-0000-0000-000000000821','QUAN_TRI','recovery-approver');
insert into public.assisted_recovery_requests(id,target_account_id,requested_by,reason) values
  ('00000000-0000-0000-0000-000000000804','00000000-0000-0000-0000-000000000801','00000000-0000-0000-0000-000000000811','Lost device'),
  ('00000000-0000-0000-0000-000000000805','00000000-0000-0000-0000-000000000801','00000000-0000-0000-0000-000000000811','Lost device'),
  ('00000000-0000-0000-0000-000000000806','00000000-0000-0000-0000-000000000801','00000000-0000-0000-0000-000000000811','Lost device');
select plan(7);
select is(public.recover_privileged_factor('recovery-admin@example.test',repeat('d',64),repeat('e',64),'MatKhau123'),'FORBIDDEN','invalid recovery code denied');
select is(public.recover_privileged_factor('recovery-admin@example.test',repeat('c',64),repeat('e',64),'SaiMatKhau'),'FORBIDDEN','recovery code alone cannot rotate factor');
select is(public.recover_privileged_factor('recovery-admin@example.test',repeat('c',64),repeat('e',64),'MatKhau123'),'RECOVERED','recovery code and password rotate factor atomically');
select is(public.recover_privileged_factor('recovery-admin@example.test',repeat('c',64),repeat('f',64),'MatKhau123'),'FORBIDDEN','replayed recovery code denied');
select is(public.approve_assisted_recovery('00000000-0000-0000-0000-000000000804','00000000-0000-0000-0000-000000000821'),'APPROVED','another active admin can approve assisted recovery');
select is(public.approve_assisted_recovery('00000000-0000-0000-0000-000000000805','00000000-0000-0000-0000-000000000801'),'FORBIDDEN','target cannot approve own assisted recovery');
select is(public.approve_assisted_recovery('00000000-0000-0000-0000-000000000806','00000000-0000-0000-0000-000000000831'),'FORBIDDEN','non-admin cannot approve assisted recovery');
select * from finish();
rollback;
