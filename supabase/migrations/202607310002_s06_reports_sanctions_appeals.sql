-- Migration: 202607310002_s06_reports_sanctions_appeals.sql
-- Description: Reports, enforcement cases, sanctions, appeals and admin insights (Epic 6)

-- 1. Reports
create table if not exists public.reports (
  id uuid primary key default gen_random_uuid(),
  reporter_account_id uuid not null references public.accounts(id),
  reporter_role text not null check (reporter_role in ('GROUP_LEADER', 'PROFESSIONAL', 'ADMIN')),
  target_type text not null check (target_type in ('GROUP', 'PROFESSIONAL', 'MEETING')),
  target_id uuid not null,
  category text not null check (category in ('NO_SHOW', 'UNPROFESSIONAL', 'POLICY_VIOLATION', 'OTHER')),
  reason_text text not null check (length(trim(reason_text)) between 5 and 2000),
  evidence_url text,
  created_at timestamptz not null default clock_timestamp()
);

-- 2. Enforcement Cases & Findings
create table if not exists public.enforcement_cases (
  id uuid primary key default gen_random_uuid(),
  target_type text not null check (target_type in ('GROUP', 'PROFESSIONAL')),
  target_id uuid not null,
  status text not null default 'OPEN' check (status in ('OPEN', 'INVESTIGATING', 'SANCTIONED', 'CLOSED_NO_VIOLATION')),
  created_at timestamptz not null default clock_timestamp(),
  closed_at timestamptz
);

create table if not exists public.enforcement_findings (
  id uuid primary key default gen_random_uuid(),
  case_id uuid not null references public.enforcement_cases(id) on delete cascade,
  finding_summary text not null check (length(trim(finding_summary)) between 5 and 2000),
  created_by_admin uuid references public.accounts(id),
  created_at timestamptz not null default clock_timestamp()
);

-- 3. Sanctions & Warnings
create table if not exists public.sanctions (
  id uuid primary key default gen_random_uuid(),
  target_type text not null check (target_type in ('GROUP', 'PROFESSIONAL')),
  target_id uuid not null,
  sanction_type text not null check (sanction_type in ('WARNING', 'RESTRICT_MATCHING', 'SOFT_BAN_TEMPORARY', 'SOFT_BAN_INDEFINITE')),
  duration_days integer,
  effective_from timestamptz not null default clock_timestamp(),
  effective_until timestamptz,
  reason text not null check (length(trim(reason)) between 5 and 2000),
  issued_by_admin uuid references public.accounts(id),
  status text not null default 'ACTIVE' check (status in ('ACTIVE', 'LIFTED', 'EXPIRED')),
  version integer not null default 1,
  created_at timestamptz not null default clock_timestamp()
);

-- 4. Appeals & Decisions
create table if not exists public.appeals (
  id uuid primary key default gen_random_uuid(),
  sanction_id uuid not null references public.sanctions(id) on delete cascade,
  appellant_account_id uuid not null references public.accounts(id),
  appellant_type text not null check (appellant_type in ('GROUP_LEADER', 'PROFESSIONAL')),
  appeal_reason text not null check (length(trim(appeal_reason)) between 5 and 2000),
  evidence_url text,
  status text not null default 'SUBMITTED' check (status in ('SUBMITTED', 'UNDER_REVIEW', 'DECIDED', 'WITHDRAWN')),
  version integer not null default 1,
  submitted_at timestamptz not null default clock_timestamp(),
  updated_at timestamptz not null default clock_timestamp()
);

create table if not exists public.appeal_decisions (
  id uuid primary key default gen_random_uuid(),
  appeal_id uuid not null unique references public.appeals(id) on delete cascade,
  decision text not null check (decision in ('UPHOLD', 'SHORTEN', 'NARROW', 'LIFT')),
  new_effective_until timestamptz,
  reason text not null check (length(trim(reason)) between 5 and 2000),
  decided_by_admin uuid references public.accounts(id),
  decided_at timestamptz not null default clock_timestamp()
);

