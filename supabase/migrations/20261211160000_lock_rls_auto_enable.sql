-- rls_auto_enable() backs the ensure_rls event trigger (turns on RLS for new
-- tables). Event triggers run as the DDL owner, so the API roles never need
-- to call it: remove it from the public API. Verified: new tables still get
-- RLS enabled after this change.
revoke execute on function public.rls_auto_enable() from public, anon, authenticated;
