create or replace function public.review_professional_profile(
  p_admin_token_hash text,
  p_profile_id uuid,
  p_expected_version integer,
  p_decision text,
  p_reason text
)
returns text language plpgsql security definer set search_path=public,pg_temp as $$
declare v_actor record; v_profile public.professional_profiles%rowtype;
begin
  select * into v_actor from public.fresh_admin_actor(p_admin_token_hash);
  if v_actor.account_id is null then return 'ADMIN_STEP_UP_REQUIRED'; end if;
  select * into v_profile from public.professional_profiles where id=p_profile_id for update;
  if v_profile.id is null or v_profile.version<>p_expected_version or v_profile.profile_status<>'REQUESTED'
    or p_decision not in ('APPROVE','REJECT') or length(trim(p_reason))=0 then return 'STALE_OR_INVALID'; end if;
  if v_profile.account_id=v_actor.account_id then return 'SELF_REVIEW_FORBIDDEN'; end if;
  update public.professional_profiles
  set profile_status=case when p_decision='APPROVE' then 'ACTIVE' else 'REJECTED' end,
      active=(p_decision='APPROVE'),accepting_requests=(p_decision='APPROVE'),version=version+1
  where id=v_profile.id;
  if p_decision='APPROVE' then
    insert into public.role_assignments(account_id,role,context_key)
    values(v_profile.account_id,v_profile.profile_type,'profile:'||v_profile.id)
    on conflict(account_id,role,context_key) do update set active=true;
  end if;
  insert into public.professional_review_decisions(profile_id,decided_by,decision,reason)
  values(v_profile.id,v_actor.account_id,p_decision,trim(p_reason));
  perform public.bump_authority_epoch(v_profile.account_id);
  perform public.record_audit_event(v_actor.account_id,v_profile.account_id,v_actor.context_key,'SERVER',null,null,'professional-profile','REVIEW',p_decision,'SUCCESS',jsonb_build_object('profile_id',v_profile.id,'version',v_profile.version));
  return case when p_decision='APPROVE' then 'ACTIVE' else 'REJECTED' end;
end $$;

revoke all on function public.review_professional_profile(text,uuid,integer,text,text) from public;
grant execute on function public.review_professional_profile(text,uuid,integer,text,text) to service_role;
