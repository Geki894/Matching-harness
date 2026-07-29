alter table public.invitations
  alter column expires_at drop not null,
  add column if not exists dispatch_receipt text,
  add column if not exists delivered_at timestamptz;

create unique index if not exists invitations_dispatch_receipt_unique
  on public.invitations(dispatch_receipt) where dispatch_receipt is not null;

create table public.invitation_phase_versions (
  invitation_id uuid not null references public.invitations(id) on delete cascade,
  version integer not null check (version > 0),
  phase text not null,
  deadline_at timestamptz,
  actor_kind text not null check (actor_kind in ('GROUP','PROFESSIONAL','SYSTEM')),
  created_at timestamptz not null default clock_timestamp(),
  primary key (invitation_id, version)
);

create table public.candidate_cooldowns (
  group_id uuid not null references public.groups(id),
  candidate_profile_id uuid not null references public.professional_profiles(id),
  reason text not null,
  expires_at timestamptz not null,
  created_at timestamptz not null default clock_timestamp(),
  primary key (group_id, candidate_profile_id)
);

alter table public.invitation_phase_versions enable row level security;
alter table public.invitation_phase_versions force row level security;
alter table public.candidate_cooldowns enable row level security;
alter table public.candidate_cooldowns force row level security;
revoke all on public.invitation_phase_versions, public.candidate_cooldowns from anon, authenticated, service_role;

create or replace function public.append_invitation_phase(
  p_invitation_id uuid,
  p_phase text,
  p_deadline_at timestamptz,
  p_actor_kind text
) returns void language plpgsql security definer set search_path=public,pg_temp as $$
declare v_version integer;
begin
  select phase_version into v_version from public.invitations where id=p_invitation_id;
  insert into public.invitation_phase_versions(invitation_id,version,phase,deadline_at,actor_kind)
  values(p_invitation_id,v_version,p_phase,p_deadline_at,p_actor_kind);
end $$;

create or replace function public.dispatch_matching_invitation(p_token_hash text,p_suggestion_id uuid,p_idempotency_key text)
returns jsonb language plpgsql security definer set search_path=public,pg_temp as $$
declare v_group uuid; v_suggestion public.matching_suggestions%rowtype; v_request public.matching_requests%rowtype;
  v_id uuid; v_execution jsonb; v_execution_id uuid; v_result jsonb;
begin
  v_execution:=public.reserve_idempotency('matching-invitation:'||p_suggestion_id::text,p_idempotency_key);
  if v_execution->>'outcome'='REPLAY' then return coalesce(v_execution->'result',jsonb_build_object('outcome','INVITATION_INVALID')); end if;
  if v_execution->>'outcome'<>'EXECUTE' then return jsonb_build_object('outcome','INVITATION_INVALID'); end if;
  v_execution_id:=(v_execution->>'executionId')::uuid;
  v_group:=public.authorized_group_for_session(p_token_hash);
  select * into v_suggestion from public.matching_suggestions where id=p_suggestion_id for update;
  select * into v_request from public.matching_requests where id=v_suggestion.request_id for update;
  if v_group is null or v_suggestion.id is null or v_request.group_id<>v_group or v_request.status<>'PENDING_SELECTION'
    or v_suggestion.relevance<>'RELEVANT' or v_suggestion.candidate_profile_id is null or v_suggestion.tried
    or exists(select 1 from public.candidate_cooldowns c where c.group_id=v_group and c.candidate_profile_id=v_suggestion.candidate_profile_id and c.expires_at>clock_timestamp()) then
    v_result:=jsonb_build_object('outcome','INVITATION_INVALID');
    perform public.complete_idempotency(v_execution_id,v_result); return v_result;
  end if;
  select id into v_id from public.invitations where request_id=v_request.id and phase in ('PENDING_DELIVERY','OFFERED','COUNTERED');
  if v_id is not null then
    v_result:=jsonb_build_object('outcome','ACTIVE_INVITATION_EXISTS','invitationId',v_id);
    perform public.complete_idempotency(v_execution_id,v_result); return v_result;
  end if;
  insert into public.invitations(request_id,candidate_name,candidate_profile_id,phase,expires_at)
  values(v_request.id,v_suggestion.candidate_name,v_suggestion.candidate_profile_id,'PENDING_DELIVERY',null) returning id into v_id;
  update public.matching_suggestions set tried=true where id=v_suggestion.id;
  update public.matching_requests set status='OFFERED',version=version+1,updated_at=clock_timestamp() where id=v_request.id;
  perform public.append_invitation_phase(v_id,'PENDING_DELIVERY',null,'GROUP');
  perform public.enqueue_outbox_message('notification.invitation','invitation',v_id,gen_random_uuid(),p_idempotency_key||':delivery',jsonb_build_object('invitation_id',v_id));
  perform public.record_audit_event(null,null,'group','SERVER',null,p_idempotency_key,'invitation','DISPATCH','', 'SUCCESS',jsonb_build_object('invitation_id',v_id));
  v_result:=jsonb_build_object('outcome','PENDING_DELIVERY','invitationId',v_id);
  perform public.complete_idempotency(v_execution_id,v_result); return v_result;
end $$;

