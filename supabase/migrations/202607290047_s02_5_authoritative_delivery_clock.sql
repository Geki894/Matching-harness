create or replace function public.record_dispatch_accepted(
  p_invitation_id uuid,
  p_provider_receipt text,
  p_accepted_at timestamptz default null
) returns text language plpgsql security definer set search_path=public,pg_temp as $$
declare v public.invitations%rowtype; v_now timestamptz := clock_timestamp();
begin
 select * into v from public.invitations where id=p_invitation_id for update;
 if v.id is null or length(trim(coalesce(p_provider_receipt,'')))<4 then return 'DELIVERY_INVALID'; end if;
 if v.phase='OFFERED' and v.dispatch_receipt=p_provider_receipt then return 'OFFERED'; end if;
 if v.phase<>'PENDING_DELIVERY' then return 'DELIVERY_STALE'; end if;
 update public.invitations set phase='OFFERED',dispatch_receipt=left(trim(p_provider_receipt),160),delivered_at=v_now,
   expires_at=v_now+interval '36 hours',phase_version=phase_version+1 where id=v.id;
 perform public.append_invitation_phase(v.id,'OFFERED',v_now+interval '36 hours','SYSTEM');
 return 'OFFERED';
end $$;

revoke all on function public.record_dispatch_accepted(uuid,text,timestamptz) from public;
grant execute on function public.record_dispatch_accepted(uuid,text,timestamptz) to service_role;
