-- Add indexes for foreign-key columns flagged by the Supabase performance advisor.
-- These indexes support joins, deletes/updates of referenced rows, and common admin/member lookups.
create index if not exists ak27_notifications_actor_id_idx on public.ak27_notifications(actor_id);
create index if not exists ak27_payment_records_reviewed_by_idx on public.ak27_payment_records(reviewed_by);
create index if not exists ak27_payment_records_subscription_id_idx on public.ak27_payment_records(subscription_id);
create index if not exists ak27_subscription_events_actor_user_id_idx on public.ak27_subscription_events(actor_user_id);
create index if not exists ak27_subscription_events_payment_record_id_idx on public.ak27_subscription_events(payment_record_id);
create index if not exists ak27_subscriptions_plan_id_idx on public.ak27_subscriptions(plan_id);
create index if not exists listing_messages_sender_id_idx on public.listing_messages(sender_id);
create index if not exists listings_seller_id_idx on public.listings(seller_id);
create index if not exists professional_document_reviews_admin_user_id_idx on public.professional_document_reviews(admin_user_id);
create index if not exists professional_documents_reviewed_by_idx on public.professional_documents(reviewed_by);
create index if not exists professional_documents_uploaded_by_idx on public.professional_documents(uploaded_by);
create index if not exists provider_verification_reviews_admin_user_id_idx on public.provider_verification_reviews(admin_user_id);
create index if not exists si_knowledge_cards_created_by_idx on public.si_knowledge_cards(created_by);
create index if not exists si_knowledge_cards_reviewed_by_idx on public.si_knowledge_cards(reviewed_by);
create index if not exists si_knowledge_feedback_reviewed_by_idx on public.si_knowledge_feedback(reviewed_by);
create index if not exists subscriptions_user_id_idx on public.subscriptions(user_id);
