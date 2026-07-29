-- A weekly slot definition is not itself a booking choice.  Persist the exact
-- occurrence selected by the group so dispatch and room confirmation can
-- revalidate the 48-hour/30-day rules without trusting the browser.
alter table public.slot_selection_items
  add column if not exists occurrence_starts_at timestamptz,
  add column if not exists occurrence_ends_at timestamptz;

alter table public.slot_selection_items drop constraint if exists slot_selection_items_pkey;
alter table public.slot_selection_items
  add primary key (selection_set_id, slot_version_id, occurrence_starts_at);

create or replace function public.read_eligible_slot_occurrences()
returns jsonb language sql security definer set search_path=public,pg_temp as $$
  with active_schedule as (
    select id, timezone from public.schedule_versions where active limit 1
  ), dates as (
    select d::date as day
    from generate_series(
      (clock_timestamp() at time zone 'Asia/Ho_Chi_Minh')::date,
      ((clock_timestamp() at time zone 'Asia/Ho_Chi_Minh')::date + 30), interval '1 day'
    ) d
  ), occurrences as (
    select s.id as slot_version_id, s.weekday, s.slot_number, s.supported_modes,
      ((dates.day + s.starts_at) at time zone a.timezone) as starts_at,
      ((dates.day + s.ends_at) at time zone a.timezone) as ends_at
    from active_schedule a join public.slot_versions s on s.schedule_version_id=a.id and s.active
    join dates on extract(isodow from dates.day)::smallint=s.weekday
  )
  select coalesce(jsonb_agg(jsonb_build_object(
    'slotVersionId', slot_version_id, 'weekday', weekday, 'slotNumber', slot_number,
    'startsAt', starts_at, 'endsAt', ends_at, 'supportedModes', supported_modes
  ) order by starts_at), '[]'::jsonb)
  from occurrences
  where starts_at >= clock_timestamp() + interval '48 hours'
    and starts_at < clock_timestamp() + interval '30 days';
$$;

create or replace function public.update_slot_selection_occurrences(
  p_token_hash text, p_set_id uuid, p_expected_version integer, p_occurrences jsonb
) returns jsonb language plpgsql security definer set search_path=public,pg_temp as $$
declare v_group uuid; v_set public.slot_selection_sets%rowtype; v_hash text;
begin
  v_group := public.authorized_group_for_session(p_token_hash);
  select * into v_set from public.slot_selection_sets where id=p_set_id for update;
  if v_group is null or v_set.id is null or v_set.group_id<>v_group or v_set.state<>'MUTABLE'
    or v_set.version<>p_expected_version or jsonb_typeof(p_occurrences)<>'array'
    or jsonb_array_length(p_occurrences)=0 or jsonb_array_length(p_occurrences)>100
    or octet_length(p_occurrences::text)>32768 then return jsonb_build_object('outcome','STALE_OR_INVALID'); end if;
  if exists (
    select 1 from jsonb_to_recordset(p_occurrences) as x(slot_version_id uuid, starts_at timestamptz)
    left join public.slot_versions s on s.id=x.slot_version_id and s.schedule_version_id=v_set.schedule_version_id and s.active
    where s.id is null or x.starts_at < clock_timestamp()+interval '48 hours' or x.starts_at >= clock_timestamp()+interval '30 days'
      or extract(isodow from x.starts_at at time zone 'Asia/Ho_Chi_Minh')::smallint<>s.weekday
      or (x.starts_at at time zone 'Asia/Ho_Chi_Minh')::time<>s.starts_at
  ) then return jsonb_build_object('outcome','STALE_OR_INVALID'); end if;
  delete from public.slot_selection_items where selection_set_id=v_set.id;
  insert into public.slot_selection_items(selection_set_id,slot_version_id,occurrence_starts_at,occurrence_ends_at)
  select v_set.id,x.slot_version_id,x.starts_at,x.starts_at + (s.ends_at-s.starts_at)
  from jsonb_to_recordset(p_occurrences) as x(slot_version_id uuid, starts_at timestamptz)
  join public.slot_versions s on s.id=x.slot_version_id;
  select encode(extensions.digest(coalesce(string_agg(slot_version_id::text||'@'||occurrence_starts_at::text,',' order by slot_version_id,occurrence_starts_at),''),'sha256'),'hex') into v_hash
  from public.slot_selection_items where selection_set_id=v_set.id;
  update public.slot_selection_sets set version=version+1,content_hash=v_hash,idle_expires_at=least(absolute_expires_at,clock_timestamp()+interval '24 hours'),updated_at=clock_timestamp() where id=v_set.id;
  return jsonb_build_object('outcome','UPDATED','version',v_set.version+1,'contentHash',v_hash);
