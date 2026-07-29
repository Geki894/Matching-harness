alter table public.calendar_event_projections
  drop constraint if exists calendar_event_projections_status_check;
alter table public.calendar_event_projections
  add constraint calendar_event_projections_status_check
  check (status in ('ACTIVE', 'CANCEL_PENDING', 'CANCELLED'));

create or replace function public.read_calendar_projection_for_session(
  p_token_hash text,
  p_meeting_id uuid
)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_account uuid;
  v_group uuid;
  v_profile uuid;
begin
  select s.account_id into v_account
  from public.app_sessions s
  join public.authority_epochs e
    on e.account_id = s.account_id and e.epoch = s.authority_epoch
  where s.token_hash = p_token_hash
    and s.revoked_at is null
    and s.idle_expires_at > clock_timestamp()
    and s.absolute_expires_at > clock_timestamp();
  v_group := public.authorized_group_for_session(p_token_hash);
  select id into v_profile
  from public.professional_profiles
  where account_id = v_account and active
  limit 1;
  return coalesce((
    select jsonb_build_object(
      'outcome', 'OK',
      'providerEventId', cep.provider_event_id,
      'status', cep.status
    )
    from public.meetings m
    join public.invitations i on i.id = m.invitation_id
    join public.matching_requests mr on mr.id = i.request_id
    join public.calendar_event_projections cep on cep.meeting_id = m.id
    where m.id = p_meeting_id
      and m.mode = 'TRUC_TUYEN'
      and (mr.group_id = v_group or i.candidate_profile_id = v_profile)
  ), jsonb_build_object('outcome', 'FORBIDDEN'));
end
$$;

create or replace function public.mark_calendar_cancellation_pending(p_meeting_id uuid)
returns text
language plpgsql
security definer
set search_path = public, pg_temp
as $$
begin
  update public.calendar_event_projections
  set status = 'CANCEL_PENDING'
  where meeting_id = p_meeting_id and status = 'ACTIVE';
  return case when found then 'PENDING' else 'NOT_APPLICABLE' end;
end
$$;

create or replace function public.complete_calendar_cancellation(p_meeting_id uuid)
returns text
language plpgsql
security definer
set search_path = public, pg_temp
as $$
begin
  update public.calendar_event_projections
  set status = 'CANCELLED', cancelled_at = clock_timestamp()
  where meeting_id = p_meeting_id and status = 'CANCEL_PENDING';
  return case when found then 'CANCELLED' else 'NOT_APPLICABLE' end;
end
$$;

revoke all on function public.read_calendar_projection_for_session(text, uuid) from public;
revoke all on function public.mark_calendar_cancellation_pending(uuid) from public;
revoke all on function public.complete_calendar_cancellation(uuid) from public;
grant execute on function public.read_calendar_projection_for_session(text, uuid) to service_role;
grant execute on function public.mark_calendar_cancellation_pending(uuid) to service_role;
grant execute on function public.complete_calendar_cancellation(uuid) to service_role;
