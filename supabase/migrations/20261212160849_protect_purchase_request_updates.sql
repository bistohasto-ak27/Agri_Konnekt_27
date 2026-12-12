-- Keep purchase-request details immutable after creation.
-- End users may update only the status column, subject to RLS and this trigger.

create or replace function public.protect_purchase_request_updates()
returns trigger
language plpgsql
set search_path = ''
as $function$
begin
  -- Trusted server-side maintenance may operate without an end-user JWT.
  if auth.uid() is null then
    return new;
  end if;

  if new.id is distinct from old.id
     or new.listing_id is distinct from old.listing_id
     or new.buyer_id is distinct from old.buyer_id
     or new.seller_id is distinct from old.seller_id
     or new.quantity_requested is distinct from old.quantity_requested
     or new.unit is distinct from old.unit
     or new.unit_price is distinct from old.unit_price
     or new.buyer_note is distinct from old.buyer_note
     or new.created_at is distinct from old.created_at then
    raise exception 'Original purchase request details cannot be changed.';
  end if;

  if auth.uid() = old.buyer_id then
    if old.status = 'pending' and new.status = 'cancelled' then
      return new;
    end if;
    raise exception 'Buyers can only cancel pending purchase requests.';
  end if;

  if auth.uid() = old.seller_id then
    if old.status = 'pending' and new.status in ('accepted', 'rejected') then
      return new;
    end if;
    if old.status = 'accepted' and new.status = 'completed' then
      return new;
    end if;
  end if;

  raise exception 'You are not authorised to perform this purchase request update.';
end;
$function$;

drop trigger if exists protect_purchase_request_updates on public.purchase_requests;
create trigger protect_purchase_request_updates
before update on public.purchase_requests
for each row execute function public.protect_purchase_request_updates();

grant update (status) on table public.purchase_requests to authenticated;
