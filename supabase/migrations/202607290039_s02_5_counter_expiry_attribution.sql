create or replace function public.expire_invitation(p_invitation_id uuid)
returns text language plpgsql security definer set search_path=public,pg_temp as $$
declare v public.invitations%rowtype; v_group uuid;
begin
  select * into v from public.invitations where id=p_invitation_id for update;
  if v.id is null or v.phase not in ('OFFERED','COUNTERED') or clock_timestamp()<v.expires_at then return 'NOT_DUE'; end if;
  select group_id into v_group from public.matching_requests where id=v.request_id;
  update public.invitations set phase='EXPIRED',phase_version=phase_version+1,
    rejection_reason=case when v.phase='COUNTERED' then 'GROUP_COUNTER_RESPONSE_TIMEOUT' else rejection_reason end where id=v.id;
  update public.matching_requests set status='PENDING_SELECTION',version=version+1,updated_at=clock_timestamp() where id=v.request_id and status='OFFERED';
  if v.phase='OFFERED' then
    insert into public.candidate_cooldowns(group_id,candidate_profile_id,reason,expires_at)
    values(v_group,v.candidate_profile_id,'INVITATION_EXPIRED',clock_timestamp()+interval '7 days')
    on conflict(group_id,candidate_profile_id) do update set reason=excluded.reason,expires_at=excluded.expires_at;
  elsif v.phase='COUNTERED' then
    insert into public.candidate_cooldowns(group_id,candidate_profile_id,reason,expires_at)
    values(v_group,v.candidate_profile_id,'GROUP_COUNTER_RESPONSE_TIMEOUT',clock_timestamp()+interval '7 days')
    on conflict(group_id,candidate_profile_id) do update set reason=excluded.reason,expires_at=excluded.expires_at;
  end if;
  perform public.append_invitation_phase(v.id,'EXPIRED',null,'SYSTEM');
  return 'EXPIRED';
end $$;
