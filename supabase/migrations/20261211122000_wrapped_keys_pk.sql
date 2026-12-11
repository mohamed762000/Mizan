-- Give wrapped_keys a primary key (Supabase performance advisor).
alter table public.wrapped_keys
  add column id bigint generated always as identity primary key;
