create table public.recipient_containment_incidents (
  id uuid primary key default gen_random_uuid(),
  meeting_id uuid not null references public.meetings(id) on delete cascade,
  recipient_email text not null,
  generation integer not null check (generation > 0),
  status text not null default 'CONTAINING' check (status in ('CONTAINING','CONTAINED','RESIDUAL')),
  provider_proof jsonb,
  created_at timestamptz not null default clock_timestamp(),
  resolved_at timestamptz,
  unique(meeting_id,recipient_email,generation)
);
alter table public.recipient_containment_incidents enable row level security;
alter table public.recipient_containment_incidents force row level security;
revoke all on public.recipient_containment_incidents from anon,authenticated,service_role;

create or replace function public.start_profile_recipient_containment()
returns trigger language plpgsql security definer set search_path=public,pg_temp as $$
declare v_meeting record; v_generation integer;
begin
  if new.profile_status<>'REVOKED' or old.profile_status='REVOKED' then return new; end if;
  for v_meeting in
    select m.id meeting_id,a.email,cep.generation,m.mode
    from public.meetings m join public.invitations i on i.id=m.invitation_id
    join public.accounts a on a.id=new.account_id
    left join public.calendar_event_projections cep on cep.meeting_id=m.id
    where i.candidate_profile_id=new.id and m.status='CONFIRMED'
  loop
    v_generation:=coalesce(v_meeting.generation,1)+1;
    insert into public.recipient_containment_incidents(meeting_id,recipient_email,generation)
    values(v_meeting.meeting_id,lower(v_meeting.email),v_generation) on conflict do nothing;
    if v_meeting.mode='TRUC_TUYEN' then
      update public.calendar_event_projections set generation=v_generation,status='DRIFTED' where meeting_id=v_meeting.meeting_id;
    end if;
    update public.recipient_delivery_ledger set status='FAILED',last_error='RECIPIENT_CONTAINMENT_PENDING',updated_at=clock_timestamp()
      where meeting_id=v_meeting.meeting_id and lower(recipient_email)=lower(v_meeting.email) and status='QUEUED';
  end loop;
  return new;
end $$;
drop trigger if exists professional_profiles_contain_recipient on public.professional_profiles;
create trigger professional_profiles_contain_recipient after update of profile_status on public.professional_profiles for each row execute function public.start_profile_recipient_containment();

create or replace function public.resolve_recipient_containment(
  p_incident_id uuid,p_expected_generation integer,p_target_absent boolean,p_provider_proof jsonb
) returns text language plpgsql security definer set search_path=public,pg_temp as $$
declare v public.recipient_containment_incidents%rowtype;
begin
  select * into v from public.recipient_containment_incidents where id=p_incident_id for update;
  if v.id is null or v.generation<>p_expected_generation or v.status<>'CONTAINING' then return 'STALE_PROVIDER_GENERATION'; end if;
  update public.recipient_containment_incidents set status=case when p_target_absent then 'CONTAINED' else 'RESIDUAL' end,provider_proof=p_provider_proof,resolved_at=clock_timestamp() where id=v.id;
  return case when p_target_absent then 'CONTAINED' else 'RESIDUAL' end;
end $$;
revoke all on function public.resolve_recipient_containment(uuid,integer,boolean,jsonb) from public;
grant execute on function public.resolve_recipient_containment(uuid,integer,boolean,jsonb) to service_role;
