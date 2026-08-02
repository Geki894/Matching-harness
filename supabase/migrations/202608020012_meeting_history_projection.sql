create or replace function public.read_meeting_history_for_session(p_token_hash text)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_group uuid;
  v_account uuid;
  v_profile uuid;
begin
  v_group := public.authorized_group_for_session(p_token_hash);
  select s.account_id into v_account
  from public.app_sessions s
  join public.authority_epochs e
    on e.account_id = s.account_id and e.epoch = s.authority_epoch
  where s.token_hash = p_token_hash
    and s.revoked_at is null
    and s.idle_expires_at > clock_timestamp()
    and s.absolute_expires_at > clock_timestamp();
  select id into v_profile
  from public.professional_profiles
  where account_id = v_account and active
  limit 1;

  if v_group is null and v_profile is null then
    return jsonb_build_object('outcome', 'FORBIDDEN');
  end if;

  return jsonb_build_object(
    'outcome', 'OK',
    'meetings', coalesce((
      select jsonb_agg(row_to_json(history_row) order by history_row.starts_at desc)
      from (
        select
          m.id as "meetingId",
          p.title as "projectTitle",
          case
            when v_group is not null then i.candidate_name
            else g.name
          end as "counterpartyName",
          m.starts_at as "startsAt",
          m.mode,
          m.status,
          m.cancellation_reason as "cancellationReason"
        from public.meetings m
        join public.invitations i on i.id = m.invitation_id
        join public.matching_requests mr on mr.id = i.request_id
        join public.projects p on p.id = mr.project_id
        join public.groups g on g.id = mr.group_id
        where (
          (v_group is not null and mr.group_id = v_group)
          or (v_group is null and i.candidate_profile_id = v_profile)
        )
          and m.status in ('CANCELLED', 'COMPLETED', 'NO_SHOW', 'AWAITING_FEEDBACK', 'DISPUTED')
        order by m.starts_at desc
        limit 50
      ) history_row
    ), '[]'::jsonb)
  );
end
$$;

revoke all on function public.read_meeting_history_for_session(text) from public;
grant execute on function public.read_meeting_history_for_session(text) to service_role;
