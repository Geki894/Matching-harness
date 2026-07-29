create or replace function public.read_matching_invitation_delivery_target(p_invitation_id uuid)
returns jsonb
language plpgsql security definer set search_path=public, pg_temp as $$
declare v public.invitations%rowtype; v_email text;
begin
  select * into v from public.invitations where id=p_invitation_id;
  if v.id is null then return jsonb_build_object('outcome','NOT_FOUND'); end if;
  select a.email into v_email
  from public.professional_profiles p join public.accounts a on a.id=p.account_id
  where p.id=v.candidate_profile_id;
  if v.phase<>'PENDING_DELIVERY' or v_email is null then return jsonb_build_object('outcome','NOT_PENDING'); end if;
  return jsonb_build_object('outcome','PENDING_DELIVERY','email',v_email,'candidateName',v.candidate_name);
end $$;
revoke all on function public.read_matching_invitation_delivery_target(uuid) from public;
grant execute on function public.read_matching_invitation_delivery_target(uuid) to service_role;
