-- ─────────────────────────────────────────────────────────────
-- Circle Chat — private free-text messaging inside accountability
-- circles (Family & Accountability, step 5 of the community
-- roadmap). Extends the schema from
-- 20260916120000_add_family_circles.sql; `is_circle_member()` and
-- its RLS conventions are reused as-is.
--
-- Privacy model mirrors the rest of the circles schema: a message
-- row is only ever visible to members of its circle, and a member
-- can only ever post as themselves. Unlike circle_reactions
-- (fixed pre-approved phrases, nothing to moderate), chat is free
-- text — members are already inside a small invite-only circle,
-- and owners still control membership via remove_circle_member.
-- ─────────────────────────────────────────────────────────────

create table public.circle_messages (
  id uuid primary key default gen_random_uuid(),
  circle_id uuid not null references public.circles(id) on delete cascade,
  sender_id uuid not null references auth.users(id) on delete cascade,
  body text not null check (char_length(body) between 1 and 1000),
  created_at timestamptz not null default now()
);

create index idx_circle_messages_circle_time
  on public.circle_messages(circle_id, created_at);

alter table public.circle_messages enable row level security;

grant select, insert, delete on public.circle_messages to authenticated;

-- Only members of the circle can read its messages.
create policy "Members can view messages in their circles"
  on public.circle_messages
  for select
  using (public.is_circle_member(circle_id));

-- A member can post, but only as themselves.
create policy "Members can send messages as themselves"
  on public.circle_messages
  for insert
  with check (sender_id = auth.uid() and public.is_circle_member(circle_id));

-- Members can delete their own messages (typos happen).
create policy "Members can delete their own messages"
  on public.circle_messages
  for delete
  using (sender_id = auth.uid());
