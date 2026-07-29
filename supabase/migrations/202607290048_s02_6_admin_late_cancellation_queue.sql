create or replace function public.read_late_cancellation_queue_as_admin(p_admin_token_hash text)
returns jsonb language plpgsql security definer set search_path=public,pg_temp as $$
declare v_admin uuid;
begin
 select s.account_id into v_admin from public.app_sessions s join public.authority_epochs e on e.account_id=s.account_id and e.epoch=s.authority_epoch
 where s.token_hash=p_admin_token_hash and s.revoked_at is null and s.idle_expires_at>clock_timestamp() and s.absolute_expires_at>clock_timestamp();
 if not exists(select 1 from public.role_assignments where account_id=v_admin and role='QUAN_TRI' and active) then return jsonb_build_object('outcome','FORBIDDEN'); end if;
 return jsonb_build_object('outcome','OK','requests',coalesce((
  select jsonb_agg(jsonb_build_object(
   'id',l.id,'meetingId',m.id,'projectTitle',p.title,'requestedBy',l.requested_by,
   'reason',l.reason,'startsAt',m.starts_at,'createdAt',l.created_at
  ) order by m.starts_at,l.created_at)
  from public.late_cancellation_requests l
  join public.meetings m on m.id=l.meeting_id
  join public.invitations i on i.id=m.invitation_id
  join public.matching_requests mr on mr.id=i.request_id
  join public.projects p on p.id=mr.project_id
  where l.status='PENDING' and m.status='CONFIRMED' and m.starts_at>clock_timestamp()
 ),'[]'::jsonb));
end $$;

revoke all on function public.read_late_cancellation_queue_as_admin(text) from public;
grant execute on function public.read_late_cancellation_queue_as_admin(text) to service_role;
