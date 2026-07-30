create table public.worker_cursors (
  delivery_kind text primary key,
  last_claimed_at timestamptz not null default clock_timestamp(),
  updated_at timestamptz not null default clock_timestamp()
);
create table public.provider_operations (
  id uuid primary key default gen_random_uuid(),
  outbox_message_id uuid not null references public.outbox_messages(id) on delete cascade,
  generation integer not null,
  outcome text not null check (outcome in ('ACCEPTED','AMBIGUOUS','REJECTED')),
  created_at timestamptz not null default clock_timestamp(),
  unique(outbox_message_id,generation)
);
alter table public.worker_cursors enable row level security; alter table public.worker_cursors force row level security;
alter table public.provider_operations enable row level security; alter table public.provider_operations force row level security;
revoke all on public.worker_cursors, public.provider_operations from anon, authenticated, service_role;

create or replace function public.process_fake_outbox(p_limit integer default 20)
returns integer language plpgsql security definer set search_path=public,pg_temp as $$
declare v public.outbox_messages%rowtype; v_count integer:=0; v_outcome text;
begin
  if p_limit not between 1 and 100 then return 0; end if;
  for v in
    select q.* from public.outbox_messages q
    where q.id in (
      select candidate.id from public.outbox_messages candidate
      where candidate.topic='delivery.fake' and (candidate.status='PENDING' or (candidate.status='LEASED' and candidate.lease_until<=clock_timestamp()))
      order by coalesce((select c.last_claimed_at from public.worker_cursors c where c.delivery_kind=candidate.delivery_kind),'-infinity'::timestamptz),candidate.available_at,candidate.created_at
      limit p_limit
    )
    order by q.available_at,q.created_at for update skip locked
  loop
    update public.outbox_messages set status='LEASED',attempt_count=attempt_count+1,lease_until=clock_timestamp()+interval '5 minutes',updated_at=clock_timestamp() where id=v.id;
    v_outcome:=coalesce(v.payload->>'fault','ACCEPTED');
    if v_outcome not in ('ACCEPTED','AMBIGUOUS','REJECTED') then v_outcome:='REJECTED'; end if;
    insert into public.provider_operations(outbox_message_id,generation,outcome) values(v.id,v.generation,v_outcome) on conflict(outbox_message_id,generation) do nothing;
    insert into public.provider_receipts(outbox_message_id,provider_kind,provider_receipt,outcome) values(v.id,'FAKE','fake:'||v.id||':'||v.generation,v_outcome) on conflict(outbox_message_id) do nothing;
    if v_outcome='ACCEPTED' then update public.outbox_messages set status='DELIVERED',delivered_at=clock_timestamp(),lease_until=null,updated_at=clock_timestamp() where id=v.id;
    elsif v_outcome='AMBIGUOUS' and v.attempt_count < 2 then update public.outbox_messages set status='PENDING',available_at=clock_timestamp()+interval '1 minute',lease_until=null,updated_at=clock_timestamp() where id=v.id;
    else update public.outbox_messages set status='DEAD',lease_until=null,updated_at=clock_timestamp() where id=v.id; insert into public.dead_letters(outbox_message_id,reason) values(v.id,case when v_outcome='AMBIGUOUS' then 'AMBIGUOUS_RETRY_EXHAUSTED' else 'PROVIDER_REJECTED' end) on conflict(outbox_message_id) do nothing; end if;
    insert into public.worker_cursors(delivery_kind,last_claimed_at,updated_at) values(coalesce(v.delivery_kind,'IN_APP'),clock_timestamp(),clock_timestamp()) on conflict(delivery_kind) do update set last_claimed_at=excluded.last_claimed_at,updated_at=excluded.updated_at;
    v_count:=v_count+1;
  end loop;
  return v_count;
end $$;
