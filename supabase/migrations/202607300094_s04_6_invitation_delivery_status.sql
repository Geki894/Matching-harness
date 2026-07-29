create or replace function public.read_person_invitation_queue(p_admin_token_hash text)
returns jsonb language plpgsql security definer set search_path=public,pg_temp as $$
begin
  if not exists(select 1 from public.admin_config_actor(p_admin_token_hash)) then
    return jsonb_build_object('outcome','FORBIDDEN');
  end if;
  return jsonb_build_object(
    'outcome','OK',
    'invitations',coalesce((
      select jsonb_agg(jsonb_build_object(
        'id',i.id,
        'email',i.email,
        'targetKind',i.target_kind,
        'status',case when i.status='PENDING' and i.expires_at<=clock_timestamp() then 'EXPIRED' else i.status end,
        'deliveryStatus',case o.status when 'DELIVERED' then 'DELIVERED' when 'DEAD' then 'FAILED' else 'QUEUED' end,
        'expiresAt',i.expires_at,
        'createdAt',i.created_at
      ) order by i.created_at desc)
      from public.person_invitations i
      left join public.outbox_messages o on o.id=i.outbox_message_id
      where i.created_by in (select account_id from public.admin_config_actor(p_admin_token_hash))
    ),'[]'::jsonb)
  );
end $$;

revoke all on function public.read_person_invitation_queue(text) from public;
grant execute on function public.read_person_invitation_queue(text) to service_role;
