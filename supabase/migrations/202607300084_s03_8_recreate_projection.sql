create or replace function public.complete_recipient_containment_with_recreated_event(p_admin_token_hash text,p_incident_id uuid,p_expected_generation integer,p_provider_event_id text,p_meet_url text)
returns text language plpgsql security definer set search_path=public,pg_temp as $$
declare v public.recipient_containment_incidents%rowtype;
begin
 if not exists(select 1 from public.admin_config_actor(p_admin_token_hash)) then return 'FORBIDDEN'; end if;
 select * into v from public.recipient_containment_incidents where id=p_incident_id for update;
 if v.id is null or v.status<>'CONTAINING' or v.generation<>p_expected_generation or p_provider_event_id !~ '^[a-v0-9]+$' or p_meet_url !~ '^https://meet[.]google[.]com/[a-z-]+$' then return 'STALE_PROVIDER_GENERATION'; end if;
 update public.calendar_event_projections set provider_event_id=p_provider_event_id,meet_url=p_meet_url,status='ACTIVE',generation=v.generation,last_reconciled_at=clock_timestamp(),provider_meet_url=p_meet_url where meeting_id=v.meeting_id;
 update public.recipient_containment_incidents set status='CONTAINED',provider_proof=jsonb_build_object('recreatedEventId',p_provider_event_id,'meetUrl',p_meet_url),resolved_at=clock_timestamp() where id=v.id;
 return 'CONTAINED';
end $$;
revoke all on function public.complete_recipient_containment_with_recreated_event(text,uuid,integer,text,text) from public;
grant execute on function public.complete_recipient_containment_with_recreated_event(text,uuid,integer,text,text) to service_role;
