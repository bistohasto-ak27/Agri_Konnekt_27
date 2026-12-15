create table public.si_knowledge_cards (
  id uuid primary key default gen_random_uuid(),
  title text not null check (char_length(title) between 5 and 180),
  slug text not null unique check (slug ~ '^[a-z0-9]+([a-z0-9-]*[a-z0-9])?$'),
  topic text not null check (topic in ('crops','weather_climate','livestock','animal_health','veterinary_services','environmental_health','one_health','agricultural_extension','ak27_help')),
  summary text not null check (char_length(summary) between 20 and 500),
  content text not null check (char_length(content) between 50 and 12000),
  source_organisation text not null check (char_length(source_organisation) between 2 and 160),
  source_title text not null check (char_length(source_title) between 2 and 240),
  source_url text not null check (source_url ~ '^https://'),
  source_published_date date,
  jurisdiction text not null default 'Zimbabwe',
  tags text[] not null default '{}',
  review_status text not null default 'draft' check (review_status in ('draft','in_review','published','archived')),
  review_notes text,
  reviewer_name text,
  reviewer_qualification text,
  created_by uuid not null references auth.users(id) on delete restrict,
  reviewed_by uuid references auth.users(id) on delete set null,
  reviewed_at timestamptz,
  published_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint si_knowledge_published_requires_review check (
    review_status <> 'published' or
    (reviewer_name is not null and char_length(reviewer_name) >= 3
     and reviewer_qualification is not null and char_length(reviewer_qualification) >= 3
     and reviewed_by is not null and reviewed_at is not null and published_at is not null)
  )
);

create table public.si_knowledge_feedback (
  id uuid primary key default gen_random_uuid(),
  card_id uuid not null references public.si_knowledge_cards(id) on delete cascade,
  reporter_id uuid not null references auth.users(id) on delete cascade,
  category text not null check (category in ('inaccurate','outdated','unclear','source_broken','other')),
  details text not null check (char_length(details) between 10 and 2000),
  status text not null default 'open' check (status in ('open','reviewing','actioned','dismissed')),
  admin_note text,
  reviewed_by uuid references auth.users(id) on delete set null,
  reviewed_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(card_id, reporter_id)
);

create index si_knowledge_cards_publication_idx on public.si_knowledge_cards (review_status, published_at desc);
create index si_knowledge_cards_topic_idx on public.si_knowledge_cards (topic, review_status);
create index si_knowledge_feedback_status_idx on public.si_knowledge_feedback (status, created_at desc);
create index si_knowledge_feedback_reporter_idx on public.si_knowledge_feedback (reporter_id, created_at desc);

create or replace function public.ak27_si_set_updated_at()
returns trigger language plpgsql set search_path = ''
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;
revoke all on function public.ak27_si_set_updated_at() from public, anon, authenticated;

create trigger si_knowledge_cards_set_updated_at
before update on public.si_knowledge_cards
for each row execute function public.ak27_si_set_updated_at();
create trigger si_knowledge_feedback_set_updated_at
before update on public.si_knowledge_feedback
for each row execute function public.ak27_si_set_updated_at();

alter table public.si_knowledge_cards enable row level security;
alter table public.si_knowledge_feedback enable row level security;

grant select on public.si_knowledge_cards to anon, authenticated;
grant insert, update on public.si_knowledge_cards to authenticated;
grant select, insert, update on public.si_knowledge_feedback to authenticated;

create policy "Anyone can read published SI knowledge"
on public.si_knowledge_cards for select to anon, authenticated
using (review_status = 'published');

create policy "Admins manage SI knowledge cards"
on public.si_knowledge_cards for all to authenticated
using (exists (select 1 from public.admin_users a where a.user_id = (select auth.uid())))
with check (exists (select 1 from public.admin_users a where a.user_id = (select auth.uid())));

create policy "Signed-in users submit own SI feedback"
on public.si_knowledge_feedback for insert to authenticated
with check ((select auth.uid()) = reporter_id);

create policy "Admins view SI feedback"
on public.si_knowledge_feedback for select to authenticated
using (exists (select 1 from public.admin_users a where a.user_id = (select auth.uid())));

create policy "Admins update SI feedback"
on public.si_knowledge_feedback for update to authenticated
using (exists (select 1 from public.admin_users a where a.user_id = (select auth.uid())))
with check (exists (select 1 from public.admin_users a where a.user_id = (select auth.uid())));
