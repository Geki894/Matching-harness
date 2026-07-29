create or replace function public.read_matching_suggestions_for_group(p_token_hash text,p_request_id uuid)
returns jsonb language plpgsql security definer set search_path=public,pg_temp as $$
declare v_group uuid; v_request public.matching_requests%rowtype;
begin
  v_group:=public.authorized_group_for_session(p_token_hash);
  select * into v_request from public.matching_requests where id=p_request_id;
  if v_group is null or v_request.id is null or v_request.group_id<>v_group then
    return jsonb_build_object('outcome','FORBIDDEN','candidates','[]'::jsonb);
  end if;
  return jsonb_build_object('outcome','OK','candidates',coalesce((
    select jsonb_agg(jsonb_build_object('id',s.id,'name',s.candidate_name,'type',s.candidate_type,'fitScore',s.fit_score,'explanation',s.explanation) order by s.fit_score desc,s.candidate_name)
    from public.matching_suggestions s where s.request_id=v_request.id and s.candidate_profile_id is not null
  ),'[]'::jsonb));
end $$;

revoke all on function public.read_matching_suggestions_for_group(text,uuid) from public;
grant execute on function public.read_matching_suggestions_for_group(text,uuid) to service_role;
