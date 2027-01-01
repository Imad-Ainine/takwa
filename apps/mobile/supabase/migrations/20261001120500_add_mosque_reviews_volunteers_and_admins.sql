-- ─────────────────────────────────────────────────────────────
-- Mosque Community, synced: reviews + volunteer applications.
--
-- MosqueReviewsService and VolunteerService have been local-first
-- (SharedPreferences) since the Finder Plus layer shipped. This
-- migration gives them their server tables, shaped exactly like the
-- stored JSON:
--
-- * `mosque_reviews` — community-visible reviews of the curated
--   mosques (mosque_id is the bundled profile slug). Anyone signed
--   in can read them; you can only write/edit/delete your own.
--
-- * `mosque_admins` — which accounts run a mosque's page. Curated
--   mosques have no server-side registry yet, so this small mapping
--   table is the whole "organizer" concept: admins are assigned from
--   the Supabase dashboard, and `is_mosque_admin()` lets RLS show
--   them their mosque's volunteer applications.
--
-- * `volunteer_applications` — one row per (user, volunteer need).
--   Applicants insert/delete their own; mosque admins read their
--   mosque's applications and move status pending → accepted/rejected.
-- ─────────────────────────────────────────────────────────────

-- ── Mosque admins ─────────────────────────────────────────────

create table public.mosque_admins (
  mosque_id text not null,
  user_id uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (mosque_id, user_id)
);

create index idx_mosque_admins_user on public.mosque_admins(user_id);

-- SECURITY DEFINER so RLS policies can use it without recursing into
-- mosque_admins' own policies (same pattern as is_circle_member).
create or replace function public.is_mosque_admin(p_mosque_id text)
returns boolean
language sql
security definer
stable
set search_path = public
as $$
  select exists(
    select 1 from public.mosque_admins
    where mosque_id = p_mosque_id and user_id = auth.uid()
  )
$$;

revoke all on function public.is_mosque_admin(text) from public, anon;
grant execute on function public.is_mosque_admin(text) to authenticated;

alter table public.mosque_admins enable row level security;

grant select on public.mosque_admins to authenticated;

-- You can only ever see your own admin grants; rows are managed from
-- the dashboard (no client insert/update/delete policies).
create policy "Users can view their own mosque admin grants"
  on public.mosque_admins
  for select
  using (user_id = auth.uid());

-- ── Mosque reviews ────────────────────────────────────────────

create table public.mosque_reviews (
  id uuid primary key default gen_random_uuid(),
  mosque_id text not null,
  user_id uuid not null references auth.users(id) on delete cascade,
  author_name text not null default '' check (char_length(author_name) <= 80),
  rating int not null check (rating between 1 and 5),
  text_en text not null default '' check (char_length(text_en) <= 1000),
  text_ar text not null default '' check (char_length(text_ar) <= 1000),
  created_at timestamptz not null default now()
);

create index idx_mosque_reviews_mosque_time
  on public.mosque_reviews(mosque_id, created_at desc);

alter table public.mosque_reviews enable row level security;

grant select, insert, update, delete on public.mosque_reviews to authenticated;

-- Reviews are community content: every signed-in user can read them.
create policy "Signed-in users can view mosque reviews"
  on public.mosque_reviews
  for select
  using (true);

create policy "Users can review as themselves"
  on public.mosque_reviews
  for insert
  with check (user_id = auth.uid());

create policy "Authors can edit their own reviews"
  on public.mosque_reviews
  for update
  using (user_id = auth.uid())
  with check (user_id = auth.uid());

create policy "Authors can delete their own reviews"
  on public.mosque_reviews
  for delete
  using (user_id = auth.uid());

-- ── Volunteer applications ────────────────────────────────────

create table public.volunteer_applications (
  id uuid primary key default gen_random_uuid(),
  need_id text not null,
  mosque_id text not null,
  user_id uuid not null references auth.users(id) on delete cascade,
  status text not null default 'pending' check (
    status in ('pending', 'accepted', 'rejected')
  ),
  created_at timestamptz not null default now(),
  unique (user_id, need_id)
);

create index idx_volunteer_applications_mosque_status
  on public.volunteer_applications(mosque_id, status);
create index idx_volunteer_applications_user
  on public.volunteer_applications(user_id);

alter table public.volunteer_applications enable row level security;

grant select, insert, update, delete on public.volunteer_applications to authenticated;

-- Applicants see their own applications; mosque admins see the
-- applications for mosques they run.
create policy "Applicants and mosque admins can view applications"
  on public.volunteer_applications
  for select
  using (user_id = auth.uid() or public.is_mosque_admin(mosque_id));

create policy "Users can apply as themselves"
  on public.volunteer_applications
  for insert
  with check (user_id = auth.uid());

-- Only mosque admins move an application on (accept/reject).
create policy "Mosque admins can update applications for their mosque"
  on public.volunteer_applications
  for update
  using (public.is_mosque_admin(mosque_id))
  with check (public.is_mosque_admin(mosque_id));

-- Withdrawing is the applicant's delete.
create policy "Applicants can withdraw their own applications"
  on public.volunteer_applications
  for delete
  using (user_id = auth.uid());
