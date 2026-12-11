-- MIZAN sync foundation: a "blind" store for end-to-end encrypted data.
--
-- The server only ever holds ciphertext, public keys and wrapped (encrypted)
-- keys. Account names, amounts and categories are encrypted on the device
-- before upload (Phase 0 §6.3). Supabase does not provide E2EE by itself.
--
-- Identity: Supabase anonymous sign-in (no email/password, PRD §18). Each
-- device is an auth user that is a member of one vault.

create table public.vaults (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  current_key_epoch integer not null default 1 check (current_key_epoch >= 1),
  -- X25519 public key derived from the user's recovery key.
  recovery_public_key bytea not null check (octet_length(recovery_public_key) = 32)
);

create table public.vault_members (
  vault_id uuid not null references public.vaults (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade,
  device_public_key bytea not null check (octet_length(device_public_key) = 32),
  status text not null default 'active' check (status in ('active', 'revoked')),
  added_at timestamptz not null default now(),
  revoked_at timestamptz,
  primary key (vault_id, user_id),
  check ((status = 'revoked') = (revoked_at is not null))
);

-- A device belongs to at most one active vault.
create unique index vault_members_one_active_vault
  on public.vault_members (user_id) where status = 'active';

-- The vault key, encrypted ("wrapped") for each device and for the recovery key.
create table public.wrapped_keys (
  vault_id uuid not null references public.vaults (id) on delete cascade,
  key_epoch integer not null check (key_epoch >= 1),
  recipient_kind text not null check (recipient_kind in ('device', 'recovery')),
  recipient_id uuid,
  ciphertext bytea not null check (octet_length(ciphertext) between 48 and 512),
  created_at timestamptz not null default now(),
  check ((recipient_kind = 'device') = (recipient_id is not null)),
  unique nulls not distinct (vault_id, key_epoch, recipient_kind, recipient_id)
);

-- Append-only log of encrypted changes. op_id makes retries idempotent.
create table public.sync_ops (
  seq bigint generated always as identity primary key,
  vault_id uuid not null references public.vaults (id) on delete cascade,
  op_id uuid not null unique,
  author_id uuid not null default auth.uid(),
  key_epoch integer not null check (key_epoch >= 1),
  nonce bytea not null check (octet_length(nonce) = 24),
  ciphertext bytea not null check (octet_length(ciphertext) between 17 and 65536),
  created_at timestamptz not null default now()
);

create index sync_ops_vault_seq on public.sync_ops (vault_id, seq);
create index wrapped_keys_recipient on public.wrapped_keys (recipient_id) where recipient_id is not null;

-- Membership check used by every policy. SECURITY DEFINER so policies on
-- vault_members do not recurse; search_path pinned against hijacking.
create function public.is_active_member(target_vault uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.vault_members m
    where m.vault_id = target_vault
      and m.user_id = (select auth.uid())
      and m.status = 'active'
  );
$$;

alter table public.vaults enable row level security;
alter table public.vault_members enable row level security;
alter table public.wrapped_keys enable row level security;
alter table public.sync_ops enable row level security;

-- Nothing here is for signed-out callers.
revoke all on public.vaults, public.vault_members, public.wrapped_keys, public.sync_ops from anon;
revoke all on function public.is_active_member(uuid) from public, anon;
grant execute on function public.is_active_member(uuid) to authenticated;

create policy "members read their vault"
  on public.vaults for select to authenticated
  using (public.is_active_member(id));

create policy "members read vault membership"
  on public.vault_members for select to authenticated
  using (public.is_active_member(vault_id));

create policy "devices read their own wrapped key"
  on public.wrapped_keys for select to authenticated
  using (recipient_id = (select auth.uid()) and public.is_active_member(vault_id));

create policy "members read vault ops"
  on public.sync_ops for select to authenticated
  using (public.is_active_member(vault_id));

create policy "members append their own ops"
  on public.sync_ops for insert to authenticated
  with check (author_id = (select auth.uid()) and public.is_active_member(vault_id));

-- No update/delete policies: ops are append-only, and vault/member/key
-- changes go through the functions below (more arrive with pairing in Phase 6).

-- Creates a vault with the calling device as its first member.
create function public.create_vault(
  recovery_public_key bytea,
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

  insert into public.vaults (recovery_public_key)
  values (create_vault.recovery_public_key)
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

revoke all on function public.create_vault(bytea, bytea, bytea, bytea) from public, anon;
grant execute on function public.create_vault(bytea, bytea, bytea, bytea) to authenticated;

comment on table public.sync_ops is 'E2EE change log. Ciphertext only; the server cannot read it.';
