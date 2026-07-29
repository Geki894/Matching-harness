create or replace function public.dispatch_matching_invitation(p_token_hash text,p_suggestion_id uuid,p_idempotency_key text)
returns jsonb language plpgsql security definer set search_path=public,pg_temp as $$
declare v_group uuid; v_suggestion public.matching_suggestions%rowtype; v_request public.matching_requests%rowtype;
  v_id uuid; v_execution jsonb; v_execution_id uuid; v_result jsonb;
begin
  v_execution:=public.reserve_idempotency('matching-invitation:'||p_suggestion_id::text,p_idempotency_key);
  if v_execution->>'outcome'='REPLAY' then return coalesce(v_execution->'result',jsonb_build_object('outcome','INVITATION_INVALID')); end if;
  if v_execution->>'outcome'<>'EXECUTE' then return jsonb_build_object('outcome','INVITATION_INVALID'); end if;
  v_execution_id:=(v_execution->>'executionId')::uuid;
  v_group:=public.authorized_group_for_session(p_token_hash);
  select * into v_suggestion from public.matching_suggestions where id=p_suggestion_id for update;
  select * into v_request from public.matching_requests where id=v_suggestion.request_id for update;
  if v_group is null or v_suggestion.id is null or v_request.group_id<>v_group or v_request.status<>'PENDING_SELECTION'
    or v_suggestion.relevance<>'RELEVANT' or v_suggestion.candidate_profile_id is null
    or exists(select 1 from public.candidate_cooldowns c where c.group_id=v_group and c.candidate_profile_id=v_suggestion.candidate_profile_id and c.expires_at>clock_timestamp()) then
    v_result:=jsonb_build_object('outcome','INVITATION_INVALID');
    perform public.complete_idempotency(v_execution_id,v_result); return v_result;
  end if;
  select id into v_id from public.invitations where request_id=v_request.id and phase in ('PENDING_DELIVERY','OFFERED','COUNTERED');
  if v_id is not null then
    v_result:=jsonb_build_object('outcome','ACTIVE_INVITATION_EXISTS','invitationId',v_id);
    perform public.complete_idempotency(v_execution_id,v_result); return v_result;
  end if;
  insert into public.invitations(request_id,candidate_name,candidate_profile_id,phase,expires_at)
  values(v_request.id,v_suggestion.candidate_name,v_suggestion.candidate_profile_id,'PENDING_DELIVERY',null) returning id into v_id;
  update public.matching_suggestions set tried=true where id=v_suggestion.id;
  update public.matching_requests set status='OFFERED',version=version+1,updated_at=clock_timestamp() where id=v_request.id;
  perform public.append_invitation_phase(v_id,'PENDING_DELIVERY',null,'GROUP');
  perform public.enqueue_outbox_message('notification.invitation','invitation',v_id,gen_random_uuid(),p_idempotency_key||':delivery',jsonb_build_object('invitation_id',v_id));
  perform public.record_audit_event(null,null,'group','SERVER',null,p_idempotency_key,'invitation','DISPATCH','', 'SUCCESS',jsonb_build_object('invitation_id',v_id));
  v_result:=jsonb_build_object('outcome','PENDING_DELIVERY','invitationId',v_id);
  perform public.complete_idempotency(v_execution_id,v_result); return v_result;
end $$;

revoke all on function public.dispatch_matching_invitation(text,uuid,text) from public;
grant execute on function public.dispatch_matching_invitation(text,uuid,text) to service_role;
