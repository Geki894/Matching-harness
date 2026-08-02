-- Normalize internal role identifiers. User-facing labels remain Vietnamese in the web UI.
alter table public.role_assignments
  drop constraint if exists role_assignments_role_check;

update public.role_assignments
set role = case role
  when 'NHOM' then 'GROUP_LEADER'
  when 'NHA_DAU_TU' then 'INVESTOR'
  when 'QUAN_TRI' then 'ADMIN'
  else role
end;

alter table public.role_assignments
  add constraint role_assignments_role_check
  check (role in ('GROUP_LEADER', 'MENTOR', 'INVESTOR', 'ADMIN'));

-- Existing local databases have RPC definitions compiled with legacy role literals.
-- Recreate every public function after replacing those literals so the migration is
-- compatible with both a clean database and an already-seeded local database.
do $$
declare
  definition text;
begin
  for definition in
    select pg_get_functiondef(proc.oid)
    from pg_proc proc
    join pg_namespace namespace on namespace.oid = proc.pronamespace
    join pg_language language on language.oid = proc.prolang
    where namespace.nspname = 'public'
      and proc.prokind = 'f'
      and language.lanname in ('sql', 'plpgsql')
      and (
        pg_get_functiondef(proc.oid) like '%NHA_DAU_TU%'
        or pg_get_functiondef(proc.oid) like '%QUAN_TRI%'
        or pg_get_functiondef(proc.oid) like '%NHOM%'
        or pg_get_functiondef(proc.oid) like '%TRUST_ROOT%'
      )
  loop
    definition := replace(definition, 'NHA_DAU_TU', 'INVESTOR');
    definition := replace(definition, 'QUAN_TRI', 'ADMIN');
    definition := replace(definition, 'NHOM', 'GROUP_LEADER');
    definition := replace(definition, '''TRUST_ROOT''', '''ADMIN''');
    execute definition;
  end loop;
end
$$;
