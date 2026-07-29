-- Trust-root ownership is only reachable through SECURITY DEFINER RPCs.
-- Browser and direct service-role table access remain fail-closed.
alter table public.trust_root_state enable row level security;
alter table public.trust_root_state force row level security;

revoke all on public.trust_root_state from anon, authenticated, service_role;
