-- Fair-use limit for the AI advisor (D12: 20 questions a day per device).
-- Counts only; no question text or financial data is stored.
create table private.ai_usage (
  user_id uuid not null references auth.users (id) on delete cascade,
  day date not null default (now() at time zone 'utc')::date,
  count integer not null default 0 check (count >= 0),
  primary key (user_id, day)
);

alter table private.ai_usage enable row level security;
revoke all on private.ai_usage from public, anon, authenticated;

-- Takes one question from today's allowance. Returns the number left, or -1
-- when the allowance is used up. Callable only by signed-in devices, and
-- only for themselves (auth.uid()).
create function public.ai_take_quota(daily_limit integer default 20)
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  caller uuid := (select auth.uid());
  used integer;
begin
  if caller is null then
    raise exception 'not authenticated' using errcode = '28000';
  end if;
  if daily_limit < 1 or daily_limit > 20 then
    daily_limit := 20;
  end if;
  insert into private.ai_usage (user_id, day, count)
  values (caller, (now() at time zone 'utc')::date, 1)
  on conflict (user_id, day) do update set count = private.ai_usage.count + 1
  returning count into used;
  if used > daily_limit then
    return -1;
  end if;
  return daily_limit - used;
end;
$$;

revoke all on function public.ai_take_quota(integer) from public, anon;
grant execute on function public.ai_take_quota(integer) to authenticated;
