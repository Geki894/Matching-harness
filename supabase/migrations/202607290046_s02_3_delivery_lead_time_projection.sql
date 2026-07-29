create or replace function public.read_profile_invitations_for_session(p_token_hash text)
returns jsonb language plpgsql security definer set search_path=public,pg_temp as $$
declare v_account uuid; v_profile uuid;
begin
 select s.account_id into v_account from public.app_sessions s join public.authority_epochs e on e.account_id=s.account_id and e.epoch=s.authority_epoch where s.token_hash=p_token_hash and s.revoked_at is null and s.idle_expires_at>clock_timestamp() and s.absolute_expires_at>clock_timestamp();
 select id into v_profile from public.professional_profiles where account_id=v_account and active and accepting_requests;
 if v_profile is null then return jsonb_build_object('outcome','FORBIDDEN'); end if;
 return jsonb_build_object('outcome','OK','invitations',coalesce((
  select jsonb_agg(jsonb_build_object(
   'id',i.id,'phase',i.phase,'phaseVersion',i.phase_version,'deadlineAt',i.expires_at,
   'projectTitle',p.title,'description',p.description,'proposalUrl',p.proposal_url,
   'modes',p.supported_modes,'offeredSlots',coalesce((
    select jsonb_agg(jsonb_build_object('value',si.slot_version_id::text||'|'||si.occurrence_starts_at::text,'startsAt',si.occurrence_starts_at,'endsAt',si.occurrence_ends_at,'modes',sv.supported_modes) order by si.occurrence_starts_at)
    from public.slot_selection_sets ss join public.slot_selection_items si on si.selection_set_id=ss.id join public.slot_versions sv on sv.id=si.slot_version_id
    where ss.request_id=i.request_id and ss.state='FROZEN'
      and si.occurrence_starts_at >= coalesce(i.delivered_at,clock_timestamp()) + interval '48 hours'
   ),'[]'::jsonb)
  ) order by i.created_at desc)
  from public.invitations i join public.matching_requests mr on mr.id=i.request_id join public.projects p on p.id=mr.project_id
  where i.candidate_profile_id=v_profile and i.phase in ('OFFERED','COUNTERED')
 ),'[]'::jsonb));
end $$;

revoke all on function public.read_profile_invitations_for_session(text) from public;
grant execute on function public.read_profile_invitations_for_session(text) to service_role;
