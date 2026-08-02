-- Issue a fixed-role ADMIN invitation using the currently authenticated Admin session.
-- The caller never needs to receive or submit an account UUID from the browser.
create or replace function public.issue_admin_invitation_from_session(
  p_token_hash text,
  p_email text,
  p_invitation_token_hash text
)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_session public.app_sessions%rowtype;
  v_role public.role_assignments%rowtype;
  v_invitation_id uuid;
begin
  select s.* into v_session
  from public.app_sessions s
  join public.authority_epochs e on e.account_id=s.account_id and e.epoch=s.authority_epoch
  where s.token_hash=p_token_hash and s.revoked_at is null
    and s.idle_expires_at>clock_timestamp() and s.absolute_expires_at>clock_timestamp()
  for update;

  select * into v_role from public.role_assignments
  where id=v_session.role_assignment_id and account_id=v_session.account_id
    and active and role='ADMIN';

  if v_session.id is null or v_role.id is null
     or lower(trim(p_email)) !~ '^[^@[:space:]]+@[^@[:space:]]+[.][^@[:space:]]+$'
     or p_invitation_token_hash !~ '^[a-f0-9]{64}$' then
    return jsonb_build_object('outcome','FORBIDDEN');
  end if;

  update public.privileged_invitations
  set cancelled_at=clock_timestamp()
  where email=lower(trim(p_email)) and consumed_at is null and cancelled_at is null;

  insert into public.privileged_invitations(email,target_role,token_hash,expires_at)
  values(lower(trim(p_email)),'ADMIN',p_invitation_token_hash,clock_timestamp()+interval '24 hours')
  returning id into v_invitation_id;

  perform public.record_audit_event(v_session.account_id,null,'admin','ADMIN_INVITATION',null,null,'admin-activation','ISSUE_ADMIN_INVITATION','', 'SUCCESS',jsonb_build_object('email',lower(trim(p_email))));
  return jsonb_build_object('outcome','PENDING','invitationId',v_invitation_id);
end
$$;

revoke all on function public.issue_admin_invitation_from_session(text,text,text) from public;
grant execute on function public.issue_admin_invitation_from_session(text,text,text) to service_role;
