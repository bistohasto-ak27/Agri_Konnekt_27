-- AK27 marketplace transaction integrity: immutable request terms, stock protection,
-- automatic request history, and participant notifications.
create schema if not exists ak27_private;
revoke all on schema ak27_private from public, anon, authenticated;

create or replace function ak27_private.ak27_guard_purchase_request_update()
returns trigger language plpgsql security definer set search_path = ''
as $ak27$
declare listing_quantity numeric; listing_status text; committed_quantity numeric;
begin
  if new.id is distinct from old.id
     or new.listing_id is distinct from old.listing_id
     or new.buyer_id is distinct from old.buyer_id
     or new.seller_id is distinct from old.seller_id
     or new.quantity_requested is distinct from old.quantity_requested
     or new.unit is distinct from old.unit
     or new.unit_price is distinct from old.unit_price
     or new.buyer_note is distinct from old.buyer_note
     or new.created_at is distinct from old.created_at then
    raise exception 'Purchase request details cannot be changed after submission.';
  end if;
  if new.status is distinct from old.status then
    if not ((old.status = 'pending' and new.status in ('accepted','rejected','cancelled'))
       or (old.status = 'accepted' and new.status = 'completed')) then
      raise exception 'This purchase request status transition is not permitted.';
    end if;
    if old.status = 'pending' and new.status = 'accepted' then
      select l.quantity,l.status into listing_quantity,listing_status
      from public.listings l where l.id = new.listing_id for update;
      if not found or listing_status <> 'active' then
        raise exception 'This listing is no longer available for acceptance.';
      end if;
      if listing_quantity is not null then
        select coalesce(sum(pr.quantity_requested),0) into committed_quantity
        from public.purchase_requests pr
        where pr.listing_id = new.listing_id
          and pr.status in ('accepted','completed') and pr.id <> new.id;
        if committed_quantity + new.quantity_requested > listing_quantity then
          raise exception 'Not enough stock remains to accept this request. Review other accepted orders and the available listing quantity.';
        end if;
        if committed_quantity + new.quantity_requested >= listing_quantity then
          update public.listings set status='sold'
          where id=new.listing_id and status='active';
        end if;
      end if;
    end if;
  end if;
  return new;
end;
$ak27$;
revoke all on function ak27_private.ak27_guard_purchase_request_update() from public,anon,authenticated;
drop trigger if exists ak27_purchase_request_guard on public.purchase_requests;
create trigger ak27_purchase_request_guard before update on public.purchase_requests
for each row execute function ak27_private.ak27_guard_purchase_request_update();

create or replace function ak27_private.ak27_log_purchase_request()
returns trigger language plpgsql security definer set search_path = ''
as $ak27$
declare
  listing_title text; notification_recipient uuid; notification_actor uuid;
  notification_event text; notification_title text; notification_body text;
begin
  select l.title into listing_title from public.listings l where l.id=new.listing_id;
  if tg_op='INSERT' then
    insert into public.purchase_request_events
      (purchase_request_id,actor_id,event_type,from_status,to_status,created_at)
    values (new.id,new.buyer_id,'created',null,new.status,new.created_at);
    insert into public.ak27_notifications
      (recipient_id,actor_id,event_type,title,body,entity_type,entity_id)
    values (new.seller_id,new.buyer_id,'purchase_request_received','New purchase request',
      'A buyer requested '||new.quantity_requested::text||' '||new.unit||' of '||coalesce(listing_title,'your listing')||'.',
      'purchase_request',new.id);
    return new;
  end if;
  if new.status is distinct from old.status then
    insert into public.purchase_request_events
      (purchase_request_id,actor_id,event_type,from_status,to_status)
    values (new.id,coalesce(auth.uid(),case when new.status='cancelled' then new.buyer_id else new.seller_id end),
      'status_changed',old.status,new.status);
    notification_recipient:=case when new.status='cancelled' then new.seller_id else new.buyer_id end;
    notification_actor:=coalesce(auth.uid(),case when new.status='cancelled' then new.buyer_id else new.seller_id end);
    notification_event:=case new.status
      when 'accepted' then 'purchase_request_accepted'
      when 'rejected' then 'purchase_request_rejected'
      when 'cancelled' then 'purchase_request_cancelled'
      when 'completed' then 'purchase_request_completed'
      else 'purchase_request_updated' end;
    notification_title:=case new.status
      when 'accepted' then 'Purchase request accepted'
      when 'rejected' then 'Purchase request declined'
      when 'cancelled' then 'Purchase request cancelled'
      when 'completed' then 'Order marked completed'
      else 'Purchase request updated' end;
    notification_body:=case new.status
      when 'accepted' then 'The seller accepted your request for '||coalesce(listing_title,'a listing')||'. Contact the seller to agree on payment and fulfilment.'
      when 'rejected' then 'The seller declined your request for '||coalesce(listing_title,'a listing')||'.'
      when 'cancelled' then 'The buyer cancelled the request for '||coalesce(listing_title,'your listing')||'.'
      when 'completed' then 'The seller marked your order for '||coalesce(listing_title,'a listing')||' as completed. Please confirm fulfilment with the seller.'
      else 'The status of your purchase request has changed.' end;
    insert into public.ak27_notifications
      (recipient_id,actor_id,event_type,title,body,entity_type,entity_id)
    values (notification_recipient,notification_actor,notification_event,notification_title,
      notification_body,'purchase_request',new.id);
  end if;
  return new;
end;
$ak27$;
revoke all on function ak27_private.ak27_log_purchase_request() from public,anon,authenticated;
drop trigger if exists ak27_purchase_request_created on public.purchase_requests;
create trigger ak27_purchase_request_created after insert on public.purchase_requests
for each row execute function ak27_private.ak27_log_purchase_request();
drop trigger if exists ak27_purchase_request_status_changed on public.purchase_requests;
create trigger ak27_purchase_request_status_changed after update of status on public.purchase_requests
for each row when (old.status is distinct from new.status)
execute function ak27_private.ak27_log_purchase_request();
