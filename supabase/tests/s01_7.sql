begin;
select plan(6);
select is(
  public.record_audit_event(null,null,null,'SERVER',null,'test-1','test','LOGIN','', 'SUCCESS',jsonb_build_object('email','private@example.test','summary','safe')) > 0,
  true,
  'records an append-only audit event'
);
select is((select safe_detail ? 'email' from public.audit_events where id=(select max(id) from public.audit_events)), false, 'redacts email from audit detail');
select throws_ok(
  $$update public.audit_events set action='TAMPER' where id=(select max(id) from public.audit_events)$$,
  'AUDIT_APPEND_ONLY',
  'audit rows cannot be updated'
);
select throws_ok(
  $$delete from public.audit_events where id=(select max(id) from public.audit_events)$$,
  'AUDIT_APPEND_ONLY',
  'audit rows cannot be deleted'
);
select is((select count(*) from public.read_audit_events(null,'demo',10)), 2::bigint, 'scoped audit reader returns safe rows and its read audit');
select is((select count(*) from public.read_audit_events(null,'',10)), 0::bigint, 'missing audit purpose is denied');
select * from finish();
rollback;
