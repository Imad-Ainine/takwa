-- Per-prayer adhan sounds: UserPreferences.toMap() pushes this key in the
-- settings upsert ('adhan_sounds_by_prayer', a JSON object mapping prayer
-- keys to adhan asset filenames). Without the column the whole settings
-- push fails. The app reads it back tolerantly (missing/garbage -> {}).
alter table public.user_settings
  add column if not exists adhan_sounds_by_prayer text;
