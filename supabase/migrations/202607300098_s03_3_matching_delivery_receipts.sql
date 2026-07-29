create or replace function public.record_matching_invitation_delivery_result(
  p_invitation_id uuid,
  p_provider_receipt text,
  p_outcome text,
  p_reason text default ''
) returns text
language plpgsql security definer set search_path=public, pg_temp as $$
declare v_outbox public.outbox_messages%rowtype; v_result text;
begin
  select * into v_outbox from public.outbox_messages
  where aggregate_type='invitation' and aggregate_id=p_invitation_id
  order by created_at desc limit 1 for update;
  if v_outbox.id is null or p_outcome not in ('ACCEPTED','REJECTED') or length(trim(coalesce(p_provider_receipt,'')))<4 then return 'DELIVERY_INVALID'; end if;
  if p_outcome='ACCEPTED' then
    v_result:=public.record_dispatch_accepted(p_invitation_id,p_provider_receipt);
    if v_result='OFFERED' then
      insert into public.provider_receipts(outbox_message_id,provider_kind,provider_receipt,outcome)
      values(v_outbox.id,'MAIL',left(trim(p_provider_receipt),160),'ACCEPTED') on conflict(outbox_message_id) do nothing;
      update public.outbox_messages set status='DELIVERED',delivered_at=clock_timestamp(),lease_until=null,updated_at=clock_timestamp() where id=v_outbox.id;
    end if;
    return v_result;
  end if;
  v_result:=public.record_dispatch_terminal_unsent(p_invitation_id,p_provider_receipt,p_reason);
  if v_result='SYSTEM_FAILURE' then
    insert into public.provider_receipts(outbox_message_id,provider_kind,provider_receipt,outcome)
    values(v_outbox.id,'MAIL',left(trim(p_provider_receipt),160),'REJECTED') on conflict(outbox_message_id) do nothing;
  end if;
  return v_result;
end $$;
revoke all on function public.record_matching_invitation_delivery_result(uuid,text,text,text) from public;
grant execute on function public.record_matching_invitation_delivery_result(uuid,text,text,text) to service_role;
