-- Circle fasting signal: a fifth opt-in sharing toggle alongside
-- streak / points / checklist / quran_pages, exposing only "fasted
-- today" (a daily_records row for current_date with
-- fasting_type = 'fard' — the Ramadan tracker's per-day log).
-- This is the family-visibility item deferred as a non-goal in
-- docs/specs/ramadan-fasting-tracker.md.

alter table public.circle_members
  add column if not exists share_fasting boolean not null default false;

-- update_circle_sharing gains p_share_fasting with a DEFAULT of false
-- so already-released clients calling with the old five named
-- parameters keep working unchanged (they just clear a toggle they
-- don't know about).
drop function if exists public.update_circle_sharing(
  uuid, boolean, boolean, boolean, boolean
);

create function public.update_circle_sharing(
  p_circle_id uuid,
  p_share_streak boolean,
  p_share_points boolean,
  p_share_checklist_done boolean,
  p_share_quran_pages boolean,
  p_share_fasting boolean default false
) returns void
language sql
security definer
set search_path = public
as $$
  update public.circle_members
  set share_streak = p_share_streak,
      share_points = p_share_points,
      share_checklist_done = p_share_checklist_done,
      share_quran_pages = p_share_quran_pages,
      share_fasting = p_share_fasting
  where circle_id = p_circle_id and user_id = auth.uid();
$$;

revoke all on function public.update_circle_sharing(
  uuid, boolean, boolean, boolean, boolean, boolean
) from public, anon;
grant execute on function public.update_circle_sharing(
  uuid, boolean, boolean, boolean, boolean, boolean
) to authenticated;

-- get_circle_leaderboard appends fasted_today + share_fasting (last,
-- so existing clients reading by column name are unaffected).
drop function if exists public.get_circle_leaderboard(uuid);

create function public.get_circle_leaderboard(p_circle_id uuid)
returns table (
  user_id uuid,
  username text,
  avatar_emoji text,
  current_streak int,
  total_points int,
  quran_pages int,
  checklist_done_today boolean,
  joined_at timestamptz,
  share_streak boolean,
  share_points boolean,
  share_checklist_done boolean,
  share_quran_pages boolean,
  fasted_today boolean,
  share_fasting boolean
)
language plpgsql
security definer
set search_path = "public"
as $$
begin
  if not exists (
    select 1 from "public".circle_members cm
    where cm.circle_id = p_circle_id and cm.user_id = auth.uid()
  ) then
    raise exception 'Not a member of this circle' using errcode = 'P0001';
  end if;

  return query
  select
    m.user_id,
    p.username,
    p.avatar_emoji,
    case when m.share_streak then coalesce(p.current_streak, 0) else null end,
    case when m.share_points then coalesce(p.total_points, 0) else null end,
    case when m.share_quran_pages then coalesce(p.quran_pages, 0) else null end,
    case when m.share_checklist_done then
      exists(
        select 1 from "public".daily_records d
        where d.user_id = m.user_id
          and d.date = current_date
          and d.net_points > 0
      )
    else null end,
    m.joined_at,
    m.share_streak,
    m.share_points,
    m.share_checklist_done,
    m.share_quran_pages,
    case when m.share_fasting then
      exists(
        select 1 from "public".daily_records d
        where d.user_id = m.user_id
          and d.date = current_date
          and d.fasting_type = 'fard'
      )
    else null end,
    m.share_fasting
  from "public".circle_members m
  left join "public".profiles p on p.id = m.user_id
  where m.circle_id = p_circle_id;
end;
$$;

revoke all on function "public".get_circle_leaderboard(uuid) from public, anon;
grant execute on function "public".get_circle_leaderboard(uuid) to authenticated;
