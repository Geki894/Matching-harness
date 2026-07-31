-- Migration: 202607310001_s05_meeting_feedback_notes.sql
-- Description: Meeting outcome, feedback, dispute resolution, meeting notes and retention holds (Epic 5)

-- 1. Feedback Submissions
create table if not exists public.feedback_submissions (
  id uuid primary key default gen_random_uuid(),
  meeting_id uuid not null references public.meetings(id) on delete cascade,
  actor_role text not null check (actor_role in ('GROUP_LEADER', 'PROFESSIONAL')),
  reported_outcome text not null check (reported_outcome in ('COMPLETED', 'NO_SHOW')),
  rating integer check (rating between 1 and 5),
  private_comment text check (length(trim(private_comment)) <= 2000),
  version integer not null default 1,
  submitted_at timestamptz not null default clock_timestamp(),
  updated_at timestamptz not null default clock_timestamp(),
  unique (meeting_id, actor_role)
);

-- 2. Outcome Disputes
create table if not exists public.outcome_disputes (
  id uuid primary key default gen_random_uuid(),
  meeting_id uuid not null unique references public.meetings(id) on delete cascade,
  status text not null default 'OPEN' check (status in ('OPEN', 'RESOLVED')),
  opened_at timestamptz not null default clock_timestamp(),
  resolved_at timestamptz
);

-- 3. Outcome Resolutions
create table if not exists public.outcome_resolutions (
  id uuid primary key default gen_random_uuid(),
  dispute_id uuid not null unique references public.outcome_disputes(id) on delete cascade,
  meeting_id uuid not null references public.meetings(id) on delete cascade,
  resolution text not null check (resolution in ('COMPLETED', 'IDENTIFIED_SIDE_NO_SHOW', 'INSUFFICIENT_EVIDENCE')),
  fault_side text check (fault_side in ('GROUP', 'PROFESSIONAL', 'BOTH', 'NONE')),
  reason text not null check (length(trim(reason)) between 1 and 2000),
  resolved_by uuid references public.accounts(id),
  resolved_at timestamptz not null default clock_timestamp()
);

-- 4. Meeting Notes & Versions
create table if not exists public.meeting_notes (
  id uuid primary key default gen_random_uuid(),
  meeting_id uuid not null references public.meetings(id) on delete cascade,
  author_role text not null check (author_role in ('GROUP_LEADER', 'PROFESSIONAL')),
  visibility text not null default 'PRIVATE_ADMIN' check (visibility in ('PRIVATE_ADMIN', 'SHARED_COUNTERPARTY')),
  content text not null check (length(trim(content)) between 1 and 4000),
  version integer not null default 1,
  created_at timestamptz not null default clock_timestamp(),
  updated_at timestamptz not null default clock_timestamp(),
  unique (meeting_id, author_role, visibility)
);

create table if not exists public.meeting_note_versions (
  id uuid primary key default gen_random_uuid(),
  note_id uuid not null references public.meeting_notes(id) on delete cascade,
  version integer not null,
  content text not null,
  visibility text not null,
  created_at timestamptz not null default clock_timestamp(),
  unique (note_id, version)
);

-- 5. Feedback Authority Snapshots, Clocks & Retention Holds (S05.4)
create table if not exists public.feedback_authority_snapshots (
  id uuid primary key default gen_random_uuid(),
  meeting_id uuid not null references public.meetings(id) on delete cascade,
  group_id uuid references public.groups(id),
  snapshotted_leader_id uuid references public.accounts(id),
  snapshotted_professional_id uuid references public.professional_profiles(id),
  created_at timestamptz not null default clock_timestamp()
);

create table if not exists public.feedback_clocks (
  meeting_id uuid primary key references public.meetings(id) on delete cascade,
  paused boolean not null default false,
  paused_at timestamptz,
  remaining_seconds integer,
  updated_at timestamptz not null default clock_timestamp()
);

create table if not exists public.retention_holds (
  id uuid primary key default gen_random_uuid(),
  target_type text not null check (target_type in ('MEETING', 'FEEDBACK', 'NOTE')),
  target_id uuid not null,
  hold_reason text not null,
  status text not null default 'ACTIVE' check (status in ('ACTIVE', 'RELEASED')),
  created_at timestamptz not null default clock_timestamp()
);

