begin;
select plan(5);
select is(public.store_central_calendar_credential('organizer@example.test', repeat('a', 60), array['openid', 'https://www.googleapis.com/auth/calendar.events.owned']), 'STORED', 'central organizer credential accepts the minimum event scope');
select is(public.read_central_calendar_credential()->>'outcome', 'CONNECTED', 'credential is exposed only through the server RPC');
select is(public.record_calendar_capability_result('PASS', 'Tạo, đọc và xóa event thử thành công.'), 'RECORDED', 'calendar smoke result is durable');
select is((select outcome from public.integration_gate_results where gate_name = 'GATE-CAL-01'), 'PASS', 'capability gate reflects smoke result');
select is(public.read_calendar_capability_status()->>'outcome', 'PASS', 'admin can read the durable Calendar capability outcome');
select * from finish();
rollback;
