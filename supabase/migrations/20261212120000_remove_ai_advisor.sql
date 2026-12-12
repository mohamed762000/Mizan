-- "Ask the AI assistant" was removed from the app (ADR 0006).
drop function if exists public.ai_take_quota(integer);
drop table if exists private.ai_usage;
