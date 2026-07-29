alter table public.outbox_messages
  add column delivery_kind text check (delivery_kind in ('IN_APP','EMAIL','CALENDAR')),
  add column recipient_email text,
  add column subject text;

create table public.provider_receipts (
  id uuid primary key default gen_random_uuid(),
  outbox_message_id uuid not null unique references public.outbox_messages(id) on delete cascade,
  provider_kind text not null check (provider_kind in ('FAKE','MAIL','CALENDAR')),
  provider_receipt text not null,
  outcome text not null check (outcome in ('ACCEPTED','AMBIGUOUS','REJECTED')),
  created_at timestamptz not null default clock_timestamp()
);
create table public.dead_letters (
  id uuid primary key default gen_random_uuid(),
  outbox_message_id uuid not null unique references public.outbox_messages(id) on delete cascade,
  reason text not null,
  created_at timestamptz not null default clock_timestamp()
);
create table public.integration_gate_results (
  gate_name text primary key,
  outcome text not null check (outcome in ('UNAVAILABLE','PASS','FAIL')),
  reason text not null,
  updated_at timestamptz not null default clock_timestamp()
);
alter table public.provider_receipts enable row level security; alter table public.provider_receipts force row level security;
alter table public.dead_letters enable row level security; alter table public.dead_letters force row level security;
alter table public.integration_gate_results enable row level security; alter table public.integration_gate_results force row level security;
revoke all on public.provider_receipts, public.dead_letters, public.integration_gate_results from anon, authenticated, service_role;

create or replace function public.enqueue_fake_delivery(p_kind text,p_recipient_email text,p_subject text,p_payload jsonb,p_dedup_key text)
returns jsonb language plpgsql security definer set search_path=public,pg_temp as $$
declare v_id uuid;
begin
  if p_kind not in ('IN_APP','EMAIL','CALENDAR') or p_recipient_email !~ '^\S+@\S+\.\S+$' or trim(p_subject)='' or length(trim(p_dedup_key)) not between 8 and 180 or jsonb_typeof(p_payload) <> 'object' then return jsonb_build_object('outcome','INVALID'); end if;
  insert into public.outbox_messages(topic,aggregate_type,aggregate_id,causation_id,idempotency_key,payload,delivery_kind,recipient_email,subject)
  values('delivery.fake','notification',gen_random_uuid(),gen_random_uuid(),p_dedup_key,p_payload - 'proposal' - 'note' - 'rating' - 'token',p_kind,lower(trim(p_recipient_email)),left(trim(p_subject),180))
  on conflict(idempotency_key) do update set updated_at=public.outbox_messages.updated_at returning id into v_id;
  return jsonb_build_object('outcome','QUEUED','outboxId',v_id);
end $$;

create or replace function public.process_fake_outbox(p_limit integer default 20)
returns integer language plpgsql security definer set search_path=public,pg_temp as $$
declare v public.outbox_messages%rowtype; v_count integer:=0;
begin
  if p_limit not between 1 and 100 then return 0; end if;
  for v in select * from public.outbox_messages where topic='delivery.fake' and (status='PENDING' or (status='LEASED' and lease_until <= clock_timestamp())) order by created_at for update skip locked limit p_limit loop
    update public.outbox_messages set status='LEASED',attempt_count=attempt_count+1,lease_until=clock_timestamp()+interval '5 minutes',updated_at=clock_timestamp() where id=v.id;
    insert into public.provider_receipts(outbox_message_id,provider_kind,provider_receipt,outcome) values(v.id,'FAKE','fake:'||v.id,'ACCEPTED') on conflict(outbox_message_id) do nothing;
    update public.outbox_messages set status='DELIVERED',delivered_at=clock_timestamp(),lease_until=null,updated_at=clock_timestamp() where id=v.id and status='LEASED';
    v_count:=v_count+1;
  end loop;
  return v_count;
end $$;
revoke all on function public.enqueue_fake_delivery(text,text,text,jsonb,text), public.process_fake_outbox(integer) from public;
grant execute on function public.enqueue_fake_delivery(text,text,text,jsonb,text), public.process_fake_outbox(integer) to service_role;
