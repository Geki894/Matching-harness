create table public.leader_transfers (
  id uuid primary key default gen_random_uuid(),
  group_id uuid not null references public.groups(id) on delete cascade,
  requested_by uuid not null references public.accounts(id),
  target_email text not null,
  claim_hash text not null unique check (claim_hash ~ '^[a-f0-9]{64}$'),
  status text not null default 'PENDING' check (status in ('PENDING','CLAIMED','CANCELLED','EXPIRED')),
  expires_at timestamptz not null default (clock_timestamp()+interval '48 hours'),
  created_at timestamptz not null default clock_timestamp(),
  claimed_at timestamptz
);
create unique index leader_transfer_one_pending_group on public.leader_transfers(group_id) where status='PENDING';
alter table public.leader_transfers enable row level security; alter table public.leader_transfers force row level security;
revoke all on public.leader_transfers from anon,authenticated,service_role;

create or replace function public.create_leader_transfer(p_token_hash text,p_target_email text,p_claim_hash text)
returns jsonb language plpgsql security definer set search_path=public,pg_temp as $$
declare v_session public.app_sessions%rowtype; v_group public.groups%rowtype; v_id uuid;
begin
  select s.* into v_session from public.app_sessions s join public.authority_epochs e on e.account_id=s.account_id and e.epoch=s.authority_epoch join public.role_assignments r on r.id=s.role_assignment_id and r.active
  where s.token_hash=p_token_hash and r.role='GROUP_LEADER' and s.revoked_at is null and s.idle_expires_at>clock_timestamp() and s.absolute_expires_at>clock_timestamp();
  select * into v_group from public.groups where leader_account_id=v_session.account_id and active for update;
  if v_session.id is null or v_group.id is null or p_claim_hash !~ '^[a-f0-9]{64}$' or not exists(select 1 from public.group_members where group_id=v_group.id and email=lower(trim(p_target_email)) and active and member_role='MEMBER') then return jsonb_build_object('outcome','FORBIDDEN'); end if;
  update public.leader_transfers set status='EXPIRED' where group_id=v_group.id and status='PENDING' and expires_at<=clock_timestamp();
  insert into public.leader_transfers(group_id,requested_by,target_email,claim_hash) values(v_group.id,v_session.account_id,lower(trim(p_target_email)),p_claim_hash) returning id into v_id;
  perform public.record_audit_event(v_session.account_id,null,v_session.context_key,'SERVER',null,null,'leader-transfer','CREATE','', 'SUCCESS',jsonb_build_object('transfer_id',v_id,'group_id',v_group.id));
  return jsonb_build_object('outcome','PENDING','transferId',v_id,'expiresAt',clock_timestamp()+interval '48 hours');
end $$;

create or replace function public.claim_leader_transfer_from_proof(p_transfer_id uuid,p_proof_id uuid,p_proof_hash text)
returns text language plpgsql security definer set search_path=public,pg_temp as $$
declare v_transfer public.leader_transfers%rowtype; v_proof public.verified_login_proofs%rowtype; v_group public.groups%rowtype; v_target public.accounts%rowtype; v_old uuid;
begin
  select * into v_transfer from public.leader_transfers where id=p_transfer_id for update;
  select * into v_proof from public.verified_login_proofs where id=p_proof_id for update;
  if v_transfer.id is null or v_transfer.status<>'PENDING' or v_transfer.expires_at<=clock_timestamp() then update public.leader_transfers set status='EXPIRED' where id=p_transfer_id and status='PENDING'; return 'TRANSFER_STALE'; end if;
  if v_proof.id is null or v_proof.consumed_at is not null or v_proof.expires_at<=clock_timestamp() or v_proof.proof_hash<>p_proof_hash or v_proof.email<>v_transfer.target_email then return 'FORBIDDEN'; end if;
  select * into v_group from public.groups where id=v_transfer.group_id for update; v_old:=v_group.leader_account_id;
  select * into v_target from public.accounts where email=v_proof.email;
  if v_target.id is null then insert into public.accounts(auth_user_id,email) values(gen_random_uuid(),v_proof.email) returning * into v_target; insert into public.authority_epochs(account_id) values(v_target.id); end if;
  update public.groups set leader_account_id=v_target.id where id=v_group.id;
  update public.group_members set member_role=case when email=v_transfer.target_email then 'LEADER' when member_role='LEADER' then 'MEMBER' else member_role end where group_id=v_group.id;
  update public.role_assignments set active=false where account_id=v_old and role='GROUP_LEADER' and context_key='group:'||v_group.id;
  insert into public.role_assignments(account_id,role,context_key) values(v_target.id,'GROUP_LEADER','group:'||v_group.id) on conflict(account_id,role,context_key) do update set active=true;
  perform public.bump_authority_epoch(v_old); perform public.bump_authority_epoch(v_target.id);
  update public.leader_transfers set status='CLAIMED',claimed_at=clock_timestamp() where id=v_transfer.id;
  update public.verified_login_proofs set consumed_at=clock_timestamp() where id=v_proof.id;
  perform public.record_audit_event(v_target.id,v_old,'group:'||v_group.id,'OTP',null,null,'leader-transfer','CLAIM','', 'SUCCESS',jsonb_build_object('transfer_id',v_transfer.id));
  return 'CLAIMED';
end $$;
revoke all on function public.create_leader_transfer(text,text,text),public.claim_leader_transfer_from_proof(uuid,uuid,text) from public;
grant execute on function public.create_leader_transfer(text,text,text),public.claim_leader_transfer_from_proof(uuid,uuid,text) to service_role;
