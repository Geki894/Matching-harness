create or replace function public.apply_roster_import_component(
  p_admin_token_hash text,
  p_preview_id uuid,
  p_group_code text
) returns jsonb
language plpgsql security definer set search_path=public, pg_temp as $$
declare
  v_session public.app_sessions%rowtype; v_role public.role_assignments%rowtype;
  v_preview public.import_previews%rowtype; v_job public.import_jobs%rowtype;
  v_group public.groups%rowtype; v_code text := upper(trim(p_group_code));
  v_rows jsonb; v_count integer; v_leaders integer; v_hash text;
  v_previous_leader uuid; v_leader_email text; v_leader_account uuid;
begin
  select s.* into v_session from public.app_sessions s join public.authority_epochs e on e.account_id=s.account_id and e.epoch=s.authority_epoch
  where s.token_hash=p_admin_token_hash and s.revoked_at is null and s.idle_expires_at>clock_timestamp() and s.absolute_expires_at>clock_timestamp();
  select * into v_role from public.role_assignments where id=v_session.role_assignment_id and account_id=v_session.account_id and active;
  if v_session.id is null or v_role.role <> 'ADMIN' then return jsonb_build_object('outcome','FORBIDDEN'); end if;
  select * into v_preview from public.import_previews where id=p_preview_id for update;
  select * into v_job from public.import_jobs where id=v_preview.job_id;
  if v_preview.id is null or v_preview.expires_at <= clock_timestamp() then return jsonb_build_object('outcome','PREVIEW_EXPIRED'); end if;
  if exists (select 1 from jsonb_array_elements(coalesce(v_preview.preview->'issues','[]'::jsonb)) issue where coalesce(issue->>'groupCode','')=v_code) then
    insert into public.import_conflict_components(preview_id,group_code,outcome,detail) values(p_preview_id,v_code,'REJECTED','VALIDATION_ERROR') on conflict(preview_id,group_code) do nothing;
    return jsonb_build_object('outcome','VALIDATION_ERROR');
  end if;
  select jsonb_agg(row_data) into v_rows from jsonb_array_elements(v_preview.preview->'rows') row_data where row_data->>'group_code'=v_code;
  if v_rows is null then return jsonb_build_object('outcome','GROUP_NOT_IN_PREVIEW'); end if;
  if exists(select 1 from public.import_conflict_components where preview_id=p_preview_id and group_code=v_code and outcome='APPLIED') then return jsonb_build_object('outcome','ALREADY_APPLIED'); end if;
  perform pg_advisory_xact_lock(hashtextextended(v_code, 44));
  begin
    select * into v_group from public.groups where code=v_code for update;
    v_previous_leader := v_group.leader_account_id;
    if v_group.id is null then
      insert into public.groups(code,name,leader_account_id,active) values(v_code,'Nhóm '||v_code,null,true) returning * into v_group;
      v_previous_leader := null;
    else
      update public.groups set active=true where id=v_group.id returning * into v_group;
    end if;
    if v_job.import_mode='SNAPSHOT' then
      update public.group_members set active=false where group_id=v_group.id;
    end if;
    insert into public.group_members(group_id,email,full_name,member_role,member_student_id,active)
    select v_group.id, lower(trim(r.member_email)), r.member_full_name, r.member_role, r.member_student_id,
      case when v_job.import_mode='DELTA' and r.operation='DEACTIVATE' then false else true end
    from jsonb_to_recordset(v_rows) as r(operation text,member_student_id text,member_full_name text,member_role text,member_email text)
    on conflict(group_id,email) do update set full_name=excluded.full_name, member_role=excluded.member_role, member_student_id=excluded.member_student_id, active=excluded.active;
    select count(*), count(*) filter(where member_role='LEADER') into v_count,v_leaders from public.group_members where group_id=v_group.id and active;
    if v_count < 2 or v_leaders <> 1 then raise exception 'ROSTER_INVARIANT'; end if;
    select email into v_leader_email from public.group_members where group_id=v_group.id and active and member_role='LEADER';
    insert into public.accounts(auth_user_id,email) values(gen_random_uuid(),v_leader_email)
      on conflict(email) do update set email=excluded.email returning id into v_leader_account;
    insert into public.authority_epochs(account_id) values(v_leader_account) on conflict(account_id) do nothing;
    update public.groups set leader_account_id=v_leader_account where id=v_group.id;
    if v_previous_leader is distinct from v_leader_account then
      if v_previous_leader is not null then
        update public.role_assignments set active=false where account_id=v_previous_leader and role='GROUP_LEADER' and context_key='group:'||v_group.id;
        perform public.bump_authority_epoch(v_previous_leader);
      end if;
      perform public.bump_authority_epoch(v_leader_account);
    end if;
    insert into public.role_assignments(account_id,role,context_key) values(v_leader_account,'GROUP_LEADER','group:'||v_group.id)
      on conflict(account_id,role,context_key) do update set active=true;
    select encode(extensions.digest(coalesce(v_rows::text,''),'sha256'),'hex') into v_hash;
    insert into public.roster_revisions(group_id,content_hash) values(v_group.id,v_hash)
      on conflict(group_id) do update set revision=public.roster_revisions.revision+1, content_hash=excluded.content_hash, updated_at=clock_timestamp();
    insert into public.import_conflict_components(preview_id,group_code,outcome) values(p_preview_id,v_code,'APPLIED')
      on conflict(preview_id,group_code) do nothing;
  exception when others then
    insert into public.import_conflict_components(preview_id,group_code,outcome,detail) values(p_preview_id,v_code,'REJECTED','ROSTER_INVARIANT') on conflict(preview_id,group_code) do nothing;
    return jsonb_build_object('outcome','VALIDATION_ERROR');
  end;
  perform public.record_audit_event(v_session.account_id,null,v_role.context_key,'SERVER',null,null,'roster-import','APPLY_COMPONENT','', 'SUCCESS',jsonb_build_object('preview_id',p_preview_id,'group_code',v_code,'mode',v_job.import_mode,'leader_account_id',v_leader_account));
  return jsonb_build_object('outcome','APPLIED','groupCode',v_code);
end $$;

revoke all on function public.apply_roster_import_component(text,uuid,text) from public;
grant execute on function public.apply_roster_import_component(text,uuid,text) to service_role;
