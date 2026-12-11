-- Move the membership helper out of the exposed API schema so it cannot be
-- called as /rest/v1/rpc/is_active_member. Policies reference the function
-- by OID, so they keep working after the move.
create schema if not exists private;
revoke all on schema private from public, anon;
grant usage on schema private to authenticated;

alter function public.is_active_member(uuid) set schema private;