-- RLS Configuration
alter table public.feedback_submissions enable row level security; alter table public.feedback_submissions force row level security;
alter table public.outcome_disputes enable row level security; alter table public.outcome_disputes force row level security;
alter table public.outcome_resolutions enable row level security; alter table public.outcome_resolutions force row level security;
alter table public.meeting_notes enable row level security; alter table public.meeting_notes force row level security;
alter table public.meeting_note_versions enable row level security; alter table public.meeting_note_versions force row level security;
alter table public.feedback_authority_snapshots enable row level security; alter table public.feedback_authority_snapshots force row level security;
alter table public.feedback_clocks enable row level security; alter table public.feedback_clocks force row level security;
alter table public.retention_holds enable row level security; alter table public.retention_holds force row level security;

revoke all on public.feedback_submissions, public.outcome_disputes, public.outcome_resolutions, public.meeting_notes, public.meeting_note_versions, public.feedback_authority_snapshots, public.feedback_clocks, public.retention_holds from anon, authenticated, service_role;

-- Update status check constraint for meetings to include AWAITING_FEEDBACK and DISPUTED
alter table public.meetings drop constraint if exists meetings_status_check;
alter table public.meetings add constraint meetings_status_check check (status in ('PROVISIONING','CONFIRMED','CANCELLED','COMPLETED','NO_SHOW','AWAITING_FEEDBACK','DISPUTED'));

--------------------------------------------------------------------------------
-- RPC 1: Submit Meeting Feedback
--------------------------------------------------------------------------------
create or replace function public.submit_meeting_feedback_v1(
  p_token_hash text,
  p_meeting_id uuid,
  p_reported_outcome text,
  p_rating integer default null,
  p_private_comment text default null,
  p_idempotency_key text default null
) returns jsonb language plpgsql security definer set search_path = public, pg_temp as $$
declare
  v_account uuid;
  v_group uuid;
  v_profile uuid;
  v_meeting public.meetings%rowtype;
  v_invitation public.invitations%rowtype;
  v_request public.matching_requests%rowtype;
  v_actor_role text;
  v_existing public.feedback_submissions%rowtype;
  v_other_submission public.feedback_submissions%rowtype;
  v_new_status text;
  v_dispute_id uuid;
begin
  -- Resolve session
  select s.account_id into v_account
  from public.app_sessions s
  join public.authority_epochs e on e.account_id = s.account_id and e.epoch = s.authority_epoch
  where s.token_hash = p_token_hash and s.revoked_at is null and s.idle_expires_at > clock_timestamp() and s.absolute_expires_at > clock_timestamp();

  if v_account is null then
    return jsonb_build_object('outcome', 'FORBIDDEN', 'message', 'Phiên đăng nhập không hợp lệ');
  end if;

  select * into v_meeting from public.meetings where id = p_meeting_id for update;
  if v_meeting.id is null then
    return jsonb_build_object('outcome', 'NOT_FOUND', 'message', 'Không tìm thấy cuộc gặp');
  end if;

  select * into v_invitation from public.invitations where id = v_meeting.invitation_id;
  select * into v_request from public.matching_requests where id = v_invitation.request_id;

  -- Check if caller is group leader or professional
  v_group := public.authorized_group_for_session(p_token_hash);
  select id into v_profile from public.professional_profiles where account_id = v_account and active limit 1;

  if v_group is not null and v_request.group_id = v_group then
    v_actor_role := 'GROUP_LEADER';
  elsif v_profile is not null and v_invitation.candidate_profile_id = v_profile then
    v_actor_role := 'PROFESSIONAL';
  else
    return jsonb_build_object('outcome', 'FORBIDDEN', 'message', 'Bạn không có quyền gửi đánh giá cho cuộc gặp này');
  end if;

  -- 7-day cutoff check (if meeting ends_at is available, else starts_at + 90m)
  if clock_timestamp() > coalesce(v_meeting.ends_at, v_meeting.starts_at + interval '90 minutes') + interval '7 days' then
    return jsonb_build_object('outcome', 'HISTORICAL_AUTHORITY_EXPIRED', 'message', 'Đã quá thời hạn 7 ngày để gửi đánh giá');
  end if;

  -- Upsert feedback submission
  insert into public.feedback_submissions (meeting_id, actor_role, reported_outcome, rating, private_comment, version)
  values (p_meeting_id, v_actor_role, p_reported_outcome, p_rating, nullif(trim(p_private_comment), ''), 1)
  on conflict (meeting_id, actor_role) do update set
    reported_outcome = excluded.reported_outcome,
    rating = excluded.rating,
    private_comment = excluded.private_comment,
    version = public.feedback_submissions.version + 1,
    updated_at = clock_timestamp()
  returning * into v_existing;

  -- Check counterparty submission
  select * into v_other_submission from public.feedback_submissions
  where meeting_id = p_meeting_id and actor_role <> v_actor_role;

  if v_other_submission.id is not null then
    if v_existing.reported_outcome = 'COMPLETED' and v_other_submission.reported_outcome = 'COMPLETED' then
      v_new_status := 'COMPLETED';
      update public.meetings set status = 'COMPLETED' where id = p_meeting_id;
    else
      v_new_status := 'DISPUTED';
      update public.meetings set status = 'DISPUTED' where id = p_meeting_id;
      insert into public.outcome_disputes (meeting_id, status)
      values (p_meeting_id, 'OPEN')
      on conflict (meeting_id) do nothing
      returning id into v_dispute_id;
    end if;
  else
    if v_meeting.status in ('CONFIRMED', 'AWAITING_FEEDBACK') then
      update public.meetings set status = 'AWAITING_FEEDBACK' where id = p_meeting_id;
      v_new_status := 'AWAITING_FEEDBACK';
    else
      v_new_status := v_meeting.status;
    end if;
  end if;

  return jsonb_build_object(
    'outcome', 'OK',
    'submissionId', v_existing.id,
    'actorRole', v_actor_role,
    'reportedOutcome', v_existing.reported_outcome,
    'meetingStatus', v_new_status,
    'version', v_existing.version
  );
