-- Ordinary session projections are safe to invoke after the token has been
-- supplied; the security-definer functions still validate the token, epoch,
-- account and context before returning any identity data.
grant execute on function public.protected_identity_projection(text, uuid, text) to authenticated;
grant execute on function public.protected_session_mutation(text, uuid, text, integer) to authenticated;
