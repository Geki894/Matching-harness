create table public.admin_configuration_state (
  singleton boolean primary key default true check (singleton),
  version integer not null default 1 check (version > 0),
  updated_at timestamptz not null default clock_timestamp()
);
insert into public.admin_configuration_state(singleton) values (true) on conflict do nothing;
alter table public.admin_configuration_state enable row level security;
alter table public.admin_configuration_state force row level security;
revoke all on public.admin_configuration_state from anon, authenticated, service_role;

create or replace function public.admin_config_actor(p_token_hash text)
returns table(account_id uuid, context_key text)
language sql
security definer
set search_path = public, pg_temp
as $$
  select s.account_id, r.context_key
  from public.app_sessions s
  join public.authority_epochs e on e.account_id=s.account_id and e.epoch=s.authority_epoch
  join public.role_assignments r on r.id=s.role_assignment_id and r.active and r.role='QUAN_TRI'
  where s.token_hash=p_token_hash and s.revoked_at is null
    and s.idle_expires_at>clock_timestamp() and s.absolute_expires_at>clock_timestamp()
$$;

create or replace function public.replace_admin_schedule(
  p_admin_token_hash text,
  p_expected_config_version integer,
  p_slots jsonb
)
returns text
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare v_actor record; v_state public.admin_configuration_state%rowtype; v_schedule uuid; v_count integer;
begin
  select * into v_actor from public.admin_config_actor(p_admin_token_hash);
  select * into v_state from public.admin_configuration_state where singleton for update;
  if v_actor.account_id is null or v_state.version<>p_expected_config_version
    or jsonb_typeof(p_slots)<>'array' or jsonb_array_length(p_slots) not between 1 and 24 then return 'STALE_OR_INVALID'; end if;
  select count(*) into v_count from jsonb_to_recordset(p_slots)
    as x(weekday smallint,slot_number smallint,starts_at time,ends_at time,modes text[]);
  if v_count<>jsonb_array_length(p_slots)
    or exists(select 1 from jsonb_to_recordset(p_slots) as x(weekday smallint,slot_number smallint,starts_at time,ends_at time,modes text[])
      where weekday not between 1 and 6 or slot_number not between 1 and 4
        or starts_at is null or ends_at is null or ends_at<=starts_at
        or cardinality(modes) not between 1 and 2 or not modes <@ array['TRUC_TIEP','TRUC_TUYEN']::text[])
    or exists(select 1 from jsonb_to_recordset(p_slots) as x(weekday smallint,slot_number smallint,starts_at time,ends_at time,modes text[])
      group by weekday,slot_number having count(*)>1) then return 'STALE_OR_INVALID'; end if;
  insert into public.schedule_versions(version_no,active)
  values((select coalesce(max(version_no),0)+1 from public.schedule_versions),false)
  returning id into v_schedule;
  insert into public.slot_versions(schedule_version_id,weekday,slot_number,starts_at,ends_at,supported_modes)
  select v_schedule,weekday,slot_number,starts_at,ends_at,modes
  from jsonb_to_recordset(p_slots) as x(weekday smallint,slot_number smallint,starts_at time,ends_at time,modes text[]);
  update public.schedule_versions set active=false where active;
  update public.schedule_versions set active=true where id=v_schedule;
  update public.admin_configuration_state set version=version+1,updated_at=clock_timestamp() where singleton;
  perform public.record_audit_event(v_actor.account_id,null,v_actor.context_key,'SERVER',null,null,'admin-config','REPLACE_SCHEDULE','', 'SUCCESS',jsonb_build_object('schedule_id',v_schedule));
  return 'UPDATED';
end $$;

