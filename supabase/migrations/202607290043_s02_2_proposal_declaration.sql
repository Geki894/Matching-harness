create table public.proposal_declarations (
  id uuid primary key default gen_random_uuid(),
  request_id uuid not null unique references public.matching_requests(id) on delete cascade,
  proposal_url text,
  declared_by_account_id uuid not null references public.accounts(id),
  acknowledged_at timestamptz not null default clock_timestamp(),
  created_at timestamptz not null default clock_timestamp()
);

alter table public.proposal_declarations enable row level security;
alter table public.proposal_declarations force row level security;
revoke all on public.proposal_declarations from anon, authenticated, service_role;

create or replace function public.dispatch_matching_invitation(
  p_token_hash text,
  p_suggestion_id uuid,
  p_idempotency_key text,
  p_proposal_acknowledged boolean default false
) returns jsonb language plpgsql security definer set search_path=public,pg_temp as $$
declare v_group uuid; v_account uuid; v_suggestion public.matching_suggestions%rowtype; v_request public.matching_requests%rowtype;
  v_id uuid; v_execution jsonb; v_execution_id uuid; v_result jsonb; v_declaration uuid; v_url text;
begin
 v_execution:=public.reserve_idempotency('matching-invitation:'||p_suggestion_id::text,p_idempotency_key);
 if v_execution->>'outcome'='REPLAY' then return coalesce(v_execution->'result',jsonb_build_object('outcome','INVITATION_INVALID')); end if;
 if v_execution->>'outcome'<>'EXECUTE' then return jsonb_build_object('outcome','INVITATION_INVALID'); end if;
 v_execution_id:=(v_execution->>'executionId')::uuid;
 v_group:=public.authorized_group_for_session(p_token_hash);
 select s.account_id into v_account from public.app_sessions s join public.authority_epochs e on e.account_id=s.account_id and e.epoch=s.authority_epoch where s.token_hash=p_token_hash and s.revoked_at is null and s.idle_expires_at>clock_timestamp() and s.absolute_expires_at>clock_timestamp();
 select * into v_suggestion from public.matching_suggestions where id=p_suggestion_id for update;
 select * into v_request from public.matching_requests where id=v_suggestion.request_id for update;
 if v_group is null or v_suggestion.id is null or v_request.group_id<>v_group or v_request.status<>'PENDING_SELECTION'
  or v_suggestion.relevance<>'RELEVANT' or v_suggestion.candidate_profile_id is null
  or exists(select 1 from public.candidate_cooldowns c where c.group_id=v_group and c.candidate_profile_id=v_suggestion.candidate_profile_id and c.expires_at>clock_timestamp()) then
   v_result:=jsonb_build_object('outcome','INVITATION_INVALID'); perform public.complete_idempotency(v_execution_id,v_result); return v_result;
 end if;
 if v_request.proposal_declaration_id is null then
   if not p_proposal_acknowledged then
     v_result:=jsonb_build_object('outcome','PROPOSAL_ACKNOWLEDGEMENT_REQUIRED'); perform public.complete_idempotency(v_execution_id,v_result); return v_result;
   end if;
   select proposal_url into v_url from public.projects where id=v_request.project_id;
   insert into public.proposal_declarations(request_id,proposal_url,declared_by_account_id) values(v_request.id,v_url,v_account) returning id into v_declaration;
   update public.matching_requests set proposal_declaration_id=v_declaration where id=v_request.id;
   update public.projects set proposal_frozen_at=clock_timestamp() where id=v_request.project_id and proposal_frozen_at is null;
 end if;
 select id into v_id from public.invitations where request_id=v_request.id and phase in ('PENDING_DELIVERY','OFFERED','COUNTERED');
 if v_id is not null then v_result:=jsonb_build_object('outcome','ACTIVE_INVITATION_EXISTS','invitationId',v_id); perform public.complete_idempotency(v_execution_id,v_result); return v_result; end if;
 insert into public.invitations(request_id,candidate_name,candidate_profile_id,phase,expires_at) values(v_request.id,v_suggestion.candidate_name,v_suggestion.candidate_profile_id,'PENDING_DELIVERY',null) returning id into v_id;
 update public.matching_suggestions set tried=true where id=v_suggestion.id;
 update public.matching_requests set status='OFFERED',version=version+1,updated_at=clock_timestamp() where id=v_request.id;
 perform public.append_invitation_phase(v_id,'PENDING_DELIVERY',null,'GROUP');
 perform public.enqueue_outbox_message('notification.invitation','invitation',v_id,gen_random_uuid(),p_idempotency_key||':delivery',jsonb_build_object('invitation_id',v_id));
 perform public.record_audit_event(v_account,null,'group','SERVER',null,p_idempotency_key,'invitation','DISPATCH','', 'SUCCESS',jsonb_build_object('invitation_id',v_id));
 v_result:=jsonb_build_object('outcome','PENDING_DELIVERY','invitationId',v_id); perform public.complete_idempotency(v_execution_id,v_result); return v_result;
end $$;

revoke all on function public.dispatch_matching_invitation(text,uuid,text,boolean) from public;
grant execute on function public.dispatch_matching_invitation(text,uuid,text,boolean) to service_role;
