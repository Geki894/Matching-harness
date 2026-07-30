alter table public.dead_letters
  add column resolution text not null default 'OPEN' check (resolution in ('OPEN','ACKNOWLEDGED','REQUEUED','SUPERSEDED')),
  add column resolved_at timestamptz,
  add column resolved_by uuid references public.accounts(id);

create or replace function public.read_outbox_operations(p_admin_token_hash text)
returns jsonb language plpgsql security definer set search_path=public, pg_temp as $$
declare v_actor record;
begin
  select * into v_actor from public.admin_config_actor(p_admin_token_hash);
  if v_actor.account_id is null then return jsonb_build_object('outcome','FORBIDDEN'); end if;
  return jsonb_build_object('outcome','OK','deadLetters',coalesce((select jsonb_agg(jsonb_build_object('id',d.id,'reason',d.reason,'resolution',d.resolution,'createdAt',d.created_at,'outboxId',o.id,'topic',o.topic,'kind',o.delivery_kind,'subject',o.subject,'recipient',o.recipient_email,'attempts',o.attempt_count) order by d.created_at desc) from public.dead_letters d join public.outbox_messages o on o.id=d.outbox_message_id where d.resolution='OPEN'),'[]'::jsonb));
end $$;

create or replace function public.resolve_dead_letter(p_admin_token_hash text, p_dead_letter_id uuid, p_decision text, p_reason text)
returns text language plpgsql security definer set search_path=public, pg_temp as $$
declare v_actor record; v_dead public.dead_letters%rowtype;
begin
  select * into v_actor from public.admin_config_actor(p_admin_token_hash);
  if v_actor.account_id is null or p_decision not in ('ACKNOWLEDGE','REQUEUE','SUPERSEDE') or length(trim(p_reason)) < 1 then return 'FORBIDDEN'; end if;
  select * into v_dead from public.dead_letters where id=p_dead_letter_id and resolution='OPEN' for update;
  if v_dead.id is null then return 'STALE'; end if;
  if p_decision='REQUEUE' then update public.outbox_messages set status='PENDING',available_at=clock_timestamp(),lease_until=null,updated_at=clock_timestamp(),generation=generation+1 where id=v_dead.outbox_message_id; end if;
  update public.dead_letters set resolution=case p_decision when 'ACKNOWLEDGE' then 'ACKNOWLEDGED' when 'REQUEUE' then 'REQUEUED' else 'SUPERSEDED' end,resolved_at=clock_timestamp(),resolved_by=v_actor.account_id,reason=left(trim(p_reason),1000) where id=v_dead.id;
  perform public.record_audit_event(v_actor.account_id,null,v_actor.context_key,'SERVER',null,null,'outbox','RESOLVE_DEAD_LETTER',p_decision,'SUCCESS',jsonb_build_object('dead_letter_id',p_dead_letter_id));
  return 'RESOLVED';
end $$;

revoke all on function public.read_outbox_operations(text) from public;
revoke all on function public.resolve_dead_letter(text,uuid,text,text) from public;
grant execute on function public.read_outbox_operations(text) to service_role;
grant execute on function public.resolve_dead_letter(text,uuid,text,text) to service_role;
