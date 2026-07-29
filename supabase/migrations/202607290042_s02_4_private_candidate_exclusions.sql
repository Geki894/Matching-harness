create table public.candidate_opt_outs (
  group_id uuid not null references public.groups(id) on delete cascade,
  candidate_profile_id uuid not null references public.professional_profiles(id) on delete cascade,
  expires_at timestamptz not null,
  created_at timestamptz not null default clock_timestamp(),
  primary key (group_id, candidate_profile_id),
  check (expires_at > created_at)
);

create table public.profile_matching_sanctions (
  id uuid primary key default gen_random_uuid(),
  candidate_profile_id uuid not null references public.professional_profiles(id) on delete cascade,
  effective_from timestamptz not null default clock_timestamp(),
  effective_until timestamptz,
  created_at timestamptz not null default clock_timestamp(),
  check (effective_until is null or effective_until > effective_from)
);

create index candidate_opt_outs_active_lookup
  on public.candidate_opt_outs(group_id, candidate_profile_id, expires_at);
create index profile_matching_sanctions_active_lookup
  on public.profile_matching_sanctions(candidate_profile_id, effective_from, effective_until);

alter table public.candidate_opt_outs enable row level security;
alter table public.candidate_opt_outs force row level security;
alter table public.profile_matching_sanctions enable row level security;
alter table public.profile_matching_sanctions force row level security;
revoke all on public.candidate_opt_outs, public.profile_matching_sanctions from anon, authenticated, service_role;

create or replace function public.refresh_matching_suggestions(p_token_hash text,p_request_id uuid)
returns jsonb language plpgsql security definer set search_path=public,pg_temp as $$
declare v_group uuid; v public.matching_requests%rowtype; v_domain text; v_type text; v_count integer;
begin
 v_group:=public.authorized_group_for_session(p_token_hash); select * into v from public.matching_requests where id=p_request_id for update;
 if v_group is null or v.id is null or v.group_id<>v_group or v.status<>'PENDING_SELECTION' then return jsonb_build_object('outcome','FORBIDDEN'); end if;
 select domain_code,requested_participant_type into v_domain,v_type from public.projects where id=v.project_id;
 delete from public.matching_suggestions where request_id=v.id and candidate_profile_id is not null and relevance is null;
 insert into public.matching_suggestions(request_id,candidate_profile_id,candidate_name,candidate_type,fit_score,explanation)
 select v.id,p.id,p.display_name,case when p.profile_type='MENTOR' then 'Mentor' else 'Nhà đầu tư' end,
   case when exists(select 1 from public.profile_taxonomy pt where pt.profile_id=p.id and pt.taxonomy_code=v_domain) then 100 else 70 end,
   case when exists(select 1 from public.profile_taxonomy pt where pt.profile_id=p.id and pt.taxonomy_code=v_domain) then 'Phù hợp theo lĩnh vực '||v_domain else 'Phù hợp theo loại người cần gặp' end
 from public.professional_profiles p
 join public.groups g on g.id=v_group
 where p.active and p.accepting_requests and p.profile_type=v_type
   and p.account_id <> g.leader_account_id
   and not exists(select 1 from public.candidate_cooldowns c where c.group_id=v_group and c.candidate_profile_id=p.id and c.expires_at>clock_timestamp())
   and not exists(select 1 from public.candidate_opt_outs o where o.group_id=v_group and o.candidate_profile_id=p.id and o.expires_at>clock_timestamp())
   and not exists(select 1 from public.profile_matching_sanctions s where s.candidate_profile_id=p.id and s.effective_from<=clock_timestamp() and (s.effective_until is null or s.effective_until>clock_timestamp()))
   and not exists(select 1 from public.matching_suggestions ms where ms.request_id=v.id and ms.candidate_profile_id=p.id and ms.tried)
 order by case when exists(select 1 from public.profile_taxonomy pt where pt.profile_id=p.id and pt.taxonomy_code=v_domain) then 0 else 1 end,p.display_name,p.id limit 5;
 select count(*) into v_count from public.matching_suggestions where request_id=v.id and candidate_profile_id is not null and relevance is null;
 if v_count=0 then
   update public.matching_requests set status='WAITLISTED',updated_at=clock_timestamp(),version=version+1 where id=v.id;
   insert into public.matching_waitlists(request_id,group_id,expires_at) values(v.id,v_group,clock_timestamp()+interval '14 days') on conflict(request_id) do update set expires_at=excluded.expires_at,closed_at=null,close_reason=null;
   return jsonb_build_object('outcome','WAITLISTED','expiresAt',clock_timestamp()+interval '14 days');
 end if;
 return jsonb_build_object('outcome','RANKED','count',v_count);
end $$;

revoke all on function public.refresh_matching_suggestions(text,uuid) from public;
grant execute on function public.refresh_matching_suggestions(text,uuid) to service_role;
