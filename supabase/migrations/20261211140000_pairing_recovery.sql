-- Phase 6: device pairing, recovery, revocation, key rotation and deletion.
-- The server still only sees public keys, hashes and ciphertext.

-- Hash of a token derived from the recovery key, so a device holding the
-- recovery key can find its vault without knowing the vault id.
alter table public.vaults
  add column recovery_verifier bytea unique
    check (recovery_verifier is null or octet_length(recovery_verifier) = 32);

drop function if exists public.create_vault(bytea, bytea, bytea, bytea);

create function public.create_vault(
  recovery_public_key bytea,
  recovery_verifier bytea,
  device_public_key bytea,
  device_wrapped_key bytea,
  recovery_wrapped_key bytea
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  caller uuid := (select auth.uid());
  new_vault uuid;
begin
  if caller is null then
    raise exception 'not authenticated' using errcode = '28000';
  end if;
  if exists (select 1 from public.vault_members where user_id = caller and status = 'active') then
    raise exception 'device already belongs to a vault' using errcode = '23505';
  end if;

  insert into public.vaults (recovery_public_key, recovery_verifier)
  values (create_vault.recovery_public_key, create_vault.recovery_verifier)
  returning id into new_vault;

  insert into public.vault_members (vault_id, user_id, device_public_key)
  values (new_vault, caller, create_vault.device_public_key);

  insert into public.wrapped_keys (vault_id, key_epoch, recipient_kind, recipient_id, ciphertext)
  values
    (new_vault, 1, 'device', caller, device_wrapped_key),
    (new_vault, 1, 'recovery', null, recovery_wrapped_key);

  return new_vault;
end;
$$;

revoke all on function public.create_vault(bytea, bytea, bytea, bytea, bytea) from public, anon;
grant execute on function public.create_vault(bytea, bytea, bytea, bytea, bytea) to authenticated;

-- Pairing sessions live in the private schema; only the functions below touch them.
create table private.pairing_sessions (
  id uuid primary key default gen_random_uuid(),
  vault_id uuid not null references public.vaults (id) on delete cascade,
  created_by uuid not null,
  secret_hash bytea not null check (octet_length(secret_hash) = 32),
  joiner_id uuid,
  joiner_public_key bytea check (joiner_public_key is null or octet_length(joiner_public_key) = 32),
  expires_at timestamptz not null default now() + interval '5 minutes',
  approved_at timestamptz
);

revoke all on private.pairing_sessions from public, anon, authenticated;

create function private.caller_vault()
returns uuid
language sql
stable
security definer
set search_path = ''
as $$
  select m.vault_id from public.vault_members m
  where m.user_id = (select auth.uid()) and m.status = 'active';
$$;

revoke all on function private.caller_vault() from public, anon, authenticated;

-- Existing device: open a 5-minute pairing session.
create function public.start_pairing(secret_hash bytea)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  vault uuid := private.caller_vault();
  session uuid;
begin
  if vault is null then
    raise exception 'not a vault member' using errcode = '42501';
  end if;
  delete from private.pairing_sessions where expires_at < now();
  insert into private.pairing_sessions (vault_id, created_by, secret_hash)
  values (vault, (select auth.uid()), start_pairing.secret_hash)
  returning id into session;
  return session;
end;
$$;

-- New device: prove it scanned the code and hand over its public key.
create function public.join_pairing(session_id uuid, secret_hash bytea, device_public_key bytea)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  caller uuid := (select auth.uid());
  updated int;
begin
  if caller is null then
    raise exception 'not authenticated' using errcode = '28000';
  end if;
  if private.caller_vault() is not null then
    raise exception 'device already belongs to a vault' using errcode = '23505';
  end if;
  update private.pairing_sessions s
     set joiner_id = caller, joiner_public_key = join_pairing.device_public_key
   where s.id = join_pairing.session_id
     and s.secret_hash = join_pairing.secret_hash
     and s.expires_at > now()
     and s.joiner_id is null;
  get diagnostics updated = row_count;
  if updated = 0 then
    raise exception 'pairing code is invalid or expired' using errcode = '22023';
  end if;
end;
$$;

-- Existing device: read the joiner's public key to show the check code.
create function public.pairing_status(session_id uuid)
returns table (joiner_id uuid, joiner_public_key bytea, expires_at timestamptz)
language sql
security definer
set search_path = ''
as $$
  select s.joiner_id, s.joiner_public_key, s.expires_at
  from private.pairing_sessions s
  where s.id = pairing_status.session_id
    and s.created_by = (select auth.uid())
    and s.vault_id = private.caller_vault();
$$;

-- Existing device: after the person confirms the check code, add the new
-- device and give it every vault key, each sealed to its public key.
create function public.approve_pairing(session_id uuid, epochs integer[], ciphertexts bytea[])
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  s private.pairing_sessions%rowtype;
begin
  select * into s from private.pairing_sessions p
   where p.id = approve_pairing.session_id
     and p.created_by = (select auth.uid())
     and p.vault_id = private.caller_vault()
     and p.expires_at > now()
     and p.joiner_id is not null
     and p.approved_at is null
   for update;
  if not found then
    raise exception 'pairing session is not ready' using errcode = '22023';
  end if;
  if coalesce(array_length(epochs, 1), 0) = 0 or array_length(epochs, 1) <> array_length(ciphertexts, 1) then
    raise exception 'keys are missing' using errcode = '22023';
  end if;

  insert into public.vault_members (vault_id, user_id, device_public_key)
  values (s.vault_id, s.joiner_id, s.joiner_public_key)
  on conflict (vault_id, user_id) do update
    set status = 'active', revoked_at = null, device_public_key = excluded.device_public_key;

  insert into public.wrapped_keys (vault_id, key_epoch, recipient_kind, recipient_id, ciphertext)
  select s.vault_id, e, 'device', s.joiner_id, c
  from unnest(epochs, ciphertexts) as k(e, c)
  on conflict (vault_id, key_epoch, recipient_kind, recipient_id) do update set ciphertext = excluded.ciphertext;

  update private.pairing_sessions set approved_at = now() where id = s.id;
end;
$$;

-- Device with the recovery key: join the vault and get the recovery-wrapped keys.
create function public.recover_vault(recovery_token bytea, device_public_key bytea)
returns table (vault_id uuid, key_epoch integer, ciphertext bytea)
language plpgsql
security definer
set search_path = ''
as $$
#variable_conflict use_column
declare
  caller uuid := (select auth.uid());
  vault uuid;
begin
  if caller is null then
    raise exception 'not authenticated' using errcode = '28000';
  end if;
  if private.caller_vault() is not null then
    raise exception 'device already belongs to a vault' using errcode = '23505';
  end if;
  select v.id into vault from public.vaults v
   where v.recovery_verifier = extensions.digest(recover_vault.recovery_token, 'sha256');
  if vault is null then
    raise exception 'recovery key not recognized' using errcode = '22023';
  end if;
  insert into public.vault_members (vault_id, user_id, device_public_key)
  values (vault, caller, recover_vault.device_public_key)
  on conflict (vault_id, user_id) do update
    set status = 'active', revoked_at = null, device_public_key = excluded.device_public_key;
  return query
    select w.vault_id, w.key_epoch, w.ciphertext
    from public.wrapped_keys w
    where w.vault_id = vault and w.recipient_kind = 'recovery'
    order by w.key_epoch;
end;
$$;

-- A member stores keys sealed to its own public key (after recovery).
create function public.store_my_keys(epochs integer[], ciphertexts bytea[])
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  vault uuid := private.caller_vault();
begin
  if vault is null then
    raise exception 'not a vault member' using errcode = '42501';
  end if;
  insert into public.wrapped_keys (vault_id, key_epoch, recipient_kind, recipient_id, ciphertext)
  select vault, e, 'device', (select auth.uid()), c
  from unnest(epochs, ciphertexts) as k(e, c)
  on conflict (vault_id, key_epoch, recipient_kind, recipient_id) do update set ciphertext = excluded.ciphertext;
end;
$$;

-- Remove a device. The caller then rotates the vault key.
create function public.revoke_member(member_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  vault uuid := private.caller_vault();
begin
  if vault is null then
    raise exception 'not a vault member' using errcode = '42501';
  end if;
  update public.vault_members
     set status = 'revoked', revoked_at = now()
   where vault_id = vault and user_id = revoke_member.member_id and status = 'active';
  delete from public.wrapped_keys
   where vault_id = vault and recipient_kind = 'device' and recipient_id = revoke_member.member_id;
end;
$$;

-- New vault key epoch, sealed to every remaining device and the recovery key.
create function public.rotate_vault_key(
  new_epoch integer,
  recipients uuid[],
  ciphertexts bytea[],
  recovery_ciphertext bytea
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  vault uuid := private.caller_vault();
  current_epoch integer;
begin
  if vault is null then
    raise exception 'not a vault member' using errcode = '42501';
  end if;
  select v.current_key_epoch into current_epoch from public.vaults v where v.id = vault for update;
  if new_epoch <> current_epoch + 1 then
    raise exception 'key epoch changed, try again' using errcode = '40001';
  end if;
  if array_length(recipients, 1) <> array_length(ciphertexts, 1)
     or exists (
       select 1 from public.vault_members m
        where m.vault_id = vault and m.status = 'active' and not (m.user_id = any (recipients))
     ) then
    raise exception 'every active device needs the new key' using errcode = '22023';
  end if;
  insert into public.wrapped_keys (vault_id, key_epoch, recipient_kind, recipient_id, ciphertext)
  select vault, new_epoch, 'device', r, c
  from unnest(recipients, ciphertexts) as k(r, c)
  where exists (select 1 from public.vault_members m where m.vault_id = vault and m.user_id = r and m.status = 'active');
  insert into public.wrapped_keys (vault_id, key_epoch, recipient_kind, recipient_id, ciphertext)
  values (vault, new_epoch, 'recovery', null, recovery_ciphertext);
  update public.vaults set current_key_epoch = new_epoch where id = vault;
end;
$$;

-- Delete everything stored in the cloud for this vault (store policies).
create function public.delete_my_vault()
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  vault uuid := private.caller_vault();
begin
  if vault is null then
    raise exception 'not a vault member' using errcode = '42501';
  end if;
  delete from public.vaults where id = vault;
end;
$$;

revoke all on function public.start_pairing(bytea) from public, anon;
revoke all on function public.join_pairing(uuid, bytea, bytea) from public, anon;
revoke all on function public.pairing_status(uuid) from public, anon;
revoke all on function public.approve_pairing(uuid, integer[], bytea[]) from public, anon;
revoke all on function public.recover_vault(bytea, bytea) from public, anon;
revoke all on function public.store_my_keys(integer[], bytea[]) from public, anon;
revoke all on function public.revoke_member(uuid) from public, anon;
revoke all on function public.rotate_vault_key(integer, uuid[], bytea[], bytea) from public, anon;
revoke all on function public.delete_my_vault() from public, anon;

grant execute on function public.start_pairing(bytea) to authenticated;
grant execute on function public.join_pairing(uuid, bytea, bytea) to authenticated;
grant execute on function public.pairing_status(uuid) to authenticated;
grant execute on function public.approve_pairing(uuid, integer[], bytea[]) to authenticated;
grant execute on function public.recover_vault(bytea, bytea) to authenticated;
grant execute on function public.store_my_keys(integer[], bytea[]) to authenticated;
grant execute on function public.revoke_member(uuid) to authenticated;
grant execute on function public.rotate_vault_key(integer, uuid[], bytea[], bytea) to authenticated;
grant execute on function public.delete_my_vault() to authenticated;
