create or replace function public.read_meeting_delivery_ledger(p_token_hash text)
returns jsonb language plpgsql security definer set search_path=public,pg_temp as $$
declare v_account uuid; v_role text; v_profile uuid;
begin
  select s.account_id,r.role into v_account,v_role from public.app_sessions s join public.authority_epochs e on e.account_id=s.account_id and e.epoch=s.authority_epoch join public.role_assignments r on r.id=s.role_assignment_id and r.active where s.token_hash=p_token_hash and s.revoked_at is null and s.idle_expires_at>clock_timestamp() and s.absolute_expires_at>clock_timestamp();
  if v_account is null then return jsonb_build_object('outcome','FORBIDDEN'); end if;
  select id into v_profile from public.professional_profiles where account_id=v_account and active;
  return jsonb_build_object('outcome','OK','entries',coalesce((select jsonb_agg(jsonb_build_object('meetingId',l.meeting_id,'recipientEmail',l.recipient_email,'channel',l.channel,'projection',l.projection_kind,'status',l.status,'lastError',l.last_error) order by l.updated_at desc) from public.recipient_delivery_ledger l join public.meetings m on m.id=l.meeting_id join public.invitations i on i.id=m.invitation_id join public.matching_requests mr on mr.id=i.request_id where (v_role='GROUP_LEADER' and exists(select 1 from public.groups g where g.id=mr.group_id and g.leader_account_id=v_account and g.active)) or (v_role in ('MENTOR','INVESTOR') and i.candidate_profile_id=v_profile)),'[]'::jsonb));
end $$;
revoke all on function public.read_meeting_delivery_ledger(text) from public;
grant execute on function public.read_meeting_delivery_ledger(text) to service_role;
