-- AK27 multi-role member accounts
-- Adds a secure self-service RPC for adding Farmer, Buyer or Professional
-- to an existing authenticated account. Admin remains separately assigned.
-- Also makes subscription eligibility check membership-based for multi-role users.

create or replace function public.ak27_add_role(
  p_role text,
  p_professional_type text default null
)
returns boolean
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_user_id uuid := auth.uid();
begin
  if v_user_id is null then
    raise exception 'Authentication required';
  end if;

  if p_role not in ('farmer','buyer','professional') then
    raise exception 'Unsupported account role';
  end if;

  if p_role = 'professional' then
    if p_professional_type not in (
      'veterinary',
      'environmental_health_practitioner',
      'agricultural_extension',
      'livestock_specialist',
      'other'
    ) then
      raise exception 'Choose a valid professional speciality';
    end if;

    insert into public.user_roles (user_id, role)
    values (v_user_id, 'professional')
    on conflict (user_id, role) do nothing;

    insert into public.service_providers (user_id, provider_type, verification_status)
    values (v_user_id, p_professional_type, 'pending')
    on conflict (user_id) do nothing;
  else
    insert into public.user_roles (user_id, role)
    values (v_user_id, p_role)
    on conflict (user_id, role) do nothing;
  end if;

  return true;
end;
$function$;

revoke all on function public.ak27_add_role(text,text) from public;
revoke all on function public.ak27_add_role(text,text) from anon;
grant execute on function public.ak27_add_role(text,text) to authenticated;

create or replace function public.ak27_request_subscription(p_plan_id text)
returns uuid
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_plan public.ak27_plans%rowtype;
  v_id uuid;
begin
  select * into v_plan
  from public.ak27_plans
  where id = p_plan_id and active = true;

  if not found then
    raise exception 'Plan is unavailable';
  end if;

  if not exists (
    select 1
    from public.user_roles
    where user_id = (select auth.uid())
      and role = v_plan.eligible_role
  ) then
    raise exception 'This plan is not available for your account role';
  end if;

  if exists (
    select 1 from public.ak27_subscriptions
    where user_id = (select auth.uid()) and status = 'active'
  ) then
    raise exception 'You already have an active subscription';
  end if;

  if exists (
    select 1 from public.ak27_subscriptions
    where user_id = (select auth.uid())
      and plan_id = p_plan_id and status = 'pending_payment'
  ) then
    raise exception 'You already have a pending request for this plan';
  end if;

  insert into public.ak27_subscriptions(user_id,plan_id,price,currency)
  values((select auth.uid()),v_plan.id,v_plan.monthly_price,v_plan.currency)
  returning id into v_id;

  insert into public.ak27_subscription_events(
    subscription_id,actor_user_id,event_type,new_status,note
  )
  values(
    v_id,(select auth.uid()),'subscription_requested',
    'pending_payment','Member requested a monthly plan'
  );

  return v_id;
end;
$function$;

revoke all on function public.ak27_request_subscription(text) from public;
grant execute on function public.ak27_request_subscription(text) to authenticated;
