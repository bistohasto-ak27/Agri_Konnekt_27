-- Restore the narrowly scoped UPDATE permissions used by read receipts.
-- RLS policies still restrict each row to its recipient/participants.
-- Column grants prevent clients from editing notification content or conversation membership.
grant update (is_read, read_at) on table public.ak27_notifications to authenticated;
grant update (buyer_last_read_at, seller_last_read_at) on table public.listing_conversations to authenticated;
