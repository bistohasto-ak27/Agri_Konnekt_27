-- Notify administrators when a professional provider profile is first registered.
-- Existing provider status-change notifications remain unchanged.
create or replace function public.ak27_notify_provider_verification()
returns trigger
language plpgsql
security definer
set search_path = ''
as $function$
begin
  if tg_op = 'INSERT' then
    insert into public.ak27_notifications
      (recipient_id, actor_id, event_type, title, body, entity_type, entity_id)
    select au.user_id, new.user_id, 'professional_registration_submitted',
      'New professional registration',
      'A professional has registered and is awaiting verification. Open Professional Verification in the administrator dashboard.',
      'service_provider', new.id
    from public.admin_users au
    where au.user_id is distinct from new.user_id;

    return new;
  end if;

  if new.verification_status is distinct from old.verification_status
     and new.user_id is not null then
    insert into public.ak27_notifications
      (recipient_id, actor_id, event_type, title, body, entity_type, entity_id)
    values
      (new.user_id, null,
       case new.verification_status
         when 'verified' then 'provider_verification_verified'
         when 'rejected' then 'provider_verification_rejected'
         else 'provider_verification_pending'
       end,
       'Professional verification status updated',
       'Your professional verification status is now: ' ||
         replace(new.verification_status, '_', ' ') ||
         '. Sign in to AK27 to view your profile status.',
       'provider_verification', new.id);
  end if;

  return new;
end;
$function$;

drop trigger if exists ak27_notify_provider_registration on public.service_providers;
create trigger ak27_notify_provider_registration
after insert on public.service_providers
for each row execute function public.ak27_notify_provider_verification();

revoke all on function public.ak27_notify_provider_verification() from public, anon, authenticated;
