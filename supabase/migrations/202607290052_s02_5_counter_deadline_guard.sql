create or replace function public.respond_to_profile_invitation(
  p_token_hash text,
  p_invitation_id uuid,
  p_action text,
  p_slot text default null,
  p_mode text default null,
  p_reason text default null
)
returns text
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v public.invitations%rowtype;
  v_account uuid;
  v_profile uuid;
  v_request public.matching_requests%rowtype;
  v_slot_id uuid;
  v_starts_at timestamptz;
  v_slot public.slot_versions%rowtype;
  v_supported text[];
  v_now timestamptz;
  v_counter_deadline timestamptz;
begin
  select s.account_id into v_account
  from public.app_sessions s
  join public.authority_epochs e
    on e.account_id = s.account_id
   and e.epoch = s.authority_epoch
  where s.token_hash = p_token_hash
    and s.revoked_at is null
    and s.idle_expires_at > clock_timestamp()
    and s.absolute_expires_at > clock_timestamp();

  select id into v_profile
  from public.professional_profiles
  where account_id = v_account
    and active
    and accepting_requests;

  select * into v
  from public.invitations
  where id = p_invitation_id
  for update;
  select * into v_request from public.matching_requests where id = v.request_id;

  if v.id is null
    or v.candidate_profile_id is distinct from v_profile
    or v.phase not in ('OFFERED', 'COUNTERED')
    or clock_timestamp() >= v.expires_at then
    return 'INVITATION_UNAVAILABLE';
  end if;

  if p_action = 'REJECT' and length(trim(coalesce(p_reason, ''))) > 0 then
    update public.invitations
    set phase = 'REJECTED',
        rejection_reason = left(trim(p_reason), 500),
        phase_version = phase_version + 1
    where id = v.id;
    insert into public.candidate_cooldowns(group_id, candidate_profile_id, reason, expires_at)
    values (v_request.group_id, v.candidate_profile_id, 'CANDIDATE_REJECTED', clock_timestamp() + interval '7 days')
    on conflict(group_id, candidate_profile_id) do update
      set reason = excluded.reason,
          expires_at = excluded.expires_at;
    update public.matching_requests
    set status = 'PENDING_SELECTION',
        version = version + 1,
        updated_at = clock_timestamp()
    where id = v.request_id
      and status = 'OFFERED';
    return 'REJECTED';
  end if;

  if v.phase <> 'OFFERED'
    or p_action not in ('ACCEPT', 'COUNTER')
    or p_slot !~ '^[0-9a-fA-F-]{36}\\|'
    or p_mode not in ('TRUC_TIEP', 'TRUC_TUYEN') then
    return 'SLOT_OR_MODE_INVALID';
  end if;

  v_slot_id := split_part(p_slot, '|', 1)::uuid;
  v_starts_at := split_part(p_slot, '|', 2)::timestamptz;
  select * into v_slot from public.slot_versions where id = v_slot_id and active;
  select supported_modes into v_supported from public.projects where id = v_request.project_id;

  if v_slot.id is null
    or not (p_mode = any(v_slot.supported_modes) and p_mode = any(v_supported))
    or extract(isodow from v_starts_at at time zone 'Asia/Ho_Chi_Minh')::smallint <> v_slot.weekday
    or (v_starts_at at time zone 'Asia/Ho_Chi_Minh')::time <> v_slot.starts_at then
    return 'SLOT_OR_MODE_INVALID';
  end if;

  if p_action = 'ACCEPT'
    and (
      not exists (
        select 1
        from public.slot_selection_sets ss
        join public.slot_selection_items si on si.selection_set_id = ss.id
        where ss.request_id = v.request_id
          and ss.state = 'FROZEN'
          and si.slot_version_id = v_slot_id
          and si.occurrence_starts_at = v_starts_at
      )
      or v_starts_at < v.delivered_at + interval '48 hours'
      or v_starts_at >= v.delivered_at + interval '30 days'
    ) then
    return 'SLOT_OR_MODE_INVALID';
  end if;

  v_now := clock_timestamp();
  if p_action = 'COUNTER'
    and (v_starts_at < v_now + interval '24 hours' or v_starts_at >= v_now + interval '30 days') then
    return 'SLOT_OR_MODE_INVALID';
  end if;

  if p_action = 'COUNTER' then
    v_counter_deadline := v_now + interval '12 hours';
    update public.invitations
    set phase = 'COUNTERED',
        selected_slot = p_slot,
        mode = p_mode,
        expires_at = v_counter_deadline,
        phase_version = phase_version + 1
    where id = v.id;
    perform public.append_invitation_phase(v.id, 'COUNTERED', v_counter_deadline, 'PROFESSIONAL');
    return 'COUNTERED';
  end if;

  update public.invitations
  set phase = 'ACCEPTED',
      selected_slot = p_slot,
      mode = p_mode,
      phase_version = phase_version + 1
  where id = v.id;
  perform public.append_invitation_phase(v.id, 'ACCEPTED', null, 'PROFESSIONAL');
  return 'ACCEPTED';
exception
  when invalid_text_representation then
    return 'SLOT_OR_MODE_INVALID';
end
$$;

revoke all on function public.respond_to_profile_invitation(text, uuid, text, text, text, text) from public;
grant execute on function public.respond_to_profile_invitation(text, uuid, text, text, text, text) to service_role;
