alter table public.ak27_notifications
  drop constraint if exists ak27_notifications_entity_type_check;

alter table public.ak27_notifications
  add constraint ak27_notifications_entity_type_check
  check (entity_type = any (array[
    'service_request'::text,
    'purchase_request'::text,
    'professional_document'::text,
    'provider_verification'::text,
    'subscription'::text,
    'payment'::text,
    'listing_report'::text,
    'purchase_dispute'::text,
    'listing_message'::text
  ]));

alter table public.ak27_notifications
  drop constraint if exists ak27_notifications_event_type_check;

alter table public.ak27_notifications
  add constraint ak27_notifications_event_type_check
  check (event_type = any (array[
    'service_request_received'::text,
    'service_request_accepted'::text,
    'service_request_declined'::text,
    'service_request_completed'::text,
    'service_request_cancelled'::text,
    'purchase_request_received'::text,
    'purchase_request_accepted'::text,
    'purchase_request_rejected'::text,
    'purchase_request_completed'::text,
    'purchase_request_cancelled'::text,
    'professional_document_submitted'::text,
    'professional_document_accepted'::text,
    'professional_document_rejected'::text,
    'professional_document_pending'::text,
    'provider_verification_verified'::text,
    'provider_verification_rejected'::text,
    'provider_verification_pending'::text,
    'subscription_requested'::text,
    'subscription_activated'::text,
    'subscription_rejected'::text,
    'subscription_cancelled'::text,
    'payment_submitted'::text,
    'payment_confirmed'::text,
    'payment_rejected'::text,
    'marketplace_listing_report'::text,
    'marketplace_purchase_dispute'::text,
    'listing_message_received'::text
  ]));
