create or replace function public.read_professional_review_queue(p_admin_token_hash text)
returns jsonb language plpgsql security definer set search_path=public,pg_temp as $$
begin
  if not exists(select 1 from public.admin_config_actor(p_admin_token_hash)) then
    return jsonb_build_object('outcome','FORBIDDEN');
  end if;

  return jsonb_build_object(
    'outcome','OK',
    'profiles',coalesce((
      select jsonb_agg(jsonb_build_object(
        'id',p.id,
        'name',p.display_name,
        'email',p.contact_email,
        'type',p.profile_type,
        'status',p.profile_status,
        'version',p.version,
        'organization',p.organization,
        'title',p.title,
        'bio',p.bio,
        'interests',p.interests,
        'evidenceUrl',p.evidence_url
      ) order by p.created_at desc)
      from public.professional_profiles p
      where p.profile_status in ('REQUESTED','REJECTED','ACTIVE','REVOKED')
    ),'[]'::jsonb)
  );
end $$;

revoke all on function public.read_professional_review_queue(text) from public;
grant execute on function public.read_professional_review_queue(text) to service_role;
