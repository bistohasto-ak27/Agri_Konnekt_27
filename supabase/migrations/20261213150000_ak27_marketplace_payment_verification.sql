create table if not exists public.ak27_marketplace_payment_reports (
  id uuid primary key default gen_random_uuid(),
  purchase_request_id uuid not null unique references public.purchase_requests(id) on delete restrict,
  buyer_id uuid not null references auth.users(id) on delete restrict,
  seller_id uuid not null references auth.users(id) on delete restrict,
  payment_method text not null check (payment_method in ('mobile_money','bank_transfer','cash','other')),
  payment_reference text not null check (char_length(trim(payment_reference)) between 3 and 160),
  amount numeric(12,2) not null check (amount > 0),
  currency text not null default 'USD',
  status text not null default 'submitted' check (status in ('submitted','confirmed','rejected')),
  buyer_note text check (buyer_note is null or char_length(buyer_note)<=500),
  admin_note text check (admin_note is null or char_length(admin_note)<=1000),
  reviewed_by uuid references auth.users(id) on delete restrict,
  reviewed_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.ak27_marketplace_payment_reports enable row level security;
revoke all on public.ak27_marketplace_payment_reports from anon, authenticated;
grant select on public.ak27_marketplace_payment_reports to authenticated;
drop policy if exists "Participants and admins view marketplace payment reports" on public.ak27_marketplace_payment_reports;
create policy "Participants and admins view marketplace payment reports"
on public.ak27_marketplace_payment_reports for select to authenticated
using (
 buyer_id = (select auth.uid())
 or seller_id = (select auth.uid())
 or exists(select 1 from public.admin_users a where a.user_id=(select auth.uid()))
);
create or replace function public.ak27_submit_marketplace_payment(
 p_purchase_request_id uuid,p_method text,p_reference text,p_note text default null
) returns uuid
language plpgsql security definer set search_path=''
as $$
declare v_req public.purchase_requests%rowtype; v_id uuid; v_admin record;
begin
 select * into v_req from public.purchase_requests
 where id=p_purchase_request_id and buyer_id=(select auth.uid()) for update;
 if not found then raise exception 'Purchase request not found or buyer access denied'; end if;
 if v_req.status not in ('accepted','completed') then raise exception 'Payment can only be reported for an accepted purchase'; end if;
 if p_method not in ('mobile_money','bank_transfer','cash','other') then raise exception 'Invalid payment method'; end if;
 if coalesce(char_length(trim(p_reference)),0)<3 or char_length(trim(p_reference))>160 then raise exception 'Payment reference must be 3 to 160 characters'; end if;
 if p_note is not null and char_length(p_note)>500 then raise exception 'Note must be 500 characters or fewer'; end if;
 if exists(select 1 from public.ak27_marketplace_payment_reports where purchase_request_id=p_purchase_request_id) then
   raise exception 'A payment report already exists for this purchase. Contact support if it needs correction.';
 end if;
 insert into public.ak27_marketplace_payment_reports(purchase_request_id,buyer_id,seller_id,payment_method,payment_reference,amount,currency,buyer_note)
 values(p_purchase_request_id,v_req.buyer_id,v_req.seller_id,p_method,trim(p_reference),round(v_req.quantity_requested*v_req.unit_price,2),'USD',nullif(trim(p_note),''))
 returning id into v_id;
 insert into public.ak27_notifications(recipient_id,actor_id,event_type,title,body,entity_type,entity_id)
 values(v_req.seller_id,(select auth.uid()),'marketplace_payment_reported','Buyer reported a marketplace payment','A buyer submitted a payment reference for an accepted purchase. Review the reference before treating the payment as received.','marketplace_payment',v_id);
 for v_admin in select user_id from public.admin_users loop
   insert into public.ak27_notifications(recipient_id,actor_id,event_type,title,body,entity_type,entity_id)
   values(v_admin.user_id,(select auth.uid()),'marketplace_payment_review','Marketplace payment needs review','A buyer submitted a marketplace payment reference. Verify it before confirming.','marketplace_payment',v_id);
 end loop;
 return v_id;
end;
$$;
create or replace function public.ak27_admin_review_marketplace_payment(
 p_payment_id uuid,p_status text,p_note text default null
) returns void
language plpgsql security definer set search_path=''
as $$
declare v_pay public.ak27_marketplace_payment_reports%rowtype;
begin
 if not exists(select 1 from public.admin_users where user_id=(select auth.uid())) then raise exception 'Administrator access required'; end if;
 if p_status not in ('confirmed','rejected') then raise exception 'Invalid payment decision'; end if;
 if p_status='rejected' and coalesce(trim(p_note),'')='' then raise exception 'A rejection reason is required'; end if;
 if p_note is not null and char_length(p_note)>1000 then raise exception 'Administrator note is too long'; end if;
 select * into v_pay from public.ak27_marketplace_payment_reports where id=p_payment_id for update;
 if not found then raise exception 'Payment report not found'; end if;
 if v_pay.status<>'submitted' then raise exception 'This payment report has already been reviewed'; end if;
 update public.ak27_marketplace_payment_reports
 set status=p_status,admin_note=nullif(trim(p_note),''),reviewed_by=(select auth.uid()),reviewed_at=now(),updated_at=now()
 where id=p_payment_id;
 insert into public.ak27_notifications(recipient_id,actor_id,event_type,title,body,entity_type,entity_id)
 values
 (v_pay.buyer_id,(select auth.uid()),'marketplace_payment_'||p_status,
  case when p_status='confirmed' then 'Marketplace payment verified' else 'Marketplace payment not verified' end,
  case when p_status='confirmed' then 'An administrator has confirmed the marketplace payment reference.' else 'An administrator could not verify the marketplace payment. Check the review note and contact support if needed.' end,
  'marketplace_payment',p_payment_id),
 (v_pay.seller_id,(select auth.uid()),'marketplace_payment_'||p_status,
  case when p_status='confirmed' then 'Marketplace payment verified' else 'Marketplace payment not verified' end,
  case when p_status='confirmed' then 'An administrator has confirmed the buyer payment reference.' else 'An administrator could not verify the buyer payment reference.' end,
  'marketplace_payment',p_payment_id);
end;
$$;
revoke all on function public.ak27_submit_marketplace_payment(uuid,text,text,text) from public,anon;
grant execute on function public.ak27_submit_marketplace_payment(uuid,text,text,text) to authenticated;
revoke all on function public.ak27_admin_review_marketplace_payment(uuid,text,text) from public,anon;
grant execute on function public.ak27_admin_review_marketplace_payment(uuid,text,text) to authenticated;
