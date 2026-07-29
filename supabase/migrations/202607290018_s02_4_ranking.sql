alter table public.matching_suggestions add column candidate_profile_id uuid references public.professional_profiles(id);
alter table public.matching_suggestions add column evaluated_at timestamptz;
alter table public.matching_suggestions add column relevance text check (relevance in ('RELEVANT','NOT_RELEVANT'));
alter table public.matching_suggestions add column evaluation_note text;
create unique index matching_suggestions_request_profile_unique on public.matching_suggestions(request_id,candidate_profile_id) where candidate_profile_id is not null;

create or replace function public.refresh_matching_suggestions(p_token_hash text,p_request_id uuid)
returns jsonb language plpgsql security definer set search_path=public,pg_temp as $$
declare v_group uuid; v public.matching_requests%rowtype; v_domain text; v_type text; v_count integer;
begin
 v_group:=public.authorized_group_for_session(p_token_hash);
 select * into v from public.matching_requests where id=p_request_id for update;
 if v_group is null or v.id is null or v.group_id<>v_group or v.status<>'PENDING_SELECTION' then return jsonb_build_object('outcome','FORBIDDEN'); end if;
 select domain_code,requested_participant_type into v_domain,v_type from public.projects where id=v.project_id;
 delete from public.matching_suggestions where request_id=v.id and candidate_profile_id is not null and relevance is null;
 insert into public.matching_suggestions(request_id,candidate_profile_id,candidate_name,candidate_type,fit_score,explanation)
 select v.id,p.id,p.display_name,case when p.profile_type='MENTOR' then 'Mentor' else 'Nhà đầu tư' end,
   case when exists(select 1 from public.profile_taxonomy pt where pt.profile_id=p.id and pt.taxonomy_code=v_domain) then 100 else 70 end,
   case when exists(select 1 from public.profile_taxonomy pt where pt.profile_id=p.id and pt.taxonomy_code=v_domain) then 'Phù hợp theo lĩnh vực '||v_domain else 'Phù hợp theo loại người cần gặp' end
 from public.professional_profiles p
 where p.active and p.accepting_requests and p.profile_type=v_type
 order by case when exists(select 1 from public.profile_taxonomy pt where pt.profile_id=p.id and pt.taxonomy_code=v_domain) then 0 else 1 end,p.display_name,p.id
 limit 5;
 select count(*) into v_count from public.matching_suggestions where request_id=v.id and candidate_profile_id is not null;
 if v_count=0 then update public.matching_requests set status='WAITLISTED',updated_at=clock_timestamp(),version=version+1 where id=v.id; return jsonb_build_object('outcome','WAITLISTED'); end if;
 perform public.record_audit_event(null,null,'group','SERVER',null,null,'matching','REFRESH_SUGGESTIONS','', 'SUCCESS',jsonb_build_object('request_id',v.id,'count',v_count));
 return jsonb_build_object('outcome','RANKED','count',v_count);
end $$;

create or replace function public.evaluate_matching_suggestion(p_token_hash text,p_suggestion_id uuid,p_relevance text,p_note text default null)
returns text language plpgsql security definer set search_path=public,pg_temp as $$
declare v_group uuid; v public.matching_suggestions%rowtype; v_request public.matching_requests%rowtype;
begin
 v_group:=public.authorized_group_for_session(p_token_hash); select * into v from public.matching_suggestions where id=p_suggestion_id for update; select * into v_request from public.matching_requests where id=v.request_id;
 if v_group is null or v.id is null or v_request.group_id<>v_group or v.evaluated_at is not null or p_relevance not in ('RELEVANT','NOT_RELEVANT') then return 'EVALUATION_INVALID'; end if;
 update public.matching_suggestions set relevance=p_relevance,evaluation_note=nullif(left(trim(coalesce(p_note,'')),500),''),evaluated_at=clock_timestamp(),tried=(p_relevance='RELEVANT') where id=v.id;
 return 'EVALUATED';
end $$;
revoke all on function public.refresh_matching_suggestions(text,uuid),public.evaluate_matching_suggestion(text,uuid,text,text) from public;
grant execute on function public.refresh_matching_suggestions(text,uuid),public.evaluate_matching_suggestion(text,uuid,text,text) to service_role;
