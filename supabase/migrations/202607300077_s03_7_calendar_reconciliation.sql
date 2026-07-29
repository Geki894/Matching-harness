alter table public.calendar_event_projections drop constraint if exists calendar_event_projections_status_check;
alter table public.calendar_event_projections add constraint calendar_event_projections_status_check check (status in ('ACTIVE','CANCELLED','CANCEL_PENDING','DRIFTED'));
alter table public.calendar_event_projections add column if not exists last_reconciled_at timestamptz;
alter table public.calendar_event_projections add column if not exists provider_meet_url text;

create or replace function public.reconcile_calendar_projection(
  p_token_hash text,p_meeting_id uuid,p_expected_generation integer,p_provider_event_id text,p_provider_meet_url text,p_provider_exists boolean
) returns text language plpgsql security definer set search_path=public,pg_temp as $$
declare v_group uuid; v_projection public.calendar_event_projections%rowtype;
begin
  v_group:=public.authorized_group_for_session(p_token_hash);
  if v_group is null or not exists(select 1 from public.meetings m join public.invitations i on i.id=m.invitation_id join public.matching_requests mr on mr.id=i.request_id where m.id=p_meeting_id and mr.group_id=v_group) then return 'FORBIDDEN'; end if;
  select * into v_projection from public.calendar_event_projections where meeting_id=p_meeting_id for update;
  if v_projection.meeting_id is null or v_projection.generation<>p_expected_generation then return 'STALE_PROVIDER_GENERATION'; end if;
  if not p_provider_exists or p_provider_event_id<>v_projection.provider_event_id or p_provider_meet_url !~ '^https://meet[.]google[.]com/[a-z-]+$' then
    update public.calendar_event_projections set status='DRIFTED',last_reconciled_at=clock_timestamp(),provider_meet_url=null where meeting_id=p_meeting_id;
    return 'DRIFTED';
  end if;
  update public.calendar_event_projections set status='ACTIVE',provider_meet_url=p_provider_meet_url,last_reconciled_at=clock_timestamp() where meeting_id=p_meeting_id;
  return 'CONSISTENT';
end $$;
revoke all on function public.reconcile_calendar_projection(text,uuid,integer,text,text,boolean) from public;
grant execute on function public.reconcile_calendar_projection(text,uuid,integer,text,text,boolean) to service_role;
