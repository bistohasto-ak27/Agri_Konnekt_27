-- Permit the existing administrator-only verification RPC to update provider status.
-- Authenticated non-admin users remain unable to change verification_status.
create or replace function public.protect_provider_verification()
returns trigger
language plpgsql
set search_path = ''
as $function$
begin
  if auth.uid() is not null then
    if tg_op = 'INSERT' then
      new.verification_status := 'pending';
    elsif new.verification_status is distinct from old.verification_status
      and not exists (
        select 1 from public.admin_users au
        where au.user_id = (select auth.uid())
      ) then
      raise exception 'Only authorised administrators can change verification status.';
    end if;
  end if;
  return new;
end;
$function$;