-- RLS
alter table public.reports enable row level security; alter table public.reports force row level security;
alter table public.enforcement_cases enable row level security; alter table public.enforcement_cases force row level security;
alter table public.enforcement_findings enable row level security; alter table public.enforcement_findings force row level security;
alter table public.sanctions enable row level security; alter table public.sanctions force row level security;
alter table public.appeals enable row level security; alter table public.appeals force row level security;
alter table public.appeal_decisions enable row level security; alter table public.appeal_decisions force row level security;

revoke all on public.reports, public.enforcement_cases, public.enforcement_findings, public.sanctions, public.appeals, public.appeal_decisions from anon, authenticated, service_role;

--------------------------------------------------------------------------------
-- RPC 1: Submit User Report
--------------------------------------------------------------------------------
create or replace function public.submit_user_report_v1(
  p_token_hash text,
  p_target_type text,
  p_target_id uuid,
  p_category text,
  p_reason_text text,
  p_evidence_url text default null
) returns jsonb language plpgsql security definer set search_path = public, pg_temp as $$
declare
  v_account uuid;
  v_group uuid;
  v_profile uuid;
  v_role text;
  v_report_id uuid;
begin
  select s.account_id into v_account
  from public.app_sessions s
  join public.authority_epochs e on e.account_id = s.account_id and e.epoch = s.authority_epoch
  where s.token_hash = p_token_hash and s.revoked_at is null and s.idle_expires_at > clock_timestamp() and s.absolute_expires_at > clock_timestamp();

  if v_account is null then return jsonb_build_object('outcome', 'FORBIDDEN'); end if;

  v_group := public.authorized_group_for_session(p_token_hash);
  select id into v_profile from public.professional_profiles where account_id = v_account and active limit 1;

  if v_group is not null then v_role := 'GROUP_LEADER';
  elsif v_profile is not null then v_role := 'PROFESSIONAL';
  else v_role := 'GROUP_LEADER';
  end if;

  insert into public.reports (
    reporter_account_id, reporter_role, target_type, target_id, category, reason_text, evidence_url
  ) values (
    v_account, v_role, p_target_type, p_target_id, p_category, trim(p_reason_text), nullif(trim(p_evidence_url), '')
  ) returning id into v_report_id;

  return jsonb_build_object(
    'outcome', 'OK',
    'reportId', v_report_id
  );
end;
$$;

revoke all on function public.submit_user_report_v1(text, text, uuid, text, text, text) from public;
grant execute on function public.submit_user_report_v1(text, text, uuid, text, text, text) to service_role;

--------------------------------------------------------------------------------
-- RPC 2: Issue Admin Sanction
--------------------------------------------------------------------------------
create or replace function public.issue_admin_sanction_v1(
  p_admin_token_hash text,
  p_target_type text,
  p_target_id uuid,
  p_sanction_type text,
  p_duration_days integer,
  p_reason text
) returns jsonb language plpgsql security definer set search_path = public, pg_temp as $$
declare
  v_session public.app_sessions%rowtype;
  v_role public.role_assignments%rowtype;
  v_sanction_id uuid;
  v_until timestamptz;
begin
  select s.* into v_session from public.app_sessions s
  join public.authority_epochs e on e.account_id = s.account_id and e.epoch = s.authority_epoch
  where s.token_hash = p_admin_token_hash and s.revoked_at is null and s.idle_expires_at > clock_timestamp() and s.absolute_expires_at > clock_timestamp();

  if v_session.id is null then return jsonb_build_object('outcome', 'FORBIDDEN'); end if;

  select * into v_role from public.role_assignments where id = v_session.role_assignment_id and account_id = v_session.account_id and active;
  if v_role.id is null or v_role.role not in ('QUAN_TRI', 'TRUST_ROOT', 'ADMIN') then
    return jsonb_build_object('outcome', 'FORBIDDEN');
  end if;

  if p_duration_days is not null and p_duration_days > 0 then
    v_until := clock_timestamp() + (p_duration_days || ' days')::interval;
  else
    v_until := null;
  end if;

  insert into public.sanctions (
    target_type, target_id, sanction_type, duration_days, effective_until, reason, issued_by_admin
  ) values (
    p_target_type, p_target_id, p_sanction_type, p_duration_days, v_until, trim(p_reason), v_session.account_id
  ) returning id into v_sanction_id;

  -- Cascade matching restriction if professional
  if p_target_type = 'PROFESSIONAL' and p_sanction_type in ('RESTRICT_MATCHING', 'SOFT_BAN_TEMPORARY', 'SOFT_BAN_INDEFINITE') then
    insert into public.profile_matching_sanctions (
      candidate_profile_id, effective_from, effective_until
    ) values (
      p_target_id, clock_timestamp(), v_until
    );
  end if;

  return jsonb_build_object(
    'outcome', 'OK',
    'sanctionId', v_sanction_id
  );
