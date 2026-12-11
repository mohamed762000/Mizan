-- "Delete my cloud data" removes everything the server holds for the user
-- (store policy / privacy policy §5): the vault with all encrypted changes and
-- keys, the AI usage counter, and the anonymous identities of every device in
-- the vault. Works for a device that only used the AI advisor (no vault).

create or replace function public.delete_my_vault()
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  me uuid := auth.uid();
  vault uuid := private.caller_vault();
  members uuid[];
begin
  if me is null then
    raise exception 'not signed in' using errcode = '42501';
  end if;

  if vault is not null then
    select coalesce(array_agg(m.user_id), '{}') into members
    from public.vault_members m
    where m.vault_id = vault;
    delete from public.vaults where id = vault;
  else
    members := '{}';
  end if;

  -- Only anonymous identities are removed; they carry no personal data.
  delete from auth.users u
  where u.id = any (members || me)
    and u.is_anonymous;
end;
$$;

revoke all on function public.delete_my_vault() from public, anon;
grant execute on function public.delete_my_vault() to authenticated;