create or replace function public.record_dispatch_accepted(p_invitation_id uuid,p_provider_receipt text,p_accepted_at timestamptz default clock_timestamp())
returns text language plpgsql security definer set search_path=public,pg_temp as $$
declare v public.invitations%rowtype;
begin
  select * into v from public.invitations where id=p_invitation_id for update;
  if v.id is null or length(trim(coalesce(p_provider_receipt,'')))<4 or p_accepted_at< v.created_at then return 'DELIVERY_INVALID'; end if;
  if v.phase='OFFERED' and v.dispatch_receipt=p_provider_receipt then return 'OFFERED'; end if;
  if v.phase<>'PENDING_DELIVERY' then return 'DELIVERY_STALE'; end if;
  update public.invitations set phase='OFFERED',dispatch_receipt=left(trim(p_provider_receipt),160),delivered_at=p_accepted_at,
    expires_at=p_accepted_at+interval '36 hours',phase_version=phase_version+1 where id=v.id;
  perform public.append_invitation_phase(v.id,'OFFERED',p_accepted_at+interval '36 hours','SYSTEM');
  return 'OFFERED';
end $$;

create or replace function public.respond_to_counter_as_group(p_token_hash text,p_invitation_id uuid,p_action text,p_expected_phase_version integer,p_idempotency_key text)
returns text language plpgsql security definer set search_path=public,pg_temp as $$
declare v public.invitations%rowtype; v_group uuid; v_request public.matching_requests%rowtype; v_execution jsonb; v_execution_id uuid; v_result jsonb;
begin
  v_execution:=public.reserve_idempotency('counter-response:'||p_invitation_id::text,p_idempotency_key);
  if v_execution->>'outcome'='REPLAY' then return coalesce(v_execution->'result'->>'outcome','COUNTER_UNAVAILABLE'); end if;
  if v_execution->>'outcome'<>'EXECUTE' then return 'COUNTER_UNAVAILABLE'; end if;
  v_execution_id:=(v_execution->>'executionId')::uuid;
  v_group:=public.authorized_group_for_session(p_token_hash);
  select * into v from public.invitations where id=p_invitation_id for update;
  select * into v_request from public.matching_requests where id=v.request_id;
  if v_group is null or v.id is null or v_request.group_id<>v_group or v.phase<>'COUNTERED'
    or v.phase_version<>p_expected_phase_version or clock_timestamp()>=v.expires_at then
    v_result:=jsonb_build_object('outcome','COUNTER_UNAVAILABLE'); perform public.complete_idempotency(v_execution_id,v_result); return 'COUNTER_UNAVAILABLE';
  end if;
  if p_action='ACCEPT' then
    update public.invitations set phase='ACCEPTED',phase_version=phase_version+1 where id=v.id;
    perform public.append_invitation_phase(v.id,'ACCEPTED',null,'GROUP');
    v_result:=jsonb_build_object('outcome','ACCEPTED');
  elsif p_action='REJECT' then
    update public.invitations set phase='REJECTED',rejection_reason='GROUP_REJECTED_COUNTER',phase_version=phase_version+1 where id=v.id;
    insert into public.candidate_cooldowns(group_id,candidate_profile_id,reason,expires_at)
    values(v_request.group_id,v.candidate_profile_id,'GROUP_REJECTED_COUNTER',clock_timestamp()+interval '7 days')
    on conflict(group_id,candidate_profile_id) do update set reason=excluded.reason,expires_at=excluded.expires_at;
    perform public.append_invitation_phase(v.id,'REJECTED',null,'GROUP');
    v_result:=jsonb_build_object('outcome','REJECTED');
  else
    v_result:=jsonb_build_object('outcome','COUNTER_UNAVAILABLE');
  end if;
  perform public.complete_idempotency(v_execution_id,v_result); return v_result->>'outcome';
end $$;

create or replace function public.expire_invitation(p_invitation_id uuid)
returns text language plpgsql security definer set search_path=public,pg_temp as $$
declare v public.invitations%rowtype; v_group uuid;
begin
  select * into v from public.invitations where id=p_invitation_id for update;
  if v.id is null or v.phase not in ('OFFERED','COUNTERED') or clock_timestamp()<v.expires_at then return 'NOT_DUE'; end if;
  select group_id into v_group from public.matching_requests where id=v.request_id;
  update public.invitations set phase='EXPIRED',phase_version=phase_version+1 where id=v.id;
  insert into public.candidate_cooldowns(group_id,candidate_profile_id,reason,expires_at)
  values(v_group,v.candidate_profile_id,'INVITATION_EXPIRED',clock_timestamp()+interval '7 days')
  on conflict(group_id,candidate_profile_id) do update set reason=excluded.reason,expires_at=excluded.expires_at;
  perform public.append_invitation_phase(v.id,'EXPIRED',null,'SYSTEM');
  return 'EXPIRED';
end $$;

revoke all on function public.append_invitation_phase(uuid,text,timestamptz,text), public.dispatch_matching_invitation(text,uuid,text), public.record_dispatch_accepted(uuid,text,timestamptz), public.respond_to_counter_as_group(text,uuid,text,integer,text), public.expire_invitation(uuid) from public;
grant execute on function public.dispatch_matching_invitation(text,uuid,text), public.record_dispatch_accepted(uuid,text,timestamptz), public.respond_to_counter_as_group(text,uuid,text,integer,text), public.expire_invitation(uuid) to service_role;
