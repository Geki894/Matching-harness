create or replace function public.claim_person_invitation(
  p_proof_id uuid,
  p_proof_hash text,
  p_token_hash text
)
returns text language plpgsql security definer set search_path=public,pg_temp as $$
declare v_proof public.verified_login_proofs%rowtype; v_invitation public.person_invitations%rowtype;
begin
  select * into v_proof from public.verified_login_proofs where id=p_proof_id for update;
  select * into v_invitation from public.person_invitations where token_hash=p_token_hash for update;
  if v_proof.id is null or v_proof.consumed_at is not null or v_proof.expires_at<=clock_timestamp() or v_proof.proof_hash<>p_proof_hash or v_invitation.id is null or v_invitation.status<>'PENDING' or v_invitation.expires_at<=clock_timestamp() or v_invitation.email<>lower(v_proof.email) then return 'FORBIDDEN'; end if;
  update public.person_invitations set status='CLAIMED',claimed_at=clock_timestamp() where id=v_invitation.id;
  return 'CLAIMED_NO_AUTHORITY';
end $$;

revoke all on function public.claim_person_invitation(uuid,text,text) from public;
grant execute on function public.claim_person_invitation(uuid,text,text) to service_role;

create or replace function public.create_professional_draft_from_proof(
  p_proof_id uuid,
  p_proof_hash text,
  p_profile_type text
)
returns jsonb language plpgsql security definer set search_path=public,pg_temp as $$
declare
  v_proof public.verified_login_proofs%rowtype;
  v_account public.accounts%rowtype;
  v_profile uuid;
begin
  select * into v_proof from public.verified_login_proofs where id=p_proof_id for update;
  if v_proof.id is null
    or v_proof.consumed_at is not null
    or v_proof.expires_at<=clock_timestamp()
    or v_proof.proof_hash<>p_proof_hash
    or p_profile_type not in ('MENTOR','NHA_DAU_TU') then
    return jsonb_build_object('outcome','FORBIDDEN');
  end if;
  select * into v_account from public.accounts where email=v_proof.email;
  if v_account.id is null then
    insert into public.accounts(auth_user_id,email) values(gen_random_uuid(),v_proof.email) returning * into v_account;
    insert into public.authority_epochs(account_id) values(v_account.id);
  end if;
  insert into public.professional_profiles(account_id,profile_type,display_name,contact_email,bio,active,accepting_requests,profile_status)
  values(v_account.id,p_profile_type,'',v_proof.email,'',false,false,'PROFILE_COMPLETION_PENDING')
  on conflict(account_id,profile_type) do update set version=public.professional_profiles.version
  returning id into v_profile;
  -- The same short-lived proof may finish this one profile. Submission consumes it.
  perform public.record_audit_event(v_account.id,null,null,'OTP',null,null,'professional-profile','CREATE_DRAFT','', 'SUCCESS',jsonb_build_object('profile_id',v_profile,'type',p_profile_type));
  return jsonb_build_object('outcome','DRAFT_CREATED','profileId',v_profile);
end $$;

revoke all on function public.create_professional_draft_from_proof(uuid,text,text) from public;
grant execute on function public.create_professional_draft_from_proof(uuid,text,text) to service_role;
