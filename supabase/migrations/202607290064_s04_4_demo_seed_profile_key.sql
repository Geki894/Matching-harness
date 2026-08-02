create or replace function public.seed_matching_demo_actors()
returns text
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_group_leader uuid := '00000000-0000-0000-0000-000000002001';
  v_mentor uuid := '00000000-0000-0000-0000-000000002101';
  v_investor uuid := '00000000-0000-0000-0000-000000002201';
  v_group uuid;
  v_mentor_profile uuid;
  v_investor_profile uuid;
begin
  perform public.seed_matching_foundation();
  insert into public.accounts(id, auth_user_id, email) values
    (v_group_leader, '00000000-0000-0000-0000-000000003001', 'leader.demo@mentor-booking.test'),
    (v_mentor, '00000000-0000-0000-0000-000000003101', 'mentor.demo@mentor-booking.test'),
    (v_investor, '00000000-0000-0000-0000-000000003201', 'investor.demo@mentor-booking.test')
  on conflict(email) do nothing;
  insert into public.authority_epochs(account_id)
  values(v_group_leader), (v_mentor), (v_investor)
  on conflict do nothing;
  insert into public.role_assignments(account_id, role, context_key) values
    (v_group_leader, 'GROUP_LEADER', 'demo-group'),
    (v_mentor, 'MENTOR', 'demo-mentor'),
    (v_investor, 'INVESTOR', 'demo-investor')
  on conflict(account_id, role, context_key) do update set active = true;
  insert into public.groups(code, name, leader_account_id, demo_fixture)
  values('MB-DEMO-01', 'Nhóm Startup Demo', v_group_leader, true)
  on conflict(code) do update
    set leader_account_id = excluded.leader_account_id, active = true
  returning id into v_group;
  insert into public.group_members(group_id, email, full_name, member_role) values
    (v_group, 'leader.demo@mentor-booking.test', 'Nguyễn Minh Tâm', 'LEADER'),
    (v_group, 'member.demo@mentor-booking.test', 'Thành viên Demo', 'MEMBER')
  on conflict(group_id, email) do update set active = true;
  insert into public.professional_profiles(
    account_id, profile_type, display_name, organization, title, bio, demo_fixture
  ) values
    (v_mentor, 'MENTOR', 'TS. Nguyễn Hải An', 'FPT Education', 'Mentor công nghệ', 'Cố vấn sản phẩm và SaaS.', true),
    (v_investor, 'INVESTOR', 'Lê Thanh Vy', 'Quỹ Demo', 'Nhà đầu tư', 'Quan tâm EdTech và startup giai đoạn hạt giống.', true)
  on conflict(account_id, profile_type) do update
    set active = true, accepting_requests = true, profile_status = 'ACTIVE';
  select id into v_mentor_profile
  from public.professional_profiles
  where account_id = v_mentor and profile_type = 'MENTOR';
  select id into v_investor_profile
  from public.professional_profiles
  where account_id = v_investor and profile_type = 'INVESTOR';
  insert into public.profile_taxonomy(profile_id, taxonomy_code) values
    (v_mentor_profile, 'CONG_NGHE'),
    (v_mentor_profile, 'SAN_PHAM'),
    (v_investor_profile, 'KINH_DOANH'),
    (v_investor_profile, 'DAU_TU')
  on conflict do nothing;
  return 'SEEDED';
end
$$;
