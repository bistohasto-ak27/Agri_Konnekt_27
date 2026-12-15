-- Restore the intended service-request workflow with least-privilege column grants.
-- Row-level policies and validation/update triggers remain the enforcement layer.
grant insert (requester_id, provider_id, offering_id, description, location, preferred_date)
on table public.service_requests to authenticated;
grant update (status, provider_response)
on table public.service_requests to authenticated;