end;
$$;

revoke all on function public.submit_meeting_feedback_v1(text, uuid, text, integer, text, text) from public;
grant execute on function public.submit_meeting_feedback_v1(text, uuid, text, integer, text, text) to service_role;

--------------------------------------------------------------------------------
-- RPC 2: Amend Meeting Feedback
--------------------------------------------------------------------------------
create or replace function public.amend_meeting_feedback_v1(
  p_token_hash text,
  p_meeting_id uuid,
  p_expected_version integer,
  p_reported_outcome text,
  p_rating integer default null,
  p_private_comment text default null
) returns jsonb language plpgsql security definer set search_path = public, pg_temp as $$
declare
  v_account uuid;
  v_group uuid;
  v_profile uuid;
  v_meeting public.meetings%rowtype;
  v_invitation public.invitations%rowtype;
  v_request public.matching_requests%rowtype;
  v_actor_role text;
  v_submission public.feedback_submissions%rowtype;
begin
  select s.account_id into v_account
  from public.app_sessions s
  join public.authority_epochs e on e.account_id = s.account_id and e.epoch = s.authority_epoch
  where s.token_hash = p_token_hash and s.revoked_at is null and s.idle_expires_at > clock_timestamp() and s.absolute_expires_at > clock_timestamp();

  if v_account is null then return jsonb_build_object('outcome', 'FORBIDDEN'); end if;

  select * into v_meeting from public.meetings where id = p_meeting_id for update;
  select * into v_invitation from public.invitations where id = v_meeting.invitation_id;
  select * into v_request from public.matching_requests where id = v_invitation.request_id;

  v_group := public.authorized_group_for_session(p_token_hash);
  select id into v_profile from public.professional_profiles where account_id = v_account and active limit 1;

  if v_group is not null and v_request.group_id = v_group then
    v_actor_role := 'GROUP_LEADER';
  elsif v_profile is not null and v_invitation.candidate_profile_id = v_profile then
    v_actor_role := 'PROFESSIONAL';
  else
    return jsonb_build_object('outcome', 'FORBIDDEN');
  end if;

  select * into v_submission from public.feedback_submissions
  where meeting_id = p_meeting_id and actor_role = v_actor_role for update;

  if v_submission.id is null then
    return jsonb_build_object('outcome', 'NOT_FOUND', 'message', 'Chưa có bản đánh giá nào để chỉnh sửa');
  end if;

  if v_submission.version <> p_expected_version then
    return jsonb_build_object('outcome', 'STALE_VERSION', 'message', 'Phiên bản đánh giá đã thay đổi, vui lòng tải lại');
  end if;

  -- 24h amendment cutoff check
  if clock_timestamp() > v_submission.submitted_at + interval '24 hours' or clock_timestamp() > coalesce(v_meeting.ends_at, v_meeting.starts_at + interval '90 minutes') + interval '7 days' then
    return jsonb_build_object('outcome', 'AMENDMENT_CUTOFF_EXCEEDED', 'message', 'Đã hết thời hạn 24 giờ để chỉnh sửa đánh giá');
  end if;

  update public.feedback_submissions set
    reported_outcome = p_reported_outcome,
    rating = p_rating,
    private_comment = nullif(trim(p_private_comment), ''),
    version = version + 1,
    updated_at = clock_timestamp()
  where id = v_submission.id
  returning * into v_submission;

  return jsonb_build_object(
    'outcome', 'OK',
    'submissionId', v_submission.id,
    'version', v_submission.version,
    'reportedOutcome', v_submission.reported_outcome
  );
