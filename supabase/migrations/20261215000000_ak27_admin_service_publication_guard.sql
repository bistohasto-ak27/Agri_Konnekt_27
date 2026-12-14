-- Allow authorised administrators to moderate service publication while
-- retaining the verified-provider requirement for every active service.
CREATE OR REPLACE FUNCTION public.protect_service_offering_publication()
RETURNS trigger
LANGUAGE plpgsql
SET search_path TO ''
AS $function$
DECLARE
  v_is_admin boolean := false;
  v_provider_verified boolean := false;
BEGIN
  -- Trusted server-side operations may proceed; client requests are checked below.
  IF auth.uid() IS NULL THEN
    RETURN NEW;
  END IF;

  SELECT EXISTS (
    SELECT 1
    FROM public.admin_users au
    WHERE au.user_id = (SELECT auth.uid())
  ) INTO v_is_admin;

  SELECT EXISTS (
    SELECT 1
    FROM public.service_providers sp
    WHERE sp.id = NEW.provider_id
      AND sp.verification_status = 'verified'
  ) INTO v_provider_verified;

  IF v_is_admin THEN
    IF NEW.is_active IS TRUE AND NOT v_provider_verified THEN
      RAISE EXCEPTION 'Only services belonging to verified professionals can be activated.';
    END IF;
    RETURN NEW;
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM public.service_providers sp
    WHERE sp.id = NEW.provider_id
      AND sp.user_id = (SELECT auth.uid())
  ) THEN
    RAISE EXCEPTION 'You can only manage your own service offerings.';
  END IF;

  IF NEW.is_active IS TRUE AND NOT EXISTS (
    SELECT 1
    FROM public.service_providers sp
    WHERE sp.id = NEW.provider_id
      AND sp.user_id = (SELECT auth.uid())
      AND sp.verification_status = 'verified'
  ) THEN
    RAISE EXCEPTION 'Only verified providers can publish active services.';
  END IF;

  RETURN NEW;
END;
$function$;
