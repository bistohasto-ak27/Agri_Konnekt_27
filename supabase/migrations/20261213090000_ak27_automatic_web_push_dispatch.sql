create extension if not exists pg_net;

create or replace function public.ak27_dispatch_notification_push()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  dispatch_secret text;
  device_subscriptions jsonb;
begin
  select ds.decrypted_secret
    into dispatch_secret
    from vault.decrypted_secrets as ds
   where ds.name = 'ak27_push_dispatch_secret'
   limit 1;

  if dispatch_secret is null or dispatch_secret = '' then
    raise warning 'AK27 push dispatch secret is not configured in Vault';
    return new;
  end if;

  select coalesce(
    jsonb_agg(
      jsonb_build_object(
        'endpoint', s.endpoint,
        'keys', jsonb_build_object('p256dh', s.p256dh, 'auth', s.auth_secret)
      )
    ),
    '[]'::jsonb
  )
    into device_subscriptions
    from public.ak27_push_subscriptions as s
   where s.user_id = new.recipient_id
     and s.is_active = true;

  if jsonb_array_length(device_subscriptions) = 0 then
    return new;
  end if;

  perform net.http_post(
    url := 'https://jsarojhthjrzyltfwepr.supabase.co/functions/v1/ak27-push-dispatch',
    headers := jsonb_build_object(
      'Content-Type', 'application/json',
      'x-ak27-dispatch-secret', dispatch_secret
    ),
    body := jsonb_build_object(
      'notification', jsonb_build_object(
        'id', new.id,
        'event_type', new.event_type,
        'title', left(new.title, 100),
        'body', left(new.body, 180),
        'entity_type', new.entity_type,
        'entity_id', new.entity_id
      ),
      'subscriptions', device_subscriptions
    ),
    timeout_milliseconds := 5000
  );

  return new;
end;
$$;

drop trigger if exists ak27_notification_push_dispatch on public.ak27_notifications;
create trigger ak27_notification_push_dispatch
after insert on public.ak27_notifications
for each row
execute function public.ak27_dispatch_notification_push();

revoke all on function public.ak27_dispatch_notification_push() from public, anon, authenticated;