end;
$$;

revoke all on function public.amend_meeting_feedback_v1(text, uuid, integer, text, integer, text) from public;
grant execute on function public.amend_meeting_feedback_v1(text, uuid, integer, text, integer, text) to service_role;

--------------------------------------------------------------------------------
-- RPC 3: Create or Update Meeting Note
--------------------------------------------------------------------------------
create or replace function public.create_or_update_meeting_note_v1(
  p_token_hash text,
  p_meeting_id uuid,
  p_visibility text,
  p_content text,
  p_note_id uuid default null
) returns jsonb language plpgsql security definer set search_path = public, pg_temp as $$
declare
  v_account uuid;
  v_group uuid;
  v_profile uuid;
  v_meeting public.meetings%rowtype;
  v_invitation public.invitations%rowtype;
  v_request public.matching_requests%rowtype;
  v_author_role text;
  v_note public.meeting_notes%rowtype;
begin
  select s.account_id into v_account
  from public.app_sessions s
  join public.authority_epochs e on e.account_id = s.account_id and e.epoch = s.authority_epoch
  where s.token_hash = p_token_hash and s.revoked_at is null and s.idle_expires_at > clock_timestamp() and s.absolute_expires_at > clock_timestamp();

  if v_account is null then return jsonb_build_object('outcome', 'FORBIDDEN'); end if;

  select * into v_meeting from public.meetings where id = p_meeting_id;
  select * into v_invitation from public.invitations where id = v_meeting.invitation_id;
  select * into v_request from public.matching_requests where id = v_invitation.request_id;

  v_group := public.authorized_group_for_session(p_token_hash);
  select id into v_profile from public.professional_profiles where account_id = v_account and active limit 1;

  if v_group is not null and v_request.group_id = v_group then
    v_author_role := 'GROUP_LEADER';
  elsif v_profile is not null and v_invitation.candidate_profile_id = v_profile then
    v_author_role := 'PROFESSIONAL';
  else
    return jsonb_build_object('outcome', 'FORBIDDEN', 'message', 'Bạn không có quyền ghi chú cho cuộc gặp này');
  end if;

  if p_note_id is not null then
    select * into v_note from public.meeting_notes where id = p_note_id for update;
    if v_note.id is null then return jsonb_build_object('outcome', 'NOT_FOUND'); end if;

    update public.meeting_notes set
      content = trim(p_content),
      visibility = p_visibility,
      version = version + 1,
      updated_at = clock_timestamp()
    where id = v_note.id
    returning * into v_note;
  else
    insert into public.meeting_notes (meeting_id, author_role, visibility, content, version)
    values (p_meeting_id, v_author_role, p_visibility, trim(p_content), 1)
    on conflict (meeting_id, author_role, visibility) do update set
      content = excluded.content,
      version = public.meeting_notes.version + 1,
      updated_at = clock_timestamp()
    returning * into v_note;
  end if;

  -- Record note version
  insert into public.meeting_note_versions (note_id, version, content, visibility)
  values (v_note.id, v_note.version, v_note.content, v_note.visibility);

  return jsonb_build_object(
    'outcome', 'OK',
    'noteId', v_note.id,
    'authorRole', v_note.author_role,
    'visibility', v_note.visibility,
    'content', v_note.content,
    'version', v_note.version
  );
end;
$$;

revoke all on function public.create_or_update_meeting_note_v1(text, uuid, text, text, uuid) from public;
grant execute on function public.create_or_update_meeting_note_v1(text, uuid, text, text, uuid) to service_role;

