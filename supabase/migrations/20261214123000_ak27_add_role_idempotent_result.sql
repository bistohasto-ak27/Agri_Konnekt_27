-- Make additional-role creation report whether it created anything.
-- SECURITY DEFINER is intentional: user_roles has no self-insert policy.
-- The function remains narrowly scoped to auth.uid() and three allow-listed roles.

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
  v_user_id uuid := (select auth.uid());
  v_role_exists boolean := false;
  v_provider_exists boolean := false;
begin
  if v_user_id is null then
    raise exception 'Authentication required';
  end if;

  if p_role is null or p_role not in ('farmer','buyer','professional') then
    raise exception 'Unsupported account role';
  end if;

  select exists (
    select 1 from public.user_roles
    where user_id = v_user_id and role = p_role
  ) into v_role_exists;

  if p_role = 'professional' then
    if p_professional_type is null or p_professional_type not in (
      'veterinary',
      'environmental_health_practitioner',
      'agricultural_extension',
      'livestock_specialist',
      'other'
    ) then
      raise exception 'Choose a valid professional speciality';
    end if;

    select exists (
      select 1 from public.service_providers
      where user_id = v_user_id
    ) into v_provider_exists;

    insert into public.user_roles (user_id, role)
    values (v_user_id, 'professional')
    on conflict (user_id, role) do nothing;

    insert into public.service_providers (user_id, provider_type, verification_status)
    values (v_user_id, p_professional_type, 'pending')
    on conflict (user_id) do nothing;

    return not (v_role_exists and v_provider_exists);
  end if;

  insert into public.user_roles (user_id, role)
  values (v_user_id, p_role)
  on conflict (user_id, role) do nothing;

  return not v_role_exists;
end;
$function$;

revoke all on function public.ak27_add_role(text,text) from public;
revoke all on function public.ak27_add_role(text,text) from anon;
grant execute on function public.ak27_add_role(text,text) to authenticated;
