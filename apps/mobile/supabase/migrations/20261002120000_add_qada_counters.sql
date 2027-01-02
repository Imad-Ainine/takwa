-- Qada' (missed prayers) counters sync.
--
-- The spec (docs/specs/qada-prayer-tracker.md) shipped the tracker as
-- local-only in v1 ("add a sync path later only if users ask for
-- cross-device continuity"). This is that sync path: one row per
-- (user, prayer) mirroring the local Drift `QadaCounters` table.
--
-- Values are absolute counts, not deltas, so cross-device merge is
-- last-write-wins on `updated_at` (the local row's own mutation time,
-- stamped by QadaDao and carried through the push unchanged — the
-- client deliberately does NOT restamp it at push time, so a retried
-- push can't make stale data win).

create table public.qada_counters (
  user_id uuid not null references auth.users(id) on delete cascade,
  prayer_name text not null check (
    prayer_name in ('fajr', 'dhuhr', 'asr', 'maghrib', 'isha')
  ),
  owed_count int not null default 0 check (owed_count >= 0),
  completed_count int not null default 0 check (completed_count >= 0),
  updated_at timestamptz not null default now(),
  primary key (user_id, prayer_name)
);

alter table public.qada_counters enable row level security;

grant select, insert, update, delete on public.qada_counters to authenticated;

create policy "Owners manage their own qada counters"
  on public.qada_counters
  for all
  using (user_id = auth.uid())
  with check (user_id = auth.uid());
