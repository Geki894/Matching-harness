create or replace function public.read_professional_draft_from_proof(
  p_proof_id uuid,
  p_proof_hash text
)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_proof public.verified_login_proofs%rowtype;
  v_profile public.professional_profiles%rowtype;
begin
  select * into v_proof
  from public.verified_login_proofs
  where id = p_proof_id
    and proof_hash = p_proof_hash
    and purpose = 'ORDINARY_LOGIN'
    and consumed_at is null
    and expires_at > clock_timestamp();

  if v_proof.id is null then
    return jsonb_build_object('outcome', 'FORBIDDEN');
  end if;

  select p.* into v_profile
  from public.professional_profiles p
  where p.contact_email = v_proof.email
    and p.profile_status = 'PROFILE_COMPLETION_PENDING'
  order by p.created_at desc
  limit 1;

  if v_profile.id is null then
    return jsonb_build_object('outcome', 'NO_DRAFT');
  end if;

  return jsonb_build_object(
    'outcome', 'DRAFT',
    'profileId', v_profile.id,
    'profileType', v_profile.profile_type,
    'version', v_profile.version
  );
end
$$;

revoke all on function public.read_professional_draft_from_proof(uuid, text) from public;
grant execute on function public.read_professional_draft_from_proof(uuid, text) to service_role;
