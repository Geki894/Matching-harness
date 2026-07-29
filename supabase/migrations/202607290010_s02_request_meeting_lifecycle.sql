create table public.projects (
  id uuid primary key default gen_random_uuid(),
  leader_account_id uuid references public.accounts(id),
  title text not null check (length(trim(title)) between 3 and 160),
  domain_code text references public.taxonomy_nodes(code),
  description text not null check (length(trim(description)) between 10 and 2000),
  proposal_url text,
  proposal_frozen_at timestamptz,
  created_at timestamptz not null default clock_timestamp()
);
create table public.matching_requests (
  id uuid primary key default gen_random_uuid(), project_id uuid not null references public.projects(id) on delete cascade,
  status text not null default 'DRAFT' check(status in ('DRAFT','PENDING_SELECTION','OFFERED','WAITLISTED','FULFILLED','WITHDRAWN','EXPIRED')),
  version integer not null default 1, selected_slots jsonb not null default '[]', created_at timestamptz not null default clock_timestamp(), updated_at timestamptz not null default clock_timestamp()
);
create table public.matching_suggestions (
  id uuid primary key default gen_random_uuid(), request_id uuid not null references public.matching_requests(id) on delete cascade,
  candidate_name text not null, candidate_type text not null, fit_score integer not null check(fit_score between 0 and 100), explanation text not null, tried boolean not null default false, unique(request_id,candidate_name)
);
create table public.invitations (
  id uuid primary key default gen_random_uuid(), request_id uuid not null references public.matching_requests(id) on delete cascade,
  candidate_name text not null, phase text not null default 'OFFERED' check(phase in ('OFFERED','COUNTERED','ACCEPTED','REJECTED','EXPIRED','CANCELLED')),
  expires_at timestamptz not null default (clock_timestamp()+interval '36 hours'), selected_slot text, mode text check(mode in ('TRUC_TIEP','TRUC_TUYEN')), created_at timestamptz not null default clock_timestamp()
);
create unique index invitations_one_active on public.invitations(request_id) where phase in ('OFFERED','COUNTERED');
create table public.meetings (
  id uuid primary key default gen_random_uuid(), invitation_id uuid not null unique references public.invitations(id), room_id uuid references public.rooms(id),
  status text not null default 'CONFIRMED' check(status in ('CONFIRMED','CANCELLED','COMPLETED','NO_SHOW')), starts_at timestamptz not null, mode text not null check(mode in ('TRUC_TIEP','TRUC_TUYEN')), cancellation_reason text, created_at timestamptz not null default clock_timestamp()
);
alter table public.projects enable row level security; alter table public.matching_requests enable row level security; alter table public.matching_suggestions enable row level security; alter table public.invitations enable row level security; alter table public.meetings enable row level security;
alter table public.projects force row level security; alter table public.matching_requests force row level security; alter table public.matching_suggestions force row level security; alter table public.invitations force row level security; alter table public.meetings force row level security;
revoke all on public.projects, public.matching_requests, public.matching_suggestions, public.invitations, public.meetings from anon, authenticated, service_role;

create or replace function public.seed_epic_two_demo() returns text language plpgsql security definer set search_path=public,pg_temp as $$
declare p uuid; r uuid;
begin
  perform public.seed_matching_foundation();
  insert into public.projects(leader_account_id,title,domain_code,description,proposal_url) values(null,'Nền tảng kết nối mentor cho startup sinh viên','CONG_NGHE','Giúp nhóm sinh viên gặp đúng mentor hoặc nhà đầu tư theo nhu cầu và thời gian.','https://drive.google.com/file/d/demo/view') returning id into p;
  insert into public.matching_requests(project_id,status,selected_slots) values(p,'PENDING_SELECTION','["Thứ Hai · Ca 3","Thứ Tư · Ca 4"]') returning id into r;
  insert into public.matching_suggestions(request_id,candidate_name,candidate_type,fit_score,explanation) values
   (r,'TS. Nguyễn Hải An','Mentor công nghệ',96,'Phát triển sản phẩm · SaaS · 8 năm cố vấn'),
   (r,'Lê Thanh Vy','Nhà đầu tư',89,'EdTech · vòng hạt giống · mô hình doanh thu'),
   (r,'Phạm Minh Khoa','Mentor marketing',84,'Go-to-market · tăng trưởng cộng đồng');
  return 'SEEDED';
end $$;
revoke all on function public.seed_epic_two_demo() from public; grant execute on function public.seed_epic_two_demo() to service_role;
