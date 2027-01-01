-- ─────────────────────────────────────────────────────────────
-- The smart-notification settings added to UserPreferences
-- (apps/mobile/lib/features/settings/data/user_preferences.dart)
-- were pushed by toMap() but never gained matching user_settings
-- columns: the Friday Kahf/Salawat reminder times, the daily digest
-- toggle + time, smart silencing, contextual (location) reminders,
-- and reminder bundling + its window. Because
-- SyncManager.syncSettings() upserts the entire toMap() in one
-- PostgREST call, one key without a column rejects the whole push
-- for every setting — the same bug already fixed in
-- 20260912130000_add_missing_prayer_offset_columns_to_user_settings.sql
-- and 20260925120000_add_adhkar_reminder_columns_to_user_settings.sql.
--
-- Types match what toMap() actually sends (times are 'HH:mm' text,
-- toggles are bool, the bundle window is int), and every default
-- equals the Dart default so a pull on a fresh device reproduces
-- the in-app defaults.
-- ─────────────────────────────────────────────────────────────

alter table public.user_settings
  add column if not exists friday_kahf_reminder_time text default '09:00',
  add column if not exists friday_salawat_reminder_time text default '13:00',
  add column if not exists digest_enabled bool default false,
  add column if not exists digest_time text default '08:00',
  add column if not exists smart_silencing_enabled bool default false,
  add column if not exists contextual_reminders_enabled bool default false,
  add column if not exists reminder_bundling_enabled bool default true,
  add column if not exists bundle_window_minutes int4 default 10;
