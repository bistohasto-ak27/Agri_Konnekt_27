-- Allow signed-in providers to create their own service offerings.
-- Row Level Security remains enabled and the existing provider ownership
-- policy restricts inserts to the authenticated user's own provider profile.
GRANT INSERT ON TABLE public.service_offerings TO authenticated;