end;
$$;

revoke all on function public.issue_admin_sanction_v1(text, text, uuid, text, integer, text) from public;
grant execute on function public.issue_admin_sanction_v1(text, text, uuid, text, integer, text) to service_role;

--------------------------------------------------------------------------------
-- RPC 3: Submit Sanction Appeal
--------------------------------------------------------------------------------
create or replace function public.submit_sanction_appeal_v1(
  p_token_hash text,
  p_sanction_id uuid,
  p_appeal_reason text,
  p_evidence_url text default null
) returns jsonb language plpgsql security definer set search_path = public, pg_temp as $$
declare
  v_account uuid;
  v_sanction public.sanctions%rowtype;
  v_appellant_type text;
  v_appeal_id uuid;
begin
  select s.account_id into v_account
  from public.app_sessions s
  join public.authority_epochs e on e.account_id = s.account_id and e.epoch = s.authority_epoch
  where s.token_hash = p_token_hash and s.revoked_at is null and s.idle_expires_at > clock_timestamp() and s.absolute_expires_at > clock_timestamp();

  if v_account is null then return jsonb_build_object('outcome', 'FORBIDDEN'); end if;

  select * into v_sanction from public.sanctions where id = p_sanction_id;
  if v_sanction.id is null then return jsonb_build_object('outcome', 'NOT_FOUND'); end if;

  if v_sanction.target_type = 'GROUP' then v_appellant_type := 'GROUP_LEADER';
  else v_appellant_type := 'PROFESSIONAL';
  end if;

  insert into public.appeals (
    sanction_id, appellant_account_id, appellant_type, appeal_reason, evidence_url, status
  ) values (
    p_sanction_id, v_account, v_appellant_type, trim(p_appeal_reason), nullif(trim(p_evidence_url), ''), 'SUBMITTED'
  ) returning id into v_appeal_id;

  return jsonb_build_object(
    'outcome', 'OK',
    'appealId', v_appeal_id
  );
end;
$$;

revoke all on function public.submit_sanction_appeal_v1(text, uuid, text, text) from public;
grant execute on function public.submit_sanction_appeal_v1(text, uuid, text, text) to service_role;

--------------------------------------------------------------------------------
-- RPC 4: Decide Sanction Appeal (Admin)
--------------------------------------------------------------------------------
create or replace function public.decide_sanction_appeal_v1(
  p_admin_token_hash text,
  p_appeal_id uuid,
  p_decision text,
  p_reason text,
  p_new_duration_days integer default null
) returns jsonb language plpgsql security definer set search_path = public, pg_temp as $$
declare
  v_session public.app_sessions%rowtype;
  v_role public.role_assignments%rowtype;
  v_appeal public.appeals%rowtype;
  v_sanction public.sanctions%rowtype;
  v_new_until timestamptz;
  v_decision_id uuid;
