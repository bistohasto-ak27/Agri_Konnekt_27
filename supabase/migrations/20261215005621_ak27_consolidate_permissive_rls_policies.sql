-- Merge equivalent permissive policies while preserving their OR authorization logic.
drop policy "Admins view subscription events" on public.ak27_subscription_events;
drop policy "Members view own subscription events" on public.ak27_subscription_events;
create policy "Admins and members view subscription events"
on public.ak27_subscription_events for select to authenticated
using (
  exists (select 1 from public.admin_users a where a.user_id = (select auth.uid()))
  or exists (
    select 1 from public.ak27_subscriptions s
    where s.id = ak27_subscription_events.subscription_id
      and s.user_id = (select auth.uid())
  )
);

drop policy "Admins view document review audit" on public.professional_document_reviews;
drop policy "Providers view own document review audit" on public.professional_document_reviews;
create policy "Admins and providers view document review audit"
on public.professional_document_reviews for select to authenticated
using (
  exists (select 1 from public.admin_users a where a.user_id = (select auth.uid()))
  or exists (
    select 1
    from public.professional_documents d
    join public.service_providers sp on sp.id = d.provider_id
    where d.id = professional_document_reviews.document_id
      and sp.user_id = (select auth.uid())
  )
);

drop policy "Admins view credential documents" on public.professional_documents;
drop policy "Providers view own credential documents" on public.professional_documents;
create policy "Admins and providers view credential documents"
on public.professional_documents for select to authenticated
using (
  exists (select 1 from public.admin_users a where a.user_id = (select auth.uid()))
  or exists (
    select 1 from public.service_providers sp
    where sp.id = professional_documents.provider_id
      and sp.user_id = (select auth.uid())
  )
);

drop policy "Admins view verification history" on public.provider_verification_reviews;
drop policy "Providers view own verification history" on public.provider_verification_reviews;
create policy "Admins and providers view verification history"
on public.provider_verification_reviews for select to authenticated
using (
  exists (select 1 from public.admin_users a where a.user_id = (select auth.uid()))
  or exists (
    select 1 from public.service_providers sp
    where sp.id = provider_verification_reviews.provider_id
      and sp.user_id = (select auth.uid())
  )
);

drop policy "Buyers cancel pending purchase requests" on public.purchase_requests;
drop policy "Sellers complete accepted purchase requests" on public.purchase_requests;
drop policy "Sellers respond to pending purchase requests" on public.purchase_requests;
create policy "Participants update purchase requests by allowed transition"
on public.purchase_requests for update to authenticated
using (
  (buyer_id = (select auth.uid()) and status = 'pending')
  or (seller_id = (select auth.uid()) and status = 'accepted')
  or (seller_id = (select auth.uid()) and status = 'pending')
)
with check (
  (buyer_id = (select auth.uid()) and status = 'cancelled')
  or (seller_id = (select auth.uid()) and status = 'completed')
  or (seller_id = (select auth.uid()) and status in ('accepted','rejected'))
);

drop policy "Admins view all service offerings" on public.service_offerings;
drop policy "View active services" on public.service_offerings;
create policy "Public view active verified services"
on public.service_offerings for select to anon
using (
  is_active is true
  and exists (
    select 1 from public.service_providers sp
    where sp.id = service_offerings.provider_id
      and sp.verification_status = 'verified'
  )
);
create policy "Signed-in users view permitted service offerings"
on public.service_offerings for select to authenticated
using (
  exists (select 1 from public.admin_users a where a.user_id = (select auth.uid()))
  or (
    is_active is true
    and exists (
      select 1 from public.service_providers sp
      where sp.id = service_offerings.provider_id
        and sp.verification_status = 'verified'
    )
  )
  or exists (
    select 1 from public.service_providers sp
    where sp.id = service_offerings.provider_id
      and sp.user_id = (select auth.uid())
  )
);

drop policy "Admins moderate service offerings" on public.service_offerings;
drop policy "Providers update services" on public.service_offerings;
create policy "Admins and providers update service offerings"
on public.service_offerings for update to authenticated
using (
  exists (select 1 from public.admin_users a where a.user_id = (select auth.uid()))
  or exists (
    select 1 from public.service_providers sp
    where sp.id = service_offerings.provider_id
      and sp.user_id = (select auth.uid())
  )
)
with check (
  exists (select 1 from public.admin_users a where a.user_id = (select auth.uid()))
  or exists (
    select 1 from public.service_providers sp
    where sp.id = service_offerings.provider_id
      and sp.user_id = (select auth.uid())
  )
);

drop policy "Admins view all provider profiles" on public.service_providers;
drop policy "View verified providers" on public.service_providers;
create policy "Public view verified provider profiles"
on public.service_providers for select to anon
using (verification_status = 'verified');
create policy "Signed-in users view permitted provider profiles"
on public.service_providers for select to authenticated
using (
  verification_status = 'verified'
  or user_id = (select auth.uid())
  or exists (select 1 from public.admin_users a where a.user_id = (select auth.uid()))
);

drop policy "Admins update provider verification" on public.service_providers;
drop policy "Update own provider profile" on public.service_providers;
create policy "Admins and providers update provider profiles"
on public.service_providers for update to authenticated
using (
  user_id = (select auth.uid())
  or exists (select 1 from public.admin_users a where a.user_id = (select auth.uid()))
)
with check (
  user_id = (select auth.uid())
  or exists (select 1 from public.admin_users a where a.user_id = (select auth.uid()))
);