-- ─────────────────────────────────────────────────────────────
-- Ask-a-Scholar, live: the scholar panel + the questions queue.
--
-- Until now AskScholarService stored questions only on-device. This
-- migration adds the backend those local records were shaped for:
--
-- * `scholars` — the panel. `id` is a text slug (not uuid) so the
--   bundled panel entries ('ahmad-mansour', …) seed verbatim and the
--   app can treat bundled and server rows interchangeably.
--   `user_id` optionally links a panel entry to the auth account that
--   answers questions; null = display-only entry. Rows are managed
--   from the Supabase dashboard (no client write policies).
--
-- * `scholar_questions` — one row per question asked. The asker reads
--   and deletes their own rows; anyone linked to an active scholar
--   row (`is_scholar()`) reads the shared pending queue and answers
--   (status → 'answered' with answer text). The app stays
--   local-first: submissions land in the on-device outbox first and
--   sync here best-effort, then answers sync back down.
-- ─────────────────────────────────────────────────────────────

-- ── Scholars (the panel) ──────────────────────────────────────

create table public.scholars (
  id text primary key,
  user_id uuid references auth.users(id) on delete set null,
  name_en text not null,
  name_ar text not null,
  specialization_en text not null default '',
  specialization_ar text not null default '',
  affiliation_en text not null default '',
  affiliation_ar text not null default '',
  verified boolean not null default true,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

-- One auth account links to at most one panel entry.
create unique index idx_scholars_user_id
  on public.scholars(user_id)
  where user_id is not null;

alter table public.scholars enable row level security;

grant select on public.scholars to authenticated;

-- Panel rows are visible to every signed-in user; writes happen only
-- from the dashboard (service role bypasses RLS).
create policy "Signed-in users can view active scholars"
  on public.scholars
  for select
  using (is_active);

-- ── Is the caller on the scholar panel? ───────────────────────
-- SECURITY DEFINER so RLS policies can use it without recursing into
-- the scholars table's own policies (same pattern as
-- is_circle_member in 20260916120000_add_family_circles.sql).

create or replace function public.is_scholar()
returns boolean
language sql
security definer
stable
set search_path = public
as $$
  select exists(
    select 1 from public.scholars
    where user_id = auth.uid() and is_active
  )
$$;

revoke all on function public.is_scholar() from public, anon;
grant execute on function public.is_scholar() to authenticated;

-- Seed the panel with the entries the app has always bundled, so the
-- server list and the offline fallback are identical on day one.
insert into public.scholars (
  id, name_en, name_ar,
  specialization_en, specialization_ar,
  affiliation_en, affiliation_ar
) values
  ('ahmad-mansour', 'Dr. Ahmad Mansour', 'د. أحمد منصور',
   'Qur''an & Tafsir', 'القرآن والتفسير',
   'Al-Azhar University', 'جامعة الأزهر'),
  ('fatima-zahra', 'Dr. Fatima Zahra', 'د. فاطمة الزهراء',
   'Fiqh of Worship', 'فقه العبادات',
   'Qarawiyyin University', 'جامعة القرويين'),
  ('khalid-rahman', 'Shaykh Khalid Rahman', 'الشيخ خالد رحمن',
   'Family & Society', 'الأسرة والمجتمع',
   'Islamic University of Madinah', 'الجامعة الإسلامية بالمدينة'),
  ('maryam-saleh', 'Dr. Maryam Saleh', 'د. مريم صالح',
   'Seerah & Islamic History', 'السيرة والتاريخ الإسلامي',
   'University of Jordan', 'الجامعة الأردنية'),
  ('omar-farouk', 'Shaykh Omar Farouk', 'الشيخ عمر فاروق',
   'Finance & Zakat', 'المالية والزكاة',
   'IIUM Malaysia', 'الجامعة الإسلامية العالمية ماليزيا')
on conflict (id) do nothing;

-- ── Questions ─────────────────────────────────────────────────

create table public.scholar_questions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  scholar_id text references public.scholars(id) on delete set null,
  category_id text not null default 'other' check (
    category_id in ('prayer', 'fasting', 'zakat', 'family', 'finance', 'other')
  ),
  name text check (name is null or char_length(name) between 1 and 80),
  question text not null check (char_length(question) between 10 and 2000),
  status text not null default 'pending' check (status in ('pending', 'answered')),
  answer text check (answer is null or char_length(answer) between 1 and 10000),
  answered_by uuid references auth.users(id) on delete set null,
  answered_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index idx_scholar_questions_user_time
  on public.scholar_questions(user_id, created_at desc);
create index idx_scholar_questions_pending
  on public.scholar_questions(created_at)
  where status = 'pending' and scholar_id is null;

create or replace function public.touch_scholar_question_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create trigger trg_scholar_questions_touch
  before update on public.scholar_questions
  for each row execute function public.touch_scholar_question_updated_at();

alter table public.scholar_questions enable row level security;

grant select, insert, update, delete on public.scholar_questions to authenticated;

-- Askers see their own questions; the scholar panel sees the queue.
create policy "Askers and scholars can view questions"
  on public.scholar_questions
  for select
  using (user_id = auth.uid() or public.is_scholar());

-- You can only ask as yourself.
create policy "Users can ask questions as themselves"
  on public.scholar_questions
  for insert
  with check (user_id = auth.uid());

-- Only the panel answers: status/answer/answered_by move together
-- from a scholar account (the app's own client never updates).
create policy "Scholars can answer questions"
  on public.scholar_questions
  for update
  using (public.is_scholar())
  with check (public.is_scholar());

-- Askers can withdraw their own question.
create policy "Askers can delete their own questions"
  on public.scholar_questions
  for delete
  using (user_id = auth.uid());
