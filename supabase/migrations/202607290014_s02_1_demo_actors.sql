create table public.groups (
  id uuid primary key default gen_random_uuid(),
  code text not null unique check (code ~ '^[A-Z0-9_-]{3,32}$'),
  name text not null check (length(trim(name)) between 3 and 160),
  leader_account_id uuid not null references public.accounts(id),
  active boolean not null default true,
  demo_fixture boolean not null default false,
  created_at timestamptz not null default clock_timestamp()
);
create table public.group_members (
  group_id uuid not null references public.groups(id) on delete cascade,
  email text not null, full_name text not null,
  member_role text not null check (member_role in ('LEADER', 'MEMBER')),
  active boolean not null default true,
  primary key (group_id, email)
);
create table public.professional_profiles (
  id uuid primary key default gen_random_uuid(),
  account_id uuid not null unique references public.accounts(id),
  profile_type text not null check (profile_type in ('MENTOR', 'INVESTOR')),
  display_name text not null, organization text, title text,
  bio text not null default '', accepting_requests boolean not null default true,
  active boolean not null default true, demo_fixture boolean not null default false,
  created_at timestamptz not null default clock_timestamp()
);
create table public.profile_taxonomy (
  profile_id uuid not null references public.professional_profiles(id) on delete cascade,
  taxonomy_code text not null references public.taxonomy_nodes(code),
  primary key (profile_id, taxonomy_code)
);
alter table public.groups enable row level security; alter table public.groups force row level security;
alter table public.group_members enable row level security; alter table public.group_members force row level security;
alter table public.professional_profiles enable row level security; alter table public.professional_profiles force row level security;
alter table public.profile_taxonomy enable row level security; alter table public.profile_taxonomy force row level security;
revoke all on public.groups, public.group_members, public.professional_profiles, public.profile_taxonomy from anon, authenticated, service_role;

create or replace function public.seed_matching_demo_actors()
returns text language plpgsql security definer set search_path = public, pg_temp as $$
declare v_group_leader uuid := '00000000-0000-0000-0000-000000002001';
declare v_mentor uuid := '00000000-0000-0000-0000-000000002101';
declare v_investor uuid := '00000000-0000-0000-0000-000000002201';
declare v_group uuid; declare v_mentor_profile uuid; declare v_investor_profile uuid;
begin
  perform public.seed_matching_foundation();
  insert into public.accounts(id, auth_user_id, email) values
    (v_group_leader, '00000000-0000-0000-0000-000000003001', 'leader.demo@mentor-booking.test'),
    (v_mentor, '00000000-0000-0000-0000-000000003101', 'mentor.demo@mentor-booking.test'),
    (v_investor, '00000000-0000-0000-0000-000000003201', 'investor.demo@mentor-booking.test') on conflict(email) do nothing;
  insert into public.authority_epochs(account_id) values(v_group_leader), (v_mentor), (v_investor) on conflict do nothing;
  insert into public.role_assignments(account_id, role, context_key) values
    (v_group_leader, 'GROUP_LEADER', 'demo-group'), (v_mentor, 'MENTOR', 'demo-mentor'), (v_investor, 'INVESTOR', 'demo-investor')
  on conflict(account_id, role, context_key) do update set active = true;
  insert into public.groups(code, name, leader_account_id, demo_fixture) values('MB-DEMO-01', 'Nhóm Startup Demo', v_group_leader, true)
  on conflict(code) do update set leader_account_id = excluded.leader_account_id, active = true returning id into v_group;
  insert into public.group_members(group_id, email, full_name, member_role) values
    (v_group, 'leader.demo@mentor-booking.test', 'Nguyễn Minh Tâm', 'LEADER'),
    (v_group, 'member.demo@mentor-booking.test', 'Thành viên Demo', 'MEMBER') on conflict(group_id, email) do update set active = true;
  insert into public.professional_profiles(account_id, profile_type, display_name, organization, title, bio, demo_fixture) values
    (v_mentor, 'MENTOR', 'TS. Nguyễn Hải An', 'FPT Education', 'Mentor công nghệ', 'Cố vấn sản phẩm và SaaS.', true),
    (v_investor, 'INVESTOR', 'Lê Thanh Vy', 'Quỹ Demo', 'Nhà đầu tư', 'Quan tâm EdTech và startup giai đoạn hạt giống.', true)
  on conflict(account_id) do update set active = true, accepting_requests = true;
  select id into v_mentor_profile from public.professional_profiles where account_id = v_mentor;
  select id into v_investor_profile from public.professional_profiles where account_id = v_investor;
  insert into public.profile_taxonomy(profile_id, taxonomy_code) values
    (v_mentor_profile, 'CONG_NGHE'), (v_mentor_profile, 'SAN_PHAM'), (v_investor_profile, 'KINH_DOANH'), (v_investor_profile, 'DAU_TU') on conflict do nothing;
  return 'SEEDED';
end $$;
revoke all on function public.seed_matching_demo_actors() from public;
grant execute on function public.seed_matching_demo_actors() to service_role;