begin
  select s.* into v_session from public.app_sessions s
  join public.authority_epochs e on e.account_id = s.account_id and e.epoch = s.authority_epoch
  where s.token_hash = p_admin_token_hash and s.revoked_at is null and s.idle_expires_at > clock_timestamp() and s.absolute_expires_at > clock_timestamp();

  if v_session.id is null then return jsonb_build_object('outcome', 'FORBIDDEN'); end if;

  select * into v_role from public.role_assignments where id = v_session.role_assignment_id and account_id = v_session.account_id and active;
  if v_role.id is null or v_role.role not in ('QUAN_TRI', 'TRUST_ROOT', 'ADMIN') then
    return jsonb_build_object('outcome', 'FORBIDDEN');
  end if;

  select * into v_appeal from public.appeals where id = p_appeal_id for update;
  if v_appeal.id is null then return jsonb_build_object('outcome', 'NOT_FOUND'); end if;

  select * into v_sanction from public.sanctions where id = v_appeal.sanction_id for update;

  if p_decision = 'LIFT' then
    update public.sanctions set status = 'LIFTED', effective_until = clock_timestamp() where id = v_sanction.id;
    v_new_until := clock_timestamp();
  elsif p_decision in ('SHORTEN', 'NARROW') and p_new_duration_days is not null then
    v_new_until := clock_timestamp() + (p_new_duration_days || ' days')::interval;
    update public.sanctions set effective_until = v_new_until where id = v_sanction.id;
  end if;

  insert into public.appeal_decisions (
    appeal_id, decision, new_effective_until, reason, decided_by_admin
  ) values (
    p_appeal_id, p_decision, v_new_until, trim(p_reason), v_session.account_id
  ) returning id into v_decision_id;

  update public.appeals set status = 'DECIDED', updated_at = clock_timestamp() where id = p_appeal_id;

  return jsonb_build_object(
    'outcome', 'OK',
    'decisionId', v_decision_id
  );
end;
$$;

revoke all on function public.decide_sanction_appeal_v1(text, uuid, text, text, integer) from public;
grant execute on function public.decide_sanction_appeal_v1(text, uuid, text, text, integer) to service_role;

--------------------------------------------------------------------------------
-- RPC 5: Read User Sanctions and Appeals
--------------------------------------------------------------------------------
create or replace function public.read_user_sanctions_and_appeals_v1(
  p_token_hash text
) returns jsonb language plpgsql security definer set search_path = public, pg_temp as $$
declare
  v_account uuid;
  v_group uuid;
  v_profile uuid;
  v_sanctions jsonb;
  v_appeals jsonb;
begin
  select s.account_id into v_account
  from public.app_sessions s
  join public.authority_epochs e on e.account_id = s.account_id and e.epoch = s.authority_epoch
  where s.token_hash = p_token_hash and s.revoked_at is null and s.idle_expires_at > clock_timestamp() and s.absolute_expires_at > clock_timestamp();

  if v_account is null then return jsonb_build_object('outcome', 'FORBIDDEN'); end if;

  v_group := public.authorized_group_for_session(p_token_hash);
  select id into v_profile from public.professional_profiles where account_id = v_account and active limit 1;

  select coalesce(jsonb_agg(jsonb_build_object(
    'sanctionId', s.id,
    'targetType', s.target_type,
    'sanctionType', s.sanction_type,
    'durationDays', s.duration_days,
    'effectiveFrom', s.effective_from,
    'effectiveUntil', s.effective_until,
    'reason', s.reason,
    'status', s.status
  ) order by s.created_at desc), '[]'::jsonb) into v_sanctions
  from public.sanctions s
  where (s.target_type = 'GROUP' and s.target_id = v_group)
     or (s.target_type = 'PROFESSIONAL' and s.target_id = v_profile);

  select coalesce(jsonb_agg(jsonb_build_object(
    'appealId', a.id,
    'sanctionId', a.sanction_id,
    'appealReason', a.appeal_reason,
    'status', a.status,
    'submittedAt', a.submitted_at,
    'decision', (
      select jsonb_build_object('decision', d.decision, 'reason', d.reason, 'decidedAt', d.decided_at)
      from public.appeal_decisions d where d.appeal_id = a.id
    )
  ) order by a.submitted_at desc), '[]'::jsonb) into v_appeals
  from public.appeals a
  where a.appellant_account_id = v_account;

  return jsonb_build_object(
    'outcome', 'OK',
    'sanctions', v_sanctions,
    'appeals', v_appeals
  );
