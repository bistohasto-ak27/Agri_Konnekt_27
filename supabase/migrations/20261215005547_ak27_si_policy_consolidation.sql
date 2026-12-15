drop policy "Admins manage SI knowledge cards" on public.si_knowledge_cards;
drop policy "Anyone can read published SI knowledge" on public.si_knowledge_cards;

create policy "Public read published SI knowledge"
on public.si_knowledge_cards for select to anon
using (review_status = 'published');

create policy "Signed-in users read published SI knowledge or admin"
on public.si_knowledge_cards for select to authenticated
using (
  review_status = 'published'
  or exists (select 1 from public.admin_users a where a.user_id = (select auth.uid()))
);

create policy "Admins create SI knowledge cards"
on public.si_knowledge_cards for insert to authenticated
with check (exists (select 1 from public.admin_users a where a.user_id = (select auth.uid())));

create policy "Admins update SI knowledge cards"
on public.si_knowledge_cards for update to authenticated
using (exists (select 1 from public.admin_users a where a.user_id = (select auth.uid())))
with check (exists (select 1 from public.admin_users a where a.user_id = (select auth.uid())));