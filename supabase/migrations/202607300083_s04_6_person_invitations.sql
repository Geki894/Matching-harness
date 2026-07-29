create table public.person_invitations (
  id uuid primary key default gen_random_uuid(),
  email text not null,
  target_kind text not null check (target_kind in ('LEADER','MENTOR','NHA_DAU_TU')),
  token_hash text not null unique check (token_hash ~ '^[a-f0-9]{64}$'),
  status text not null default 'PENDING' check (status in ('PENDING','CLAIMED','EXPIRED','CANCELLED')),
  expires_at timestamptz not null,
  outbox_message_id uuid references public.outbox_messages(id),
  created_by uuid not null references public.accounts(id),
  claimed_at timestamptz,
  created_at timestamptz not null default clock_timestamp()
);
alter table public.person_invitations enable row level security;
alter table public.person_invitations force row level security;
revoke all on public.person_invitations from anon,authenticated,service_role;

create or replace function public.issue_person_invitation(p_admin_token_hash text,p_email text,p_target_kind text,p_token_hash text)
returns jsonb language plpgsql security definer set search_path=public,pg_temp as $$
declare v_actor record; v_outbox jsonb; v_id uuid;
begin
 select * into v_actor from public.admin_config_actor(p_admin_token_hash);
 if v_actor.account_id is null or lower(trim(p_email)) !~ '^[^@[:space:]]+@[^@[:space:]]+[.][^@[:space:]]+$' or p_target_kind not in ('LEADER','MENTOR','NHA_DAU_TU') or p_token_hash !~ '^[a-f0-9]{64}$' then return jsonb_build_object('outcome','FORBIDDEN'); end if;
 select public.enqueue_fake_delivery('EMAIL',lower(trim(p_email)),'Mentor Booking · Lời mời tham gia',jsonb_build_object('kind',p_target_kind),'person-invitation:'||p_token_hash) into v_outbox;
 insert into public.person_invitations(email,target_kind,token_hash,expires_at,outbox_message_id,created_by) values(lower(trim(p_email)),p_target_kind,p_token_hash,clock_timestamp()+interval '7 days',(v_outbox->>'outboxId')::uuid,v_actor.account_id) returning id into v_id;
 return jsonb_build_object('outcome','PENDING_DELIVERY','invitationId',v_id);
end $$;

create or replace function public.claim_person_invitation(p_proof_id uuid,p_proof_hash text,p_token_hash text)
returns text language plpgsql security definer set search_path=public,pg_temp as $$
declare v_proof public.verified_login_proofs%rowtype; v_invitation public.person_invitations%rowtype;
begin
 select * into v_proof from public.verified_login_proofs where id=p_proof_id for update; select * into v_invitation from public.person_invitations where token_hash=p_token_hash for update;
 if v_proof.id is null or v_proof.consumed_at is not null or v_proof.expires_at<=clock_timestamp() or v_proof.proof_hash<>p_proof_hash or v_invitation.id is null or v_invitation.status<>'PENDING' or v_invitation.expires_at<=clock_timestamp() or v_invitation.email<>lower(v_proof.email) then return 'FORBIDDEN'; end if;
 update public.verified_login_proofs set consumed_at=clock_timestamp() where id=v_proof.id; update public.person_invitations set status='CLAIMED',claimed_at=clock_timestamp() where id=v_invitation.id;
 return 'CLAIMED_NO_AUTHORITY';
end $$;
revoke all on function public.issue_person_invitation(text,text,text,text),public.claim_person_invitation(uuid,text,text) from public;
grant execute on function public.issue_person_invitation(text,text,text,text),public.claim_person_invitation(uuid,text,text) to service_role;
