create table if not exists public.ak27_push_subscriptions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  endpoint text not null unique,
  p256dh text not null,
  auth_secret text not null,
  user_agent text,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  last_seen_at timestamptz not null default now(),
  constraint ak27_push_endpoint_https check (endpoint ~ '^https://'),
  constraint ak27_push_endpoint_length check (char_length(endpoint) between 20 and 2048),
  constraint ak27_push_p256dh_length check (char_length(p256dh) between 20 and 200),
  constraint ak27_push_auth_length check (char_length(auth_secret) between 8 and 100),
  constraint ak27_push_user_agent_length check (user_agent is null or char_length(user_agent) <= 500)
);

create index if not exists ak27_push_subscriptions_user_active_idx
  on public.ak27_push_subscriptions (user_id, is_active);

alter table public.ak27_push_subscriptions enable row level security;

revoke all on public.ak27_push_subscriptions from public, anon, authenticated;
grant select, insert, update, delete on public.ak27_push_subscriptions to authenticated;

drop policy if exists ak27_push_subscriptions_select_own on public.ak27_push_subscriptions;
create policy ak27_push_subscriptions_select_own
  on public.ak27_push_subscriptions for select to authenticated
  using (user_id = (select auth.uid()));

drop policy if exists ak27_push_subscriptions_insert_own on public.ak27_push_subscriptions;
create policy ak27_push_subscriptions_insert_own
  on public.ak27_push_subscriptions for insert to authenticated
  with check (user_id = (select auth.uid()));

drop policy if exists ak27_push_subscriptions_update_own on public.ak27_push_subscriptions;
create policy ak27_push_subscriptions_update_own
  on public.ak27_push_subscriptions for update to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

drop policy if exists ak27_push_subscriptions_delete_own on public.ak27_push_subscriptions;
create policy ak27_push_subscriptions_delete_own
  on public.ak27_push_subscriptions for delete to authenticated
  using (user_id = (select auth.uid()));

comment on table public.ak27_push_subscriptions is
  'Private browser/Android Web Push subscriptions, one row per registered device endpoint. Access restricted to the owning authenticated user and trusted server-side functions.';
