create or replace function public.bootstrap_initial_owner_invitation(
  p_email text,
  p_token_hash text
) returns text language plpgsql security definer set search_path=public, pg_temp as $$
declare
  v_state public.trust_root_state%rowtype;
  v_account_id uuid;
begin
  if lower(trim(p_email)) !~ '^\S+@\S+\.\S+$' or p_token_hash !~ '^[a-f0-9]{64}$' then
    return 'INVALID_BOOTSTRAP';
  end if;
  perform pg_advisory_xact_lock(hashtextextended('mentor-booking-trust-root', 6));
  select * into v_state from public.trust_root_state where id = true for update;
  if v_state.owner_account_id is not null then return 'BOOTSTRAP_CONSUMED'; end if;
  insert into public.accounts(auth_user_id, email)
  values (gen_random_uuid(), lower(trim(p_email)))
  on conflict(email) do update set email = excluded.email
  returning id into v_account_id;
  insert into public.authority_epochs(account_id) values(v_account_id)
  on conflict(account_id) do nothing;
  update public.trust_root_state
  set owner_account_id = v_account_id, bootstrapped_at = clock_timestamp(), version = version + 1
  where id = true;
  insert into public.role_assignments(account_id, role, context_key)
  values(v_account_id, 'QUAN_TRI', 'owner')
  on conflict(account_id, role, context_key) do update set active = true;
  insert into public.privileged_invitations(email, target_role, token_hash, expires_at)
  values(lower(trim(p_email)), 'QUAN_TRI', p_token_hash, clock_timestamp() + interval '24 hours');
  perform public.record_audit_event(
    v_account_id, null, 'owner', 'BOOTSTRAP', null, null,
    'trust-root', 'BOOTSTRAP_OWNER_INVITATION', '', 'SUCCESS', '{}'
  );
  return 'BOOTSTRAPPED_INVITATION';
end $$;

revoke all on function public.bootstrap_initial_owner_invitation(text, text) from public;
grant execute on function public.bootstrap_initial_owner_invitation(text, text) to service_role;
