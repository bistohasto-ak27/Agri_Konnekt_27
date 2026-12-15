create table public.ak27_push_subscriptions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  endpoint text not null check (endpoint ~ '^https://' and char_length(endpoint) <= 2048),
  p256dh text not null check (char_length(p256dh) between 1 and 200),
  auth_secret text not null check (char_length(auth_secret) between 1 and 100),
  user_agent text,
  is_active boolean not null default true,
  last_seen_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(user_id, endpoint)
);
create index ak27_push_subscriptions_active_user_idx
  on public.ak27_push_subscriptions (user_id, is_active);
alter table public.ak27_push_subscriptions enable row level security;
grant select, insert, update on public.ak27_push_subscriptions to authenticated;
create policy "Users view own push devices"
on public.ak27_push_subscriptions for select to authenticated
using ((select auth.uid()) = user_id);
create policy "Users register own push devices"
on public.ak27_push_subscriptions for insert to authenticated
with check ((select auth.uid()) = user_id);
create policy "Users update own push devices"
on public.ak27_push_subscriptions for update to authenticated
using ((select auth.uid()) = user_id)
with check ((select auth.uid()) = user_id);