create table public.slot_selection_sets (
  id uuid primary key default gen_random_uuid(),
  request_id uuid not null unique references public.matching_requests(id) on delete cascade,
  group_id uuid not null references public.groups(id),
  schedule_version_id uuid not null references public.schedule_versions(id),
  state text not null default 'MUTABLE' check (state in ('MUTABLE','FROZEN','EXPIRED')),
  version integer not null default 1 check (version > 0),
  content_hash text not null default encode(extensions.digest('', 'sha256'), 'hex'),
  idle_expires_at timestamptz not null default (clock_timestamp() + interval '24 hours'),
  absolute_expires_at timestamptz not null default (clock_timestamp() + interval '7 days'),
  created_at timestamptz not null default clock_timestamp(),
  updated_at timestamptz not null default clock_timestamp()
);
create table public.slot_selection_items (
  selection_set_id uuid not null references public.slot_selection_sets(id) on delete cascade,
  slot_version_id uuid not null references public.slot_versions(id),
  primary key(selection_set_id, slot_version_id)
);
alter table public.slot_selection_sets enable row level security; alter table public.slot_selection_sets force row level security;
alter table public.slot_selection_items enable row level security; alter table public.slot_selection_items force row level security;
revoke all on public.slot_selection_sets, public.slot_selection_items from anon, authenticated, service_role;

create or replace function public.rehash_slot_selection_set(p_set_id uuid)
returns text language sql security definer set search_path=public,pg_temp as $$
 select encode(extensions.digest(coalesce(string_agg(slot_version_id::text,',' order by slot_version_id::text),''),'sha256'),'hex')
 from public.slot_selection_items where selection_set_id=p_set_id;
$$;

create or replace function public.create_slot_selection_set(p_token_hash text,p_request_id uuid)
returns jsonb language plpgsql security definer set search_path=public,pg_temp as $$
declare v_group uuid; v_request public.matching_requests%rowtype; v_schedule uuid; v_set public.slot_selection_sets%rowtype;
begin
 v_group:=public.authorized_group_for_session(p_token_hash);
 select * into v_request from public.matching_requests where id=p_request_id for update;
 if v_group is null or v_request.id is null or v_request.group_id<>v_group or v_request.status<>'DRAFT' then return jsonb_build_object('outcome','FORBIDDEN'); end if;
 select id into v_schedule from public.schedule_versions where active;
 insert into public.slot_selection_sets(request_id,group_id,schedule_version_id) values(p_request_id,v_group,v_schedule)
 on conflict(request_id) do update set updated_at=public.slot_selection_sets.updated_at returning * into v_set;
 return jsonb_build_object('outcome','CREATED','selectionSetId',v_set.id,'version',v_set.version,'contentHash',v_set.content_hash);
end $$;

create or replace function public.update_slot_selection_set(p_token_hash text,p_set_id uuid,p_expected_version integer,p_add uuid[],p_remove uuid[])
returns jsonb language plpgsql security definer set search_path=public,pg_temp as $$
declare v_group uuid; v public.slot_selection_sets%rowtype; v_hash text;
begin
 v_group:=public.authorized_group_for_session(p_token_hash);
 select * into v from public.slot_selection_sets where id=p_set_id for update;
 if v_group is null or v.id is null or v.group_id<>v_group or v.state<>'MUTABLE' or v.version<>p_expected_version or clock_timestamp()>=v.idle_expires_at or clock_timestamp()>=v.absolute_expires_at or coalesce(cardinality(p_add),0)+coalesce(cardinality(p_remove),0)>100 then return jsonb_build_object('outcome','STALE_OR_INVALID'); end if;
 if exists(select 1 from unnest(coalesce(p_add,array[]::uuid[])) x where not exists(select 1 from public.slot_versions s where s.id=x and s.schedule_version_id=v.schedule_version_id and s.active)) then return jsonb_build_object('outcome','STALE_OR_INVALID'); end if;
 insert into public.slot_selection_items(selection_set_id,slot_version_id) select v.id,x from unnest(coalesce(p_add,array[]::uuid[])) x on conflict do nothing;
 delete from public.slot_selection_items where selection_set_id=v.id and slot_version_id=any(coalesce(p_remove,array[]::uuid[]));
 v_hash:=public.rehash_slot_selection_set(v.id);
 update public.slot_selection_sets set version=version+1,content_hash=v_hash,idle_expires_at=least(absolute_expires_at,clock_timestamp()+interval '24 hours'),updated_at=clock_timestamp() where id=v.id;
 return jsonb_build_object('outcome','UPDATED','version',v.version+1,'contentHash',v_hash);
end $$;
revoke all on function public.rehash_slot_selection_set(uuid),public.create_slot_selection_set(text,uuid),public.update_slot_selection_set(text,uuid,integer,uuid[],uuid[]) from public;
grant execute on function public.create_slot_selection_set(text,uuid),public.update_slot_selection_set(text,uuid,integer,uuid[],uuid[]) to service_role;
