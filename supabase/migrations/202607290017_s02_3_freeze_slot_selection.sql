create or replace function public.freeze_slot_selection_set(p_token_hash text,p_set_id uuid,p_expected_version integer,p_expected_hash text)
returns text language plpgsql security definer set search_path=public,pg_temp as $$
declare v_group uuid; v public.slot_selection_sets%rowtype;
begin
 v_group:=public.authorized_group_for_session(p_token_hash);
 select * into v from public.slot_selection_sets where id=p_set_id for update;
 if v_group is null or v.id is null or v.group_id<>v_group or v.state<>'MUTABLE' or v.version<>p_expected_version or v.content_hash<>p_expected_hash
   or clock_timestamp()>=v.idle_expires_at or clock_timestamp()>=v.absolute_expires_at
   or not exists(select 1 from public.slot_selection_items where selection_set_id=v.id) then return 'FREEZE_STALE_OR_INVALID'; end if;
 update public.slot_selection_sets set state='FROZEN',updated_at=clock_timestamp() where id=v.id;
 update public.matching_requests set selected_slots=(select jsonb_agg(slot_version_id order by slot_version_id) from public.slot_selection_items where selection_set_id=v.id),status='PENDING_SELECTION',version=version+1,updated_at=clock_timestamp() where id=v.request_id and status='DRAFT';
 if not found then return 'FREEZE_STALE_OR_INVALID'; end if;
 perform public.record_audit_event(null,null,'group','SERVER',null,null,'matching-request','FREEZE_SLOTS','', 'SUCCESS',jsonb_build_object('selection_set_id',v.id));
 return 'FROZEN';
end $$;
revoke all on function public.freeze_slot_selection_set(text,uuid,integer,text) from public;
grant execute on function public.freeze_slot_selection_set(text,uuid,integer,text) to service_role;
