-- Notify the other conversation participant when a marketplace message is sent.
-- Message content is deliberately excluded from the notification.
create or replace function public.ak27_notify_listing_message()
returns trigger
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_recipient uuid;
begin
  select case
    when new.sender_id = c.buyer_id then c.seller_id
    when new.sender_id = c.seller_id then c.buyer_id
    else null
  end
  into v_recipient
  from public.listing_conversations c
  where c.id = new.conversation_id;

  if v_recipient is not null and v_recipient <> new.sender_id then
    insert into public.ak27_notifications
      (recipient_id, actor_id, event_type, title, body, entity_type, entity_id)
    values
      (v_recipient, new.sender_id, 'listing_message_received',
       'New marketplace message',
       'You have received a new message about a marketplace listing. Open Messages to reply.',
       'listing_message', new.id);
  end if;

  return new;
end;
$function$;

drop trigger if exists ak27_notify_listing_message on public.listing_messages;
create trigger ak27_notify_listing_message
after insert on public.listing_messages
for each row execute function public.ak27_notify_listing_message();

revoke all on function public.ak27_notify_listing_message() from public, anon, authenticated;
