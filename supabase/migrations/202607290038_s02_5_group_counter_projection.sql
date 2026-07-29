create or replace function public.read_group_counter_invitations(p_token_hash text)
returns jsonb language plpgsql security definer set search_path=public,pg_temp as $$
declare v_group uuid;
begin
  v_group:=public.authorized_group_for_session(p_token_hash);
  if v_group is null then return jsonb_build_object('outcome','FORBIDDEN'); end if;
  return jsonb_build_object('outcome','OK','invitations',coalesce((
    select jsonb_agg(jsonb_build_object('id',i.id,'phaseVersion',i.phase_version,'projectTitle',p.title,'candidateName',i.candidate_name,'selectedSlot',i.selected_slot,'mode',i.mode,'deadlineAt',i.expires_at) order by i.expires_at)
    from public.invitations i join public.matching_requests mr on mr.id=i.request_id join public.projects p on p.id=mr.project_id
    where mr.group_id=v_group and i.phase='COUNTERED' and i.expires_at>clock_timestamp()
  ),'[]'::jsonb));
end $$;
revoke all on function public.read_group_counter_invitations(text) from public;
grant execute on function public.read_group_counter_invitations(text) to service_role;
