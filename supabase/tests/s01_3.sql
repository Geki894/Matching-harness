begin;
select plan(5);
select is(public.issue_course_otp('leader@example.test', repeat('a',64)), 'ISSUED', 'issues a ten-minute OTP flow');
select is(public.issue_course_otp('leader@example.test', repeat('b',64)), 'ISSUED', 'new OTP invalidates prior flow');
select is(public.verify_course_otp('leader@example.test', repeat('a',64)), 'EXPIRED_OR_INVALID', 'old OTP cannot verify');
select is(public.verify_course_otp('leader@example.test', repeat('b',64)), 'VERIFIED', 'new OTP verifies once');
select is(public.verify_course_otp('leader@example.test', repeat('b',64)), 'EXPIRED_OR_INVALID', 'verified OTP cannot replay');
select * from finish();
rollback;
