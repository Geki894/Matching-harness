create or replace function public.read_recipient_containment_queue_as_admin(p_admin_token_hash text)
returns jsonb language plpgsql security definer set search_path=public,pg_temp as $$
begin
  if not exists(select 1 from public.admin_config_actor(p_admin_token_hash)) then return jsonb_build_object('outcome','FORBIDDEN'); end if;
  return jsonb_build_object('outcome','OK','incidents',coalesce((select jsonb_agg(jsonb_build_object('id',c.id,'meetingId',c.meeting_id,'recipientEmail',c.recipient_email,'generation',c.generation,'status',c.status,'providerEventId',p.provider_event_id) order by c.created_at) from public.recipient_containment_incidents c left join public.calendar_event_projections p on p.meeting_id=c.meeting_id where c.status='CONTAINING'),'[]'::jsonb));
end $$;

create or replace function public.resolve_recipient_containment(
  p_admin_token_hash text,p_incident_id uuid,p_expected_generation integer,p_target_absent boolean,p_provider_proof jsonb
) returns text language plpgsql security definer set search_path=public,pg_temp as $$
declare v public.recipient_containment_incidents%rowtype;
begin
  if not exists(select 1 from public.admin_config_actor(p_admin_token_hash)) then return 'FORBIDDEN'; end if;
  select * into v from public.recipient_containment_incidents where id=p_incident_id for update;
  if v.id is null or v.generation<>p_expected_generation or v.status<>'CONTAINING' then return 'STALE_PROVIDER_GENERATION'; end if;
  update public.recipient_containment_incidents set status=case when p_target_absent then 'CONTAINED' else 'RESIDUAL' end,provider_proof=p_provider_proof,resolved_at=clock_timestamp() where id=v.id;
  return case when p_target_absent then 'CONTAINED' else 'RESIDUAL' end;
end $$;
revoke all on function public.read_recipient_containment_queue_as_admin(text),public.resolve_recipient_containment(text,uuid,integer,boolean,jsonb) from public;
grant execute on function public.read_recipient_containment_queue_as_admin(text),public.resolve_recipient_containment(text,uuid,integer,boolean,jsonb) to service_role;