--------------------------------------------------------------------------------
-- RPC 4: Read Meeting Feedback & Notes for User
--------------------------------------------------------------------------------
create or replace function public.read_meeting_feedback_and_notes_v1(
  p_token_hash text,
  p_meeting_id uuid
) returns jsonb language plpgsql security definer set search_path = public, pg_temp as $$
declare
  v_account uuid;
  v_group uuid;
  v_profile uuid;
  v_meeting public.meetings%rowtype;
  v_invitation public.invitations%rowtype;
  v_request public.matching_requests%rowtype;
  v_caller_role text;
  v_my_submission jsonb;
  v_other_submission jsonb;
  v_notes jsonb;
begin
  select s.account_id into v_account
  from public.app_sessions s
  join public.authority_epochs e on e.account_id = s.account_id and e.epoch = s.authority_epoch
  where s.token_hash = p_token_hash and s.revoked_at is null and s.idle_expires_at > clock_timestamp() and s.absolute_expires_at > clock_timestamp();

  if v_account is null then return jsonb_build_object('outcome', 'FORBIDDEN'); end if;

  select * into v_meeting from public.meetings where id = p_meeting_id;
  if v_meeting.id is null then return jsonb_build_object('outcome', 'NOT_FOUND'); end if;

  select * into v_invitation from public.invitations where id = v_meeting.invitation_id;
  select * into v_request from public.matching_requests where id = v_invitation.request_id;

  v_group := public.authorized_group_for_session(p_token_hash);
  select id into v_profile from public.professional_profiles where account_id = v_account and active limit 1;

  if v_group is not null and v_request.group_id = v_group then
    v_caller_role := 'GROUP_LEADER';
  elsif v_profile is not null and v_invitation.candidate_profile_id = v_profile then
    v_caller_role := 'PROFESSIONAL';
  else
    return jsonb_build_object('outcome', 'FORBIDDEN');
  end if;

  -- My feedback
  select jsonb_build_object(
    'id', f.id,
    'reportedOutcome', f.reported_outcome,
    'rating', f.rating,
    'privateComment', f.private_comment,
    'version', f.version,
    'submittedAt', f.submitted_at
  ) into v_my_submission
  from public.feedback_submissions f
  where f.meeting_id = p_meeting_id and f.actor_role = v_caller_role;

  -- Counterparty feedback (SAFE status projection only - no private comments revealed)
  select jsonb_build_object(
    'reportedOutcome', f.reported_outcome,
    'submittedAt', f.submitted_at
  ) into v_other_submission
  from public.feedback_submissions f
  where f.meeting_id = p_meeting_id and f.actor_role <> v_caller_role;

  -- Notes (My private notes + shared counterparty notes)
  select coalesce(jsonb_agg(jsonb_build_object(
    'id', n.id,
    'authorRole', n.author_role,
    'visibility', n.visibility,
    'content', n.content,
    'version', n.version,
    'updatedAt', n.updated_at
  ) order by n.created_at), '[]'::jsonb) into v_notes
  from public.meeting_notes n
  where n.meeting_id = p_meeting_id and (
    n.author_role = v_caller_role or n.visibility = 'SHARED_COUNTERPARTY'
  );

  return jsonb_build_object(
    'outcome', 'OK',
    'meetingId', p_meeting_id,
    'meetingStatus', v_meeting.status,
    'callerRole', v_caller_role,
    'mySubmission', v_my_submission,
    'counterpartySubmission', v_other_submission,
    'notes', v_notes
  );
end;
$$;

revoke all on function public.read_meeting_feedback_and_notes_v1(text, uuid) from public;
grant execute on function public.read_meeting_feedback_and_notes_v1(text, uuid) to service_role;

--------------------------------------------------------------------------------
-- RPC 5: Resolve Outcome Dispute (Admin)
--------------------------------------------------------------------------------
create or replace function public.resolve_outcome_dispute_v1(
  p_admin_token_hash text,
  p_dispute_id uuid,
  p_resolution text,
  p_fault_side text,
  p_reason text
) returns jsonb language plpgsql security definer set search_path = public, pg_temp as $$
declare
  v_session public.app_sessions%rowtype;
  v_role public.role_assignments%rowtype;
  v_dispute public.outcome_disputes%rowtype;
  v_meeting public.meetings%rowtype;
  v_resolution_id uuid;
  v_final_meeting_status text;
