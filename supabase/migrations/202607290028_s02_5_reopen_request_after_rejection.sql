create or replace function public.respond_to_profile_invitation(p_token_hash text,p_invitation_id uuid,p_action text,p_slot text default null,p_mode text default null,p_reason text default null)
returns text language plpgsql security definer set search_path=public,pg_temp as $$
declare v public.invitations%rowtype; v_account uuid; v_profile uuid;
begin
 select s.account_id into v_account from public.app_sessions s join public.authority_epochs e on e.account_id=s.account_id and e.epoch=s.authority_epoch where s.token_hash=p_token_hash and s.revoked_at is null and s.idle_expires_at>clock_timestamp() and s.absolute_expires_at>clock_timestamp();
 select id into v_profile from public.professional_profiles where account_id=v_account and active and accepting_requests;
 select * into v from public.invitations where id=p_invitation_id for update;
 if v.id is null or v.candidate_profile_id is distinct from v_profile or v.phase not in ('OFFERED','COUNTERED') or clock_timestamp()>=v.expires_at then return 'INVITATION_UNAVAILABLE'; end if;
 if p_action='REJECT' and length(trim(coalesce(p_reason,'')))>0 then
   update public.invitations set phase='REJECTED',rejection_reason=left(trim(p_reason),500),phase_version=phase_version+1 where id=v.id;
   update public.matching_requests set status='PENDING_SELECTION',version=version+1,updated_at=clock_timestamp() where id=v.request_id and status='OFFERED';
   return 'REJECTED';
 end if;
 if p_action='COUNTER' and p_slot is not null and p_mode in ('TRUC_TIEP','TRUC_TUYEN') then update public.invitations set phase='COUNTERED',selected_slot=p_slot,mode=p_mode,expires_at=clock_timestamp()+interval '12 hours',phase_version=phase_version+1 where id=v.id; return 'COUNTERED'; end if;
 if p_action='ACCEPT' and p_slot is not null and p_mode in ('TRUC_TIEP','TRUC_TUYEN') then update public.invitations set phase='ACCEPTED',selected_slot=p_slot,mode=p_mode,phase_version=phase_version+1 where id=v.id; return 'ACCEPTED'; end if;
 return 'SLOT_OR_MODE_INVALID';
end $$;

revoke all on function public.respond_to_profile_invitation(text,uuid,text,text,text,text) from public;
grant execute on function public.respond_to_profile_invitation(text,uuid,text,text,text,text) to service_role;
