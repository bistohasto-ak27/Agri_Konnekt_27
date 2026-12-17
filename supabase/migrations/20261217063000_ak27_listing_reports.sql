-- Private marketplace listing reports with reporter ownership and admin moderation.
create table if not exists public.listing_reports (
  id uuid primary key default gen_random_uuid(),
  listing_id uuid references public.listings(id) on delete set null,
  reporter_id uuid not null references auth.users(id) on delete cascade,
  reason text not null check (reason = any (array[
    'misleading','suspected_scam','incorrect_information','duplicate',
    'prohibited_item','inappropriate','other'
  ])),
  details text check (details is null or char_length(details) <= 1000),
  status text not null default 'open'
    check (status = any (array['open','reviewing','actioned','dismissed'])),
  admin_note text check (admin_note is null or char_length(admin_note) <= 1000),
  reviewed_by uuid references auth.users(id) on delete set null,
  reviewed_at timestamptz,
  created_at timestamptz not null default now(),
  constraint listing_reports_one_per_reporter_per_listing unique (listing_id, reporter_id)
);
create index if not exists listing_reports_status_created_idx
  on public.listing_reports(status, created_at desc);
create index if not exists listing_reports_reporter_created_idx
  on public.listing_reports(reporter_id, created_at desc);
alter table public.listing_reports enable row level security;
revoke all on public.listing_reports from anon, authenticated;
grant select, insert, update on public.listing_reports to authenticated;
drop policy if exists "Reporters submit own listing reports" on public.listing_reports;
create policy "Reporters submit own listing reports"
on public.listing_reports for insert to authenticated
with check (
  reporter_id = (select auth.uid())
  and exists (
    select 1 from public.listings l
    where l.id = listing_id
      and l.status = 'active'
      and l.seller_id <> (select auth.uid())
  )
);
drop policy if exists "Reporters and admins view listing reports" on public.listing_reports;
create policy "Reporters and admins view listing reports"
on public.listing_reports for select to authenticated
using (
  reporter_id = (select auth.uid())
  or exists (select 1 from public.admin_users a where a.user_id = (select auth.uid()))
);
drop policy if exists "Admins update listing reports" on public.listing_reports;
create policy "Admins update listing reports"
on public.listing_reports for update to authenticated
using (exists (select 1 from public.admin_users a where a.user_id = (select auth.uid())))
with check (exists (select 1 from public.admin_users a where a.user_id = (select auth.uid())));
