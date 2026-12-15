-- Prevent providers from self-assigning verification or changing account ownership.
-- Keep profile editing limited to ordinary business/profile fields.
revoke update on table public.service_providers from authenticated;
grant update (business_name, qualifications, service_area, bio, profile_tagline, years_experience, languages, website_url, business_phone)
on table public.service_providers to authenticated;