end $$;

create or replace function public.freeze_slot_selection_set(p_token_hash text,p_set_id uuid,p_expected_version integer,p_expected_hash text)
returns text language plpgsql security definer set search_path=public,pg_temp as $$
declare v_group uuid; v public.slot_selection_sets%rowtype;
begin
  v_group:=public.authorized_group_for_session(p_token_hash); select * into v from public.slot_selection_sets where id=p_set_id for update;
  if v_group is null or v.id is null or v.group_id<>v_group or v.state<>'MUTABLE' or v.version<>p_expected_version or v.content_hash<>p_expected_hash
    or clock_timestamp()>=v.idle_expires_at or clock_timestamp()>=v.absolute_expires_at
    or exists(select 1 from public.slot_selection_items where selection_set_id=v.id and occurrence_starts_at is null)
    or not exists(select 1 from public.slot_selection_items where selection_set_id=v.id) then return 'FREEZE_STALE_OR_INVALID'; end if;
  update public.slot_selection_sets set state='FROZEN',updated_at=clock_timestamp() where id=v.id;
  update public.matching_requests set selected_slots=(select jsonb_agg(jsonb_build_object('slotVersionId',slot_version_id,'startsAt',occurrence_starts_at,'endsAt',occurrence_ends_at) order by occurrence_starts_at) from public.slot_selection_items where selection_set_id=v.id),status='PENDING_SELECTION',version=version+1,updated_at=clock_timestamp() where id=v.request_id and status='DRAFT';
  if not found then return 'FREEZE_STALE_OR_INVALID'; end if;
  return 'FROZEN';
end $$;

revoke all on function public.read_eligible_slot_occurrences(), public.update_slot_selection_occurrences(text,uuid,integer,jsonb) from public;
grant execute on function public.read_eligible_slot_occurrences(), public.update_slot_selection_occurrences(text,uuid,integer,jsonb) to service_role;

-- Compatibility contract for older callers: their weekly IDs are expanded to
-- the first eligible concrete occurrence. New UI always sends exact dates.
create or replace function public.update_slot_selection_set(p_token_hash text,p_set_id uuid,p_expected_version integer,p_add uuid[],p_remove uuid[])
returns jsonb language plpgsql security definer set search_path=public,pg_temp as $$
declare v_payload jsonb;
begin
  if coalesce(cardinality(p_remove),0)>0 then return jsonb_build_object('outcome','STALE_OR_INVALID'); end if;
  select coalesce(jsonb_agg(jsonb_build_object(
    'slot_version_id',(item->>'slotVersionId')::uuid,
    'starts_at',(item->>'startsAt')::timestamptz
  )),'[]'::jsonb) into v_payload
  from jsonb_array_elements(public.read_eligible_slot_occurrences()) item
  where (item->>'slotVersionId')::uuid=any(coalesce(p_add,array[]::uuid[]));
  -- one earliest occurrence per weekly slot is sufficient for legacy callers.
  select coalesce(jsonb_agg(item),'[]'::jsonb) into v_payload from (
    select distinct on ((item->>'slot_version_id')) item
    from jsonb_array_elements(v_payload) item order by item->>'slot_version_id', item->>'starts_at'
  ) q;
  return public.update_slot_selection_occurrences(p_token_hash,p_set_id,p_expected_version,v_payload);
end $$;
