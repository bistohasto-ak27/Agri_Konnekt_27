do $$
declare
  p record;
  v_using text;
  v_check text;
  v_stmt text;
  changed_count integer := 0;
begin
  for p in
    select schemaname, tablename, policyname, qual, with_check
    from pg_policies
    where schemaname = 'public'
      and (tablename, policyname) in (
        ('admin_users','Administrators view own admin record'),
        ('listing_contacts','Owners add contacts'),
        ('listing_contacts','Owners delete contacts'),
        ('listing_contacts','Owners update contacts'),
        ('listings','Owners delete listings'),
        ('listings','Owners update listings'),
        ('listings','Public view active listings'),
        ('profiles','Users update own profile'),
        ('profiles','Users view own profile'),
        ('service_offerings','Providers create services'),
        ('service_offerings','Providers delete services'),
        ('service_offerings','Providers update services'),
        ('service_offerings','View active services'),
        ('service_providers','Register as provider'),
        ('service_providers','Update own provider profile'),
        ('service_providers','View verified providers'),
        ('service_requests','Participants view requests'),
        ('service_requests','Users create service requests'),
        ('subscriptions','Users view own subscriptions'),
        ('user_roles','Users view own roles')
      )
  loop
    v_stmt := format('alter policy %I on %I.%I', p.policyname, p.schemaname, p.tablename);
    if p.qual is not null then
      v_using := replace(p.qual, 'auth.uid()', '( SELECT auth.uid() AS uid)');
      v_stmt := v_stmt || format(' using (%s)', v_using);
    end if;
    if p.with_check is not null then
      v_check := replace(p.with_check, 'auth.uid()', '( SELECT auth.uid() AS uid)');
      v_stmt := v_stmt || format(' with check (%s)', v_check);
    end if;
    execute v_stmt;
    changed_count := changed_count + 1;
  end loop;
  if changed_count <> 20 then
    raise exception 'Expected to optimize 20 policies; found %', changed_count;
  end if;
end $$;