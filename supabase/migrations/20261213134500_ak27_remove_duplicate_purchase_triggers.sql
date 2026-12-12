-- Remove duplicate AK27 purchase triggers introduced during workflow hardening.
-- The original stock reservation, immutable-update protection, event log, and
-- notification triggers already provide these controls.
drop trigger if exists ak27_purchase_request_guard on public.purchase_requests;
drop trigger if exists ak27_purchase_request_created on public.purchase_requests;
drop trigger if exists ak27_purchase_request_status_changed on public.purchase_requests;

drop function if exists ak27_private.ak27_guard_purchase_request_update();
drop function if exists ak27_private.ak27_log_purchase_request();