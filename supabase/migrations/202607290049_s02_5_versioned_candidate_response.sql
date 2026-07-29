create or replace function public.respond_to_profile_invitation(
  p_token_hash text,
  p_invitation_id uuid,
  p_action text,
  p_slot text,
  p_mode text,
  p_reason text,
  p_expected_phase_version integer,
  p_idempotency_key text
) returns text language plpgsql security definer set search_path=public,pg_temp as $$
declare v_execution jsonb; v_execution_id uuid; v_result text; v public.invitations%rowtype;
begin
 if p_expected_phase_version is null or coalesce(trim(p_idempotency_key),'')='' then return 'INVITATION_UNAVAILABLE'; end if;
 v_execution:=public.reserve_idempotency('candidate-response:'||p_invitation_id::text,p_idempotency_key);
 if v_execution->>'outcome'='REPLAY' then return coalesce(v_execution->'result'->>'outcome','INVITATION_UNAVAILABLE'); end if;
 if v_execution->>'outcome'<>'EXECUTE' then return 'INVITATION_UNAVAILABLE'; end if;
 v_execution_id:=(v_execution->>'executionId')::uuid;
 select * into v from public.invitations where id=p_invitation_id for update;
 if v.id is null or v.phase_version<>p_expected_phase_version then
   v_result:='INVITATION_UNAVAILABLE';
 else
   v_result:=public.respond_to_profile_invitation(p_token_hash,p_invitation_id,p_action,p_slot,p_mode,p_reason);
 end if;
 perform public.complete_idempotency(v_execution_id,jsonb_build_object('outcome',v_result));
 return v_result;
end $$;

revoke all on function public.respond_to_profile_invitation(text,uuid,text,text,text,text,integer,text) from public;
grant execute on function public.respond_to_profile_invitation(text,uuid,text,text,text,text,integer,text) to service_role;