end;
$$;

revoke all on function public.read_user_sanctions_and_appeals_v1(text) from public;
grant execute on function public.read_user_sanctions_and_appeals_v1(text) to service_role;

--------------------------------------------------------------------------------
-- RPC 6: Read Admin Enforcement Dashboard
--------------------------------------------------------------------------------
create or replace function public.read_admin_enforcement_dashboard_v1(
  p_admin_token_hash text
) returns jsonb language plpgsql security definer set search_path = public, pg_temp as $$
declare
  v_session public.app_sessions%rowtype;
  v_role public.role_assignments%rowtype;
  v_reports jsonb;
  v_sanctions jsonb;
  v_appeals jsonb;
  v_metrics jsonb;
begin
  select s.* into v_session from public.app_sessions s
  join public.authority_epochs e on e.account_id = s.account_id and e.epoch = s.authority_epoch
  where s.token_hash = p_admin_token_hash and s.revoked_at is null and s.idle_expires_at > clock_timestamp() and s.absolute_expires_at > clock_timestamp();

  if v_session.id is null then return jsonb_build_object('outcome', 'FORBIDDEN'); end if;

  select * into v_role from public.role_assignments where id = v_session.role_assignment_id and account_id = v_session.account_id and active;
  if v_role.id is null or v_role.role not in ('QUAN_TRI', 'TRUST_ROOT', 'ADMIN') then
    return jsonb_build_object('outcome', 'FORBIDDEN');
  end if;

  select coalesce(jsonb_agg(jsonb_build_object(
    'id', r.id,
    'reporterRole', r.reporter_role,
    'targetType', r.target_type,
    'targetId', r.target_id,
    'category', r.category,
    'reasonText', r.reason_text,
    'evidenceUrl', r.evidence_url,
    'createdAt', r.created_at
  ) order by r.created_at desc), '[]'::jsonb) into v_reports
  from public.reports r;

  select coalesce(jsonb_agg(jsonb_build_object(
    'id', s.id,
    'targetType', s.target_type,
    'targetId', s.target_id,
    'sanctionType', s.sanction_type,
    'durationDays', s.duration_days,
    'effectiveUntil', s.effective_until,
    'reason', s.reason,
    'status', s.status,
    'createdAt', s.created_at
  ) order by s.created_at desc), '[]'::jsonb) into v_sanctions
  from public.sanctions s;

  select coalesce(jsonb_agg(jsonb_build_object(
    'id', a.id,
    'sanctionId', a.sanction_id,
    'appellantType', a.appellant_type,
    'appealReason', a.appeal_reason,
    'evidenceUrl', a.evidence_url,
    'status', a.status,
    'submittedAt', a.submitted_at,
    'decision', (
      select jsonb_build_object('decision', d.decision, 'reason', d.reason, 'decidedAt', d.decided_at)
      from public.appeal_decisions d where d.appeal_id = a.id
    )
  ) order by a.submitted_at desc), '[]'::jsonb) into v_appeals
  from public.appeals a;

  select jsonb_build_object(
    'totalReports', (select count(*) from public.reports),
    'activeSanctions', (select count(*) from public.sanctions where status = 'ACTIVE'),
    'pendingAppeals', (select count(*) from public.appeals where status = 'SUBMITTED'),
    'totalMeetings', (select count(*) from public.meetings),
    'disputedMeetings', (select count(*) from public.meetings where status = 'DISPUTED')
  ) into v_metrics;

  return jsonb_build_object(
    'outcome', 'OK',
    'reports', v_reports,
    'sanctions', v_sanctions,
    'appeals', v_appeals,
    'metrics', v_metrics
  );
end;
$$;

revoke all on function public.read_admin_enforcement_dashboard_v1(text) from public;
grant execute on function public.read_admin_enforcement_dashboard_v1(text) to service_role;
