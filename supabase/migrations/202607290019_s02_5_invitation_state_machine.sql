alter table public.invitations drop constraint invitations_phase_check;
alter table public.invitations add constraint invitations_phase_check check (phase in ('PENDING_DELIVERY','OFFERED','COUNTERED','ACCEPTED','REJECTED','EXPIRED','CANCELLED','PROPOSAL_UNAVAILABLE'));
alter table public.invitations add column candidate_profile_id uuid references public.professional_profiles(id);
alter table public.invitations add column phase_version integer not null default 1;
alter table public.invitations add column rejection_reason text;
create unique index invitations_one_active_v2 on public.invitations(request_id) where phase in ('PENDING_DELIVERY','OFFERED','COUNTERED');

create or replace function public.dispatch_matching_invitation(p_token_hash text,p_suggestion_id uuid,p_idempotency_key text)
returns jsonb language plpgsql security definer set search_path=public,pg_temp as $$
declare v_group uuid; v_suggestion public.matching_suggestions%rowtype; v_request public.matching_requests%rowtype; v_id uuid;
begin
 v_group:=public.authorized_group_for_session(p_token_hash); select * into v_suggestion from public.matching_suggestions where id=p_suggestion_id for update; select * into v_request from public.matching_requests where id=v_suggestion.request_id for update;
 if v_group is null or v_suggestion.id is null or v_request.group_id<>v_group or v_request.status<>'PENDING_SELECTION' or v_suggestion.relevance<>'RELEVANT' or v_suggestion.candidate_profile_id is null then return jsonb_build_object('outcome','INVITATION_INVALID'); end if;
 select id into v_id from public.invitations where request_id=v_request.id and phase in ('PENDING_DELIVERY','OFFERED','COUNTERED');
 if v_id is not null then return jsonb_build_object('outcome','ACTIVE_INVITATION_EXISTS','invitationId',v_id); end if;
 insert into public.invitations(request_id,candidate_name,candidate_profile_id,phase,expires_at) values(v_request.id,v_suggestion.candidate_name,v_suggestion.candidate_profile_id,'OFFERED',clock_timestamp()+interval '36 hours') returning id into v_id;
 update public.matching_requests set status='OFFERED',version=version+1,updated_at=clock_timestamp() where id=v_request.id;
 perform public.enqueue_outbox_message('notification.invitation','invitation',v_id,gen_random_uuid(),p_idempotency_key,jsonb_build_object('invitation_id',v_id));
 perform public.record_audit_event(null,null,'group','SERVER',null,p_idempotency_key,'invitation','DISPATCH','', 'SUCCESS',jsonb_build_object('invitation_id',v_id));
 return jsonb_build_object('outcome','OFFERED','invitationId',v_id);
end $$;

create or replace function public.respond_to_profile_invitation(p_token_hash text,p_invitation_id uuid,p_action text,p_slot text default null,p_mode text default null,p_reason text default null)
returns text language plpgsql security definer set search_path=public,pg_temp as $$
declare v public.invitations%rowtype; v_account uuid; v_profile uuid;
begin
 select s.account_id into v_account from public.app_sessions s join public.authority_epochs e on e.account_id=s.account_id and e.epoch=s.authority_epoch where s.token_hash=p_token_hash and s.revoked_at is null and s.idle_expires_at>clock_timestamp() and s.absolute_expires_at>clock_timestamp();
 select id into v_profile from public.professional_profiles where account_id=v_account and active and accepting_requests;
 select * into v from public.invitations where id=p_invitation_id for update;
 if v.id is null or v.candidate_profile_id<>v_profile or v.phase not in ('OFFERED','COUNTERED') or clock_timestamp()>=v.expires_at then return 'INVITATION_UNAVAILABLE'; end if;
 if p_action='REJECT' and length(trim(coalesce(p_reason,'')))>0 then update public.invitations set phase='REJECTED',rejection_reason=left(trim(p_reason),500),phase_version=phase_version+1 where id=v.id; return 'REJECTED'; end if;
 if p_action='COUNTER' and p_slot is not null and p_mode in ('TRUC_TIEP','TRUC_TUYEN') then update public.invitations set phase='COUNTERED',selected_slot=p_slot,mode=p_mode,expires_at=clock_timestamp()+interval '12 hours',phase_version=phase_version+1 where id=v.id; return 'COUNTERED'; end if;
 if p_action='ACCEPT' and p_slot is not null and p_mode in ('TRUC_TIEP','TRUC_TUYEN') then update public.invitations set phase='ACCEPTED',selected_slot=p_slot,mode=p_mode,phase_version=phase_version+1 where id=v.id; return 'ACCEPTED'; end if;
 return 'SLOT_OR_MODE_INVALID';
end $$;
revoke all on function public.dispatch_matching_invitation(text,uuid,text),public.respond_to_profile_invitation(text,uuid,text,text,text,text) from public;
grant execute on function public.dispatch_matching_invitation(text,uuid,text),public.respond_to_profile_invitation(text,uuid,text,text,text,text) to service_role;
