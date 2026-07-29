create table public.recipient_delivery_ledger (
  id uuid primary key default gen_random_uuid(),
  meeting_id uuid not null references public.meetings(id) on delete cascade,
  recipient_email text not null,
  channel text not null check (channel in ('IN_APP', 'EMAIL')),
  projection_kind text not null check (projection_kind in ('CALENDAR', 'ROOM')),
  generation integer not null default 1 check (generation > 0),
  status text not null default 'QUEUED'
    check (status in ('QUEUED', 'DELIVERED', 'FAILED')),
  outbox_message_id uuid unique references public.outbox_messages(id),
  last_error text,
  created_at timestamptz not null default clock_timestamp(),
  updated_at timestamptz not null default clock_timestamp(),
  unique(meeting_id, recipient_email, channel, generation)
);
alter table public.recipient_delivery_ledger enable row level security;
alter table public.recipient_delivery_ledger force row level security;
revoke all on public.recipient_delivery_ledger from anon, authenticated, service_role;

create or replace function public.project_meeting_recipient_delivery()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_participant public.meeting_participants%rowtype;
  v_outbox jsonb;
  v_projection text := case when new.mode = 'TRUC_TUYEN' then 'CALENDAR' else 'ROOM' end;
begin
  if new.status <> 'CONFIRMED'
    or (tg_op = 'UPDATE' and old.status = 'CONFIRMED') then
    return new;
  end if;
  for v_participant in
    select * from public.meeting_participants where meeting_id = new.id
  loop
    select public.enqueue_fake_delivery(
      'EMAIL',
      v_participant.email,
      'Mentor Booking · Lịch gặp đã xác nhận',
      jsonb_build_object('meeting_id', new.id, 'projection_kind', v_projection),
      'meeting:' || new.id::text || ':email:' || lower(v_participant.email)
    ) into v_outbox;
    insert into public.recipient_delivery_ledger(
      meeting_id, recipient_email, channel, projection_kind, outbox_message_id
    ) values (
      new.id, lower(v_participant.email), 'EMAIL', v_projection,
      (v_outbox->>'outboxId')::uuid
    ) on conflict(meeting_id, recipient_email, channel, generation) do nothing;

    if exists(select 1 from public.accounts where email = lower(v_participant.email)) then
      select public.enqueue_fake_delivery(
        'IN_APP',
        v_participant.email,
        'Mentor Booking · Lịch gặp đã xác nhận',
        jsonb_build_object('meeting_id', new.id, 'projection_kind', v_projection),
        'meeting:' || new.id::text || ':in-app:' || lower(v_participant.email)
      ) into v_outbox;
      insert into public.recipient_delivery_ledger(
        meeting_id, recipient_email, channel, projection_kind, outbox_message_id
      ) values (
        new.id, lower(v_participant.email), 'IN_APP', v_projection,
        (v_outbox->>'outboxId')::uuid
      ) on conflict(meeting_id, recipient_email, channel, generation) do nothing;
    end if;
  end loop;
  return new;
end
$$;

drop trigger if exists meetings_project_recipient_delivery on public.meetings;
create trigger meetings_project_recipient_delivery
after insert or update of status on public.meetings
for each row execute function public.project_meeting_recipient_delivery();

create or replace function public.reconcile_recipient_delivery_ledger(
  p_meeting_id uuid
)
returns text
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_leader_email text;
  v_failed boolean;
begin
  update public.recipient_delivery_ledger l
  set status = case
      when o.status = 'DELIVERED' then 'DELIVERED'
      when o.status = 'DEAD' then 'FAILED'
      else l.status
    end,
    last_error = case when o.status = 'DEAD' then 'DELIVERY_DEAD_LETTER' else l.last_error end,
    updated_at = clock_timestamp()
  from public.outbox_messages o
  where l.meeting_id = p_meeting_id
    and l.outbox_message_id = o.id
    and l.status = 'QUEUED'
    and o.status in ('DELIVERED', 'DEAD');
  select exists(
    select 1 from public.recipient_delivery_ledger
    where meeting_id = p_meeting_id and status = 'FAILED'
  ) into v_failed;
  if v_failed then
    select a.email into v_leader_email
    from public.meetings m
    join public.invitations i on i.id = m.invitation_id
    join public.matching_requests mr on mr.id = i.request_id
    join public.groups g on g.id = mr.group_id
    join public.accounts a on a.id = g.leader_account_id
    where m.id = p_meeting_id;
    if v_leader_email is not null then
      perform public.enqueue_fake_delivery(
        'IN_APP',
        v_leader_email,
        'Mentor Booking · Cần cập nhật email thành viên',
        jsonb_build_object('meeting_id', p_meeting_id),
        'meeting:' || p_meeting_id::text || ':delivery-degraded-leader'
      );
    end if;
  end if;
  return 'RECONCILED';
end
$$;

revoke all on function public.reconcile_recipient_delivery_ledger(uuid) from public;
grant execute on function public.reconcile_recipient_delivery_ledger(uuid) to service_role;
