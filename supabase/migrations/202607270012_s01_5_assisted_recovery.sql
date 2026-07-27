create table public.assisted_recovery_requests(
  id uuid primary key default gen_random_uuid(),
  target_account_id uuid not null references public.accounts(id),
  requested_by uuid not null references public.accounts(id),
  reason text not null,
  expires_at timestamptz not null default (clock_timestamp() + interval '24 hours'),
  approved_by uuid references public.accounts(id),
  resolved_at timestamptz,
  created_at timestamptz not null default clock_timestamp()
);

alter table public.assisted_recovery_requests enable row level security;
alter table public.assisted_recovery_requests force row level security;
revoke all on public.assisted_recovery_requests from anon, authenticated, service_role;

create or replace function public.approve_assisted_recovery(
  p_request_id uuid,
  p_approver uuid
)
returns text
language plpgsql
security definer
set search_path=public, pg_temp
as $$
declare
  v public.assisted_recovery_requests%rowtype;
begin
  select * into v
  from public.assisted_recovery_requests
  where id = p_request_id
  for update;

  if v.id is null
    or v.expires_at <= clock_timestamp()
    or v.resolved_at is not null
    or v.target_account_id = p_approver
    or v.requested_by = p_approver
    or not exists (
      select 1
      from public.role_assignments
      where account_id = p_approver
        and role = 'QUAN_TRI'
        and active
    ) then
    return 'FORBIDDEN';
  end if;

  update public.assisted_recovery_requests
  set approved_by = p_approver,
      resolved_at = clock_timestamp()
  where id = v.id;

  perform public.record_audit_event(
    p_approver,
    v.target_account_id,
    null,
    'STEP_UP',
    null,
    null,
    'admin-recovery',
    'APPROVE_ASSISTED',
    '',
    'SUCCESS',
    '{}'
  );

  return 'APPROVED';
end
$$;

revoke all on function public.approve_assisted_recovery(uuid, uuid) from public;
grant execute on function public.approve_assisted_recovery(uuid, uuid) to service_role;
