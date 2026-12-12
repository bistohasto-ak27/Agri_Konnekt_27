alter table public.ak27_push_subscriptions
  drop constraint if exists ak27_push_subscriptions_endpoint_key;

alter table public.ak27_push_subscriptions
  add constraint ak27_push_subscriptions_user_endpoint_key unique (user_id, endpoint);