create or replace function public.upsert_admin_room(
  p_admin_token_hash text,p_expected_config_version integer,p_code text,p_name text,p_capacity integer,p_capabilities text[]
) returns text language plpgsql security definer set search_path=public,pg_temp as $$
declare v_actor record; v_state public.admin_configuration_state%rowtype; v_room uuid;
begin
 select * into v_actor from public.admin_config_actor(p_admin_token_hash); select * into v_state from public.admin_configuration_state where singleton for update;
 if v_actor.account_id is null or v_state.version<>p_expected_config_version or trim(p_code)='' or length(trim(p_name))<2 or p_capacity not between 1 and 500
   or cardinality(p_capabilities) is null or not p_capabilities <@ array['MAY_CHIEU','BANG_VIET','VIDEO_CONFERENCE','ACCESSIBLE']::text[] then return 'STALE_OR_INVALID'; end if;
 insert into public.rooms(code,name,capacity) values(upper(trim(p_code)),trim(p_name),p_capacity)
 on conflict(code) do update set name=excluded.name,capacity=excluded.capacity,active=true returning id into v_room;
 delete from public.room_capabilities where room_id=v_room;
 insert into public.room_capabilities(room_id,capability) select v_room,unnest(p_capabilities);
 update public.admin_configuration_state set version=version+1,updated_at=clock_timestamp() where singleton;
 perform public.record_audit_event(v_actor.account_id,null,v_actor.context_key,'SERVER',null,null,'admin-config','UPSERT_ROOM','', 'SUCCESS',jsonb_build_object('room_id',v_room));
 return 'UPDATED';
end $$;

create or replace function public.upsert_admin_taxonomy(
  p_admin_token_hash text,p_expected_config_version integer,p_code text,p_label_vi text,p_kind text,p_active boolean
) returns text language plpgsql security definer set search_path=public,pg_temp as $$
declare v_actor record; v_state public.admin_configuration_state%rowtype;
begin
 select * into v_actor from public.admin_config_actor(p_admin_token_hash); select * into v_state from public.admin_configuration_state where singleton for update;
 if v_actor.account_id is null or v_state.version<>p_expected_config_version or upper(trim(p_code)) !~ '^[A-Z0-9_-]{2,48}$'
   or length(trim(p_label_vi)) not between 2 and 120 or p_kind not in ('NGANH','CHUYEN_MON','QUAN_TAM') then return 'STALE_OR_INVALID'; end if;
 insert into public.taxonomy_nodes(code,label_vi,kind,active) values(upper(trim(p_code)),trim(p_label_vi),p_kind,p_active)
 on conflict(code) do update set label_vi=excluded.label_vi,kind=excluded.kind,active=excluded.active;
 update public.admin_configuration_state set version=version+1,updated_at=clock_timestamp() where singleton;
 perform public.record_audit_event(v_actor.account_id,null,v_actor.context_key,'SERVER',null,null,'admin-config','UPSERT_TAXONOMY','', 'SUCCESS',jsonb_build_object('code',upper(trim(p_code))));
 return 'UPDATED';
end $$;

create or replace function public.read_admin_configuration(p_admin_token_hash text)
returns jsonb language plpgsql security definer set search_path=public,pg_temp as $$
declare v_actor record;
begin
 select * into v_actor from public.admin_config_actor(p_admin_token_hash);
 if v_actor.account_id is null then return jsonb_build_object('outcome','FORBIDDEN'); end if;
 return jsonb_build_object(
  'outcome','OK',
  'version',(select version from public.admin_configuration_state where singleton),
  'taxonomy',coalesce((select jsonb_agg(jsonb_build_object('code',code,'label',label_vi,'kind',kind,'active',active) order by kind,code) from public.taxonomy_nodes),'[]'::jsonb),
  'slots',coalesce((select jsonb_agg(jsonb_build_object('weekday',weekday,'slotNumber',slot_number,'startsAt',to_char(starts_at,'HH24:MI'),'endsAt',to_char(ends_at,'HH24:MI'),'modes',supported_modes) order by weekday,slot_number) from public.slot_versions s join public.schedule_versions v on v.id=s.schedule_version_id and v.active),'[]'::jsonb),
  'rooms',coalesce((select jsonb_agg(jsonb_build_object('code',code,'name',name,'capacity',capacity,'capabilities',(select coalesce(jsonb_agg(capability order by capability),'[]'::jsonb) from public.room_capabilities c where c.room_id=r.id)) order by code) from public.rooms r where active),'[]'::jsonb)
 );
end $$;

revoke all on function public.admin_config_actor(text),public.replace_admin_schedule(text,integer,jsonb),public.upsert_admin_room(text,integer,text,text,integer,text[]),public.upsert_admin_taxonomy(text,integer,text,text,text,boolean),public.read_admin_configuration(text) from public;
grant execute on function public.admin_config_actor(text),public.replace_admin_schedule(text,integer,jsonb),public.upsert_admin_room(text,integer,text,text,integer,text[]),public.upsert_admin_taxonomy(text,integer,text,text,text,boolean),public.read_admin_configuration(text) to service_role;
