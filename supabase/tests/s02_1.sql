begin;
select plan(12);
select is(public.seed_matching_foundation(), 'SEEDED', 'seed creates the matching foundation');
select is((select count(*) from public.slot_versions), 24::bigint, 'active schedule has exactly 4 by 6 slots');
select is((select timezone from public.schedule_versions where active), 'Asia/Ho_Chi_Minh', 'schedule is fixed to Vietnam timezone');
select ok((select bool_and(ends_at > starts_at) from public.slot_versions), 'all slots have explicit valid times');
select ok((select count(*) from public.taxonomy_nodes where active) >= 5, 'taxonomy is persisted in domain tables');
select ok((select count(*) from public.rooms where active) >= 3, 'seed creates usable campus rooms');
select lives_ok($$insert into public.room_reservations(room_id,time_range,participant_count)
  values ((select id from public.rooms where code='A-201'), tstzrange('2026-08-03 08:00+07','2026-08-03 09:30+07','[)'), 8)$$, 'first room reservation is accepted');
select throws_ok($$insert into public.room_reservations(room_id,time_range,participant_count)
  values ((select id from public.rooms where code='A-201'), tstzrange('2026-08-03 09:00+07','2026-08-03 10:00+07','[)'), 8)$$, '23P01', null, 'overlapping room reservation is rejected atomically');
select is(public.seed_matching_demo_actors(),'SEEDED','seed creates active group and professional actors');
select is((select count(*) from public.groups where demo_fixture and active),1::bigint,'active demo group exists');
select is((select count(*) from public.professional_profiles where demo_fixture and active and accepting_requests),2::bigint,'active mentor and investor profiles exist');
select is((select count(*) from public.group_members where group_id=(select id from public.groups where code='MB-DEMO-01') and active),2::bigint,'roster recipients stay attached to the group');
select * from finish();
rollback;
