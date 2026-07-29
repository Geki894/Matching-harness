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
revoke all on function public.upsert_admin_taxonomy(text,integer,text,text,text,boolean),public.read_admin_configuration(text) from public;
grant execute on function public.upsert_admin_taxonomy(text,integer,text,text,text,boolean),public.read_admin_configuration(text) to service_role;
