create table if not exists public.ak27_push_preferences (
 user_id uuid primary key references auth.users(id) on delete cascade,
 marketplace boolean not null default true,
 purchases boolean not null default true,
 services boolean not null default true,
 account_updates boolean not null default true,
 billing boolean not null default true,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
alter table public.ak27_push_preferences enable row level security;
revoke all on public.ak27_push_preferences from public, anon;
grant select, insert, update on public.ak27_push_preferences to authenticated;
drop policy if exists "Users can read their own AK27 push preferences" on public.ak27_push_preferences;
create policy "Users can read their own AK27 push preferences" on public.ak27_push_preferences for select to authenticated using ((select auth.uid()) = user_id);
drop policy if exists "Users can create their own AK27 push preferences" on public.ak27_push_preferences;
create policy "Users can create their own AK27 push preferences" on public.ak27_push_preferences for insert to authenticated with check ((select auth.uid()) = user_id);
drop policy if exists "Users can update their own AK27 push preferences" on public.ak27_push_preferences;
create policy "Users can update their own AK27 push preferences" on public.ak27_push_preferences for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create or replace function public.ak27_dispatch_notification_push()
returns trigger language plpgsql security definer set search_path = ''
as $ak27$
declare
 dispatch_secret text;
 device_subscriptions jsonb;
 preference_row record;
 notification_category text;
 preference_enabled boolean;
begin
 notification_category := case
  when new.event_type ilike '%purchase%' or new.entity_type in ('purchase_request','purchase_dispute') then 'purchases'
  when new.event_type ilike '%service%' or new.entity_type = 'service_request' then 'services'
  when new.event_type ilike '%listing%' or new.event_type ilike '%message%' or new.event_type ilike '%report%' or new.entity_type in ('listing_message','listing_report') then 'marketplace'
  when new.event_type ilike '%subscription%' or new.event_type ilike '%payment%' or new.entity_type in ('subscription','payment') then 'billing'
  else 'account_updates'
 end;
 select p.marketplace,p.purchases,p.services,p.account_updates,p.billing into preference_row
 from public.ak27_push_preferences p where p.user_id=new.recipient_id;
 if found then
  preference_enabled := case notification_category
   when 'marketplace' then preference_row.marketplace
   when 'purchases' then preference_row.purchases
   when 'services' then preference_row.services
   when 'billing' then preference_row.billing
   else preference_row.account_updates
  end;
  if not preference_enabled then return new; end if;
 end if;
 select ds.decrypted_secret into dispatch_secret from vault.decrypted_secrets ds where ds.name='ak27_push_dispatch_secret' limit 1;
 if dispatch_secret is null or dispatch_secret='' then
  raise warning 'AK27 push dispatch secret is not configured in Vault';
  return new;
 end if;
 select coalesce(jsonb_agg(jsonb_build_object('endpoint',s.endpoint,'keys',jsonb_build_object('p256dh',s.p256dh,'auth',s.auth_secret))),'[]'::jsonb)
 into device_subscriptions from public.ak27_push_subscriptions s
 where s.user_id=new.recipient_id and s.is_active=true;
 if jsonb_array_length(device_subscriptions)=0 then return new; end if;
 perform net.http_post(
  url := 'https://jsarojhthjrzyltfwepr.supabase.co/functions/v1/ak27-push-dispatch',
  headers := jsonb_build_object('Content-Type','application/json','x-ak27-dispatch-secret',dispatch_secret),
  body := jsonb_build_object('notification',jsonb_build_object('id',new.id,'event_type',new.event_type,'title',left(new.title,100),'body',left(new.body,180),'entity_type',new.entity_type,'entity_id',new.entity_id),'subscriptions',device_subscriptions),
  timeout_milliseconds := 5000
 );
 return new;
end;
$ak27$;
revoke all on function public.ak27_dispatch_notification_push() from public, anon, authenticated;
