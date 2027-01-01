-- ─────────────────────────────────────────────────────────────
-- Group challenges inside circles: shared participation rows.
--
-- ChallengesService has been local-first (one participation per
-- challenge on-device). Joining a challenge *for a circle* now also
-- writes a row here, so every member of that circle can see each
-- other's progress — the same opt-in-by-joining model as the rest of
-- the circles schema (20260916120000_add_family_circles.sql).
--
-- Privacy: rows are only ever visible to members of the circle
-- (`is_circle_member`), and a row can only be written by its owner.
-- `display_name` is denormalized at upsert time from the owner's
-- profiles.username so members see names without anyone reading
-- another user's profile row (profiles RLS stays owner-only, and
-- the leaderboard RPC remains the only aggregate cross-user read).
-- Personal (non-circle) participations never touch this table.
-- ─────────────────────────────────────────────────────────────

create table public.circle_challenge_participations (
  circle_id uuid not null references public.circles(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  challenge_id text not null,
  display_name text not null default '' check (char_length(display_name) <= 80),
  duration_days int not null check (duration_days between 1 and 366),
  joined_at text not null default '',
  check_in_days text[] not null default '{}',
  updated_at timestamptz not null default now(),
  primary key (circle_id, user_id, challenge_id)
);

create index idx_circle_challenge_participations_circle_challenge
  on public.circle_challenge_participations(circle_id, challenge_id);

alter table public.circle_challenge_participations enable row level security;

grant select, insert, update, delete
  on public.circle_challenge_participations to authenticated;

-- Members see the whole circle's progress on a shared challenge.
create policy "Circle members can view challenge progress"
  on public.circle_challenge_participations
  for select
  using (public.is_circle_member(circle_id));

-- You join/check in only as yourself, and only in circles you're in.
create policy "Members can record their own challenge progress"
  on public.circle_challenge_participations
  for insert
  with check (
    user_id = auth.uid() and public.is_circle_member(circle_id)
  );

create policy "Members can update their own challenge progress"
  on public.circle_challenge_participations
  for update
  using (user_id = auth.uid() and public.is_circle_member(circle_id))
  with check (
    user_id = auth.uid() and public.is_circle_member(circle_id)
  );

create policy "Members can leave a circle challenge"
  on public.circle_challenge_participations
  for delete
  using (user_id = auth.uid());
