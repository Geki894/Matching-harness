create or replace function public.record_person_invitation_delivery(
  p_admin_token_hash text,
  p_invitation_id uuid,
  p_provider_receipt text,
  p_outcome text
)
returns text language plpgsql security definer set search_path=public,pg_temp as $$
declare v public.person_invitations%rowtype; v_outbox public.outbox_messages%rowtype;
begin
  if not exists(select 1 from public.admin_config_actor(p_admin_token_hash))
    or p_outcome not in ('ACCEPTED','REJECTED')
    or length(trim(coalesce(p_provider_receipt,''))) < 4 then
    return 'FORBIDDEN';
  end if;
  select * into v from public.person_invitations where id=p_invitation_id for update;
  if v.id is null or v.status <> 'PENDING' or v.outbox_message_id is null then return 'STALE'; end if;
  select * into v_outbox from public.outbox_messages where id=v.outbox_message_id for update;
  if v_outbox.id is null then return 'STALE'; end if;
  insert into public.provider_receipts(outbox_message_id,provider_kind,provider_receipt,outcome)
  values(v_outbox.id,'MAIL',left(trim(p_provider_receipt),160),p_outcome)
  on conflict(outbox_message_id) do nothing;
  update public.outbox_messages
  set status=case when p_outcome='ACCEPTED' then 'DELIVERED' else 'DEAD' end,
      delivered_at=case when p_outcome='ACCEPTED' then clock_timestamp() else null end,
      updated_at=clock_timestamp()
  where id=v_outbox.id;
  return case when p_outcome='ACCEPTED' then 'DELIVERED' else 'FAILED' end;
end $$;
revoke all on function public.record_person_invitation_delivery(text,uuid,text,text) from public;
grant execute on function public.record_person_invitation_delivery(text,uuid,text,text) to service_role;
