-- The active auth.users signup trigger schema-qualifies its public table references.
-- Remove public from the SECURITY DEFINER function search_path to prevent object-shadowing.
alter function public.handle_new_ak27_user() set search_path = '';
