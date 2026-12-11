-- Security hardening (owner's checklist, 2026-12-12).
--
-- 1. RLS on every table, including private ones the API never exposes.
alter table private.pairing_sessions enable row level security;

-- 2. Least privilege on the exposed tables. RLS already blocks these writes
--    (there are no policies for them), but the grants are removed too so a
--    future policy mistake cannot open them. All writes except uploading
--    encrypted changes go through the SECURITY DEFINER functions, which check
--    the caller themselves.
revoke all on public.vaults, public.vault_members, public.wrapped_keys, public.sync_ops from anon;
revoke insert, update, delete, truncate, references, trigger
  on public.vaults, public.vault_members, public.wrapped_keys from authenticated;
revoke update, delete, truncate, references, trigger on public.sync_ops from authenticated;

-- 3. Return only what devices need: the recovery verifier is checked inside
--    recover_vault() and is never read by the app.
revoke select on public.vaults from authenticated;
grant select (id, created_at, current_key_epoch, recovery_public_key) on public.vaults to authenticated;
