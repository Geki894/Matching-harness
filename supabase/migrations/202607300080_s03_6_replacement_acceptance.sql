create table public.meeting_replacement_proposals (
  id uuid primary key default gen_random_uuid(),
  failed_meeting_id uuid not null references public.meetings(id) on delete cascade,
  starts_at timestamptz not null,
  mode text not null check (mode in ('TRUC_TUYEN','TRUC_TIEP')),
  status text not null default 'PENDING' check (status in ('PENDING','ACCEPTED','REJECTED','EXPIRED')),
  created_at timestamptz not null default clock_timestamp(),
  unique(failed_meeting_id,status) deferrable initially immediate
);
alter table public.meeting_replacement_proposals enable row level security;
alter table public.meeting_replacement_proposals force row level security;
revoke all on public.meeting_replacement_proposals from anon,authenticated,service_role;

create or replace function public.propose_meeting_replacement(p_token_hash text,p_failed_meeting_id uuid,p_starts_at timestamptz,p_mode text)
returns jsonb language plpgsql security definer set search_path=public,pg_temp as $$
declare v_group uuid; v_replacement public.meeting_replacements%rowtype; v_meeting public.meetings%rowtype; v_invitation public.invitations%rowtype; v_id uuid;
begin
 v_group:=public.authorized_group_for_session(p_token_hash); select * into v_replacement from public.meeting_replacements where failed_meeting_id=p_failed_meeting_id for update; select * into v_meeting from public.meetings where id=p_failed_meeting_id; select * into v_invitation from public.invitations where id=v_meeting.invitation_id; 
 if v_group is null or v_replacement.status<>'OPEN' or v_replacement.expires_at<=clock_timestamp() or v_invitation.id is null or not exists(select 1 from public.matching_requests where id=v_invitation.request_id and group_id=v_group) or p_starts_at<=clock_timestamp()+interval '12 hours' or p_mode not in ('TRUC_TUYEN','TRUC_TIEP') then return jsonb_build_object('outcome','FORBIDDEN'); end if;
 update public.meeting_replacement_proposals set status='EXPIRED' where failed_meeting_id=p_failed_meeting_id and status='PENDING';
 insert into public.meeting_replacement_proposals(failed_meeting_id,starts_at,mode) values(p_failed_meeting_id,p_starts_at,p_mode) returning id into v_id;
 return jsonb_build_object('outcome','PROPOSED','proposalId',v_id);
end $$;

create or replace function public.accept_meeting_replacement(p_token_hash text,p_proposal_id uuid)
returns jsonb language plpgsql security definer set search_path=public,pg_temp as $$
declare v_account uuid; v_profile uuid; v_proposal public.meeting_replacement_proposals%rowtype; v_old public.meetings%rowtype; v_invitation public.invitations%rowtype; v_replacement public.meeting_replacements%rowtype; v_new uuid;
begin
 select s.account_id into v_account from public.app_sessions s join public.authority_epochs e on e.account_id=s.account_id and e.epoch=s.authority_epoch where s.token_hash=p_token_hash and s.revoked_at is null and s.idle_expires_at>clock_timestamp() and s.absolute_expires_at>clock_timestamp();
 select id into v_profile from public.professional_profiles where account_id=v_account and active;
 select * into v_proposal from public.meeting_replacement_proposals where id=p_proposal_id for update; select * into v_old from public.meetings where id=v_proposal.failed_meeting_id; select * into v_invitation from public.invitations where id=v_old.invitation_id; select * into v_replacement from public.meeting_replacements where failed_meeting_id=v_old.id for update;
 if v_profile is null or v_proposal.status<>'PENDING' or v_replacement.status<>'OPEN' or v_replacement.expires_at<=clock_timestamp() or v_invitation.candidate_profile_id<>v_profile or v_proposal.starts_at<=clock_timestamp()+interval '12 hours' then return jsonb_build_object('outcome','FORBIDDEN'); end if;
 if v_proposal.mode<>'TRUC_TUYEN' then return jsonb_build_object('outcome','MODE_REQUIRES_ROOM_SELECTION'); end if;
 insert into public.meetings(invitation_id,starts_at,ends_at,mode,status,participant_count,provisioning_state) values(v_old.invitation_id,v_proposal.starts_at,v_proposal.starts_at+(v_old.ends_at-v_old.starts_at),'TRUC_TUYEN','PROVISIONING',v_old.participant_count,'ONLINE_PENDING') returning id into v_new;
 insert into public.meeting_participants(meeting_id,email,participant_kind) select v_new,email,participant_kind from public.meeting_participants where meeting_id=v_old.id;
 insert into public.professional_reservations(candidate_profile_id,time_range,meeting_id) values(v_profile,tstzrange(v_proposal.starts_at,v_proposal.starts_at+(v_old.ends_at-v_old.starts_at),'[)'),v_new);
 update public.meeting_replacement_proposals set status='ACCEPTED' where id=v_proposal.id; update public.meeting_replacements set status='REPLACED' where failed_meeting_id=v_old.id;
 return jsonb_build_object('outcome','REPLACEMENT_PROVISIONING','meetingId',v_new);
exception when exclusion_violation then return jsonb_build_object('outcome','MEETING_CONFLICT_OR_STALE'); end $$;
revoke all on function public.propose_meeting_replacement(text,uuid,timestamptz,text),public.accept_meeting_replacement(text,uuid) from public;
grant execute on function public.propose_meeting_replacement(text,uuid,timestamptz,text),public.accept_meeting_replacement(text,uuid) to service_role;