begin
  -- Validate privileged admin session
  select s.* into v_session from public.app_sessions s
  join public.authority_epochs e on e.account_id = s.account_id and e.epoch = s.authority_epoch
  where s.token_hash = p_admin_token_hash and s.revoked_at is null and s.idle_expires_at > clock_timestamp() and s.absolute_expires_at > clock_timestamp();

  if v_session.id is null then return jsonb_build_object('outcome', 'FORBIDDEN'); end if;

  select * into v_role from public.role_assignments where id = v_session.role_assignment_id and account_id = v_session.account_id and active;
  if v_role.id is null or v_role.role not in ('QUAN_TRI', 'TRUST_ROOT', 'ADMIN') then
    return jsonb_build_object('outcome', 'FORBIDDEN');
  end if;

  select * into v_dispute from public.outcome_disputes where id = p_dispute_id for update;
  if v_dispute.id is null then return jsonb_build_object('outcome', 'NOT_FOUND'); end if;
  if v_dispute.status = 'RESOLVED' then
    return jsonb_build_object('outcome', 'ALREADY_RESOLVED', 'message', 'Tranh chấp này đã được giải quyết');
  end if;

  select * into v_meeting from public.meetings where id = v_dispute.meeting_id for update;

  if p_resolution = 'COMPLETED' then
    v_final_meeting_status := 'COMPLETED';
  elsif p_resolution = 'IDENTIFIED_SIDE_NO_SHOW' then
    v_final_meeting_status := 'NO_SHOW';
  else
    v_final_meeting_status := 'COMPLETED'; -- Insufficient evidence defaults to COMPLETED without penalty
  end if;

  insert into public.outcome_resolutions (
    dispute_id, meeting_id, resolution, fault_side, reason, resolved_by
  ) values (
    p_dispute_id, v_dispute.meeting_id, p_resolution, p_fault_side, trim(p_reason), v_session.account_id
  ) returning id into v_resolution_id;

  update public.outcome_disputes set
    status = 'RESOLVED',
    resolved_at = clock_timestamp()
  where id = p_dispute_id;

  update public.meetings set
    status = v_final_meeting_status
  where id = v_dispute.meeting_id;

  return jsonb_build_object(
    'outcome', 'OK',
    'disputeId', p_dispute_id,
    'resolutionId', v_resolution_id,
    'finalStatus', v_final_meeting_status
  );
end;
$$;

revoke all on function public.resolve_outcome_dispute_v1(text, uuid, text, text, text) from public;
grant execute on function public.resolve_outcome_dispute_v1(text, uuid, text, text, text) to service_role;

--------------------------------------------------------------------------------
-- RPC 6: Read Admin Disputes
--------------------------------------------------------------------------------
create or replace function public.read_admin_disputes_v1(
  p_admin_token_hash text
) returns jsonb language plpgsql security definer set search_path = public, pg_temp as $$
declare
  v_session public.app_sessions%rowtype;
  v_role public.role_assignments%rowtype;
  v_disputes jsonb;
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
    'disputeId', d.id,
    'meetingId', m.id,
    'projectTitle', p.title,
    'groupCode', g.code,
    'candidateName', i.candidate_name,
    'startsAt', m.starts_at,
    'disputeStatus', d.status,
    'openedAt', d.opened_at,
    'resolvedAt', d.resolved_at,
    'submissions', (
      select jsonb_agg(jsonb_build_object(
        'actorRole', f.actor_role,
        'reportedOutcome', f.reported_outcome,
        'rating', f.rating,
        'privateComment', f.private_comment,
        'submittedAt', f.submitted_at
      ))
      from public.feedback_submissions f where f.meeting_id = m.id
    ),
    'resolution', (
      select jsonb_build_object(
        'resolution', r.resolution,
        'faultSide', r.fault_side,
        'reason', r.reason,
        'resolvedAt', r.resolved_at
      )
      from public.outcome_resolutions r where r.dispute_id = d.id
    )
  ) order by d.opened_at desc), '[]'::jsonb) into v_disputes
  from public.outcome_disputes d
  join public.meetings m on m.id = d.meeting_id
  join public.invitations i on i.id = m.invitation_id
  join public.matching_requests mr on mr.id = i.request_id
  join public.projects p on p.id = mr.project_id
  join public.groups g on g.id = mr.group_id;

  return jsonb_build_object(
    'outcome', 'OK',
    'disputes', v_disputes
  );
end;
$$;

revoke all on function public.read_admin_disputes_v1(text) from public;
grant execute on function public.read_admin_disputes_v1(text) to service_role;
