create table public.resource_recovery_incidents (
  id uuid primary key default gen_random_uuid(),
  meeting_id uuid not null unique references public.meetings(id) on delete cascade,
  attempt_count integer not null default 0 check (attempt_count between 0 and 3),
  status text not null default 'RETRY_PENDING'
    check (status in ('RETRY_PENDING', 'OPEN', 'RESOLVED', 'CANCELLED')),
  last_error_code text not null default '' check (last_error_code ~ '^[A-Z0-9_:-]{0,120}$'),
  created_at timestamptz not null default clock_timestamp(),
  updated_at timestamptz not null default clock_timestamp(),
  resolved_at timestamptz
);
alter table public.resource_recovery_incidents enable row level security;
alter table public.resource_recovery_incidents force row level security;
revoke all on public.resource_recovery_incidents from anon, authenticated, service_role;

create or replace function public.record_online_provisioning_failure(
  p_meeting_id uuid,
  p_error_code text
)
returns text
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_meeting public.meetings%rowtype;
  v_attempt integer;
begin
  select * into v_meeting from public.meetings where id = p_meeting_id for update;
  if v_meeting.id is null
    or v_meeting.mode <> 'TRUC_TUYEN'
    or v_meeting.status <> 'PROVISIONING'
    or v_meeting.provisioning_state <> 'ONLINE_PENDING'
    or p_error_code !~ '^[A-Z0-9_:-]{1,120}$' then
    return 'STALE_OR_FORBIDDEN';
  end if;
  insert into public.resource_recovery_incidents(
    meeting_id, attempt_count, status, last_error_code
  ) values (
    p_meeting_id, 1, 'RETRY_PENDING', p_error_code
  )
  on conflict(meeting_id) do update
    set attempt_count = least(3, public.resource_recovery_incidents.attempt_count + 1),
        status = case
          when public.resource_recovery_incidents.attempt_count + 1 >= 3 then 'OPEN'
          else 'RETRY_PENDING'
        end,
        last_error_code = excluded.last_error_code,
        updated_at = clock_timestamp()
  returning attempt_count into v_attempt;
  perform public.record_audit_event(
    null, null, 'server', 'SERVER', null, null,
    'meeting-recovery', 'PROVISION_FAILURE', p_error_code, 'SUCCESS',
    jsonb_build_object('meeting_id', p_meeting_id, 'attempt_count', v_attempt)
  );
  return case when v_attempt >= 3 then 'INCIDENT_OPEN' else 'RETRY_PENDING' end;
end
$$;

create or replace function public.read_online_meeting_for_group(
  p_token_hash text,
  p_meeting_id uuid
)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare v_group uuid;
begin
  v_group := public.authorized_group_for_session(p_token_hash);
  if v_group is null then return jsonb_build_object('outcome', 'FORBIDDEN'); end if;
  return coalesce((
    select jsonb_build_object(
      'outcome', 'PROVISIONING',
      'meetingId', m.id,
      'projectTitle', p.title,
      'startsAt', m.starts_at,
      'endsAt', m.ends_at,
      'attendees', coalesce((
        select jsonb_agg(mp.email order by mp.email)
        from public.meeting_participants mp where mp.meeting_id = m.id
      ), '[]'::jsonb),
      'attemptCount', coalesce(ri.attempt_count, 0)
    )
    from public.meetings m
    join public.invitations i on i.id = m.invitation_id
    join public.matching_requests mr on mr.id = i.request_id
    join public.projects p on p.id = mr.project_id
    left join public.resource_recovery_incidents ri on ri.meeting_id = m.id
    where m.id = p_meeting_id
      and mr.group_id = v_group
      and m.mode = 'TRUC_TUYEN'
      and m.status = 'PROVISIONING'
  ), jsonb_build_object('outcome', 'MEETING_CONFLICT_OR_STALE'));
end
$$;

create or replace function public.read_resource_recovery_queue_as_admin(
  p_admin_token_hash text
)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare v_session public.app_sessions%rowtype; v_role public.role_assignments%rowtype;
begin
  select s.* into v_session
  from public.app_sessions s
  join public.authority_epochs e
    on e.account_id = s.account_id and e.epoch = s.authority_epoch
  where s.token_hash = p_admin_token_hash
    and s.revoked_at is null
    and s.idle_expires_at > clock_timestamp()
    and s.absolute_expires_at > clock_timestamp();
  select * into v_role
  from public.role_assignments
  where id = v_session.role_assignment_id and active;
  if v_session.id is null or v_role.role <> 'QUAN_TRI' then
    return jsonb_build_object('outcome', 'FORBIDDEN');
  end if;
  return jsonb_build_object(
    'outcome', 'OK',
    'incidents', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id', ri.id,
        'meetingId', m.id,
        'attemptCount', ri.attempt_count,
        'lastErrorCode', ri.last_error_code,
        'startsAt', m.starts_at,
        'projectTitle', p.title
      ) order by ri.updated_at desc)
      from public.resource_recovery_incidents ri
      join public.meetings m on m.id = ri.meeting_id
      join public.invitations i on i.id = m.invitation_id
      join public.matching_requests mr on mr.id = i.request_id
      join public.projects p on p.id = mr.project_id
      where ri.status = 'OPEN'
    ), '[]'::jsonb)
  );
end
$$;

revoke all on function public.record_online_provisioning_failure(uuid, text) from public;
revoke all on function public.read_online_meeting_for_group(text, uuid) from public;
revoke all on function public.read_resource_recovery_queue_as_admin(text) from public;
grant execute on function public.record_online_provisioning_failure(uuid, text) to service_role;
grant execute on function public.read_online_meeting_for_group(text, uuid) to service_role;
grant execute on function public.read_resource_recovery_queue_as_admin(text) to service_role;
