-- Let an active Mentor/Investor inspect and maintain the professional data
-- that is used by matching.  The active session always determines the
-- profile: callers cannot select or edit another professional's profile.
create or replace function public.read_own_professional_profile(p_token_hash text)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_session public.app_sessions%rowtype;
  v_role public.role_assignments%rowtype;
  v_profile public.professional_profiles%rowtype;
begin
  select s.* into v_session
  from public.app_sessions s
  join public.authority_epochs e
    on e.account_id = s.account_id and e.epoch = s.authority_epoch
  where s.token_hash = p_token_hash
    and s.revoked_at is null
    and s.idle_expires_at > clock_timestamp()
    and s.absolute_expires_at > clock_timestamp();

  select * into v_role
  from public.role_assignments
  where id = v_session.role_assignment_id
    and account_id = v_session.account_id
    and active;

  if v_session.id is null or v_role.role not in ('MENTOR', 'INVESTOR') then
    return jsonb_build_object('outcome', 'FORBIDDEN');
  end if;

  select * into v_profile
  from public.professional_profiles
  where account_id = v_session.account_id
    and profile_type = v_role.role;

  if v_profile.id is null then
    return jsonb_build_object('outcome', 'FORBIDDEN');
  end if;

  return jsonb_build_object(
    'outcome', 'OK',
    'profile', jsonb_build_object(
      'id', v_profile.id,
      'type', v_profile.profile_type,
      'displayName', v_profile.display_name,
      'organization', coalesce(v_profile.organization, ''),
      'title', coalesce(v_profile.title, ''),
      'bio', v_profile.bio,
      'interests', v_profile.interests,
      'status', v_profile.profile_status,
      'acceptingRequests', v_profile.accepting_requests,
      'version', v_profile.version,
      'taxonomyCodes', coalesce((
        select jsonb_agg(pt.taxonomy_code order by pt.taxonomy_code)
        from public.profile_taxonomy pt
        where pt.profile_id = v_profile.id
      ), '[]'::jsonb)
    ),
    'taxonomy', coalesce((
      select jsonb_agg(jsonb_build_object(
        'code', t.code,
        'label', t.label_vi,
        'kind', t.kind
      ) order by t.kind, t.label_vi)
      from public.taxonomy_nodes t
      where t.active
    ), '[]'::jsonb)
  );
end
$$;

create or replace function public.update_own_professional_profile(
  p_token_hash text,
  p_expected_version integer,
  p_display_name text,
  p_organization text,
  p_title text,
  p_bio text,
  p_interests text,
  p_taxonomy_codes text[]
)
returns text
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_session public.app_sessions%rowtype;
  v_role public.role_assignments%rowtype;
  v_profile public.professional_profiles%rowtype;
  v_codes text[] := array(
    select distinct upper(trim(code))
    from unnest(coalesce(p_taxonomy_codes, array[]::text[])) as code
    where trim(code) <> ''
  );
begin
  select s.* into v_session
  from public.app_sessions s
  join public.authority_epochs e
    on e.account_id = s.account_id and e.epoch = s.authority_epoch
  where s.token_hash = p_token_hash
    and s.revoked_at is null
    and s.idle_expires_at > clock_timestamp()
    and s.absolute_expires_at > clock_timestamp();

  select * into v_role
  from public.role_assignments
  where id = v_session.role_assignment_id
    and account_id = v_session.account_id
    and active;

  select * into v_profile
  from public.professional_profiles
  where account_id = v_session.account_id
    and profile_type = v_role.role
  for update;

  if v_session.id is null
    or v_role.role not in ('MENTOR', 'INVESTOR')
    or v_profile.id is null
    or v_profile.profile_status <> 'ACTIVE'
    or v_profile.version <> p_expected_version
    or length(trim(p_display_name)) not between 2 and 120
    or length(trim(p_bio)) not between 20 and 2000
    or length(trim(p_interests)) not between 2 and 500
    or cardinality(v_codes) not between 1 and 8
    or (select count(*) from public.taxonomy_nodes where active and code = any(v_codes)) <> cardinality(v_codes)
  then
    return 'STALE_OR_INVALID';
  end if;

  update public.professional_profiles
  set display_name = trim(p_display_name),
      organization = nullif(trim(p_organization), ''),
      title = nullif(trim(p_title), ''),
      bio = trim(p_bio),
      interests = trim(p_interests),
      version = version + 1
  where id = v_profile.id;

  delete from public.profile_taxonomy where profile_id = v_profile.id;
  insert into public.profile_taxonomy(profile_id, taxonomy_code)
  select v_profile.id, code from unnest(v_codes) as code;

  perform public.record_audit_event(
    v_session.account_id, v_session.account_id, v_role.context_key,
    'SERVER', null, null, 'professional-profile', 'UPDATE_SELF', '',
    'SUCCESS', jsonb_build_object('profile_id', v_profile.id, 'taxonomy_codes', v_codes)
  );
  return 'UPDATED';
end
$$;

revoke all on function public.read_own_professional_profile(text) from public;
revoke all on function public.update_own_professional_profile(text, integer, text, text, text, text, text, text[]) from public;
grant execute on function public.read_own_professional_profile(text) to service_role;
grant execute on function public.update_own_professional_profile(text, integer, text, text, text, text, text, text[]) to service_role;
