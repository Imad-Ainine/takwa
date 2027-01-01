# Spec: Sadaqah (Charity) Tracker

## Status
Implemented. Amount entry lives in the checklist (`_SadaqahAmountField` in
`checklist_screen.dart`, revealed when the daily Sadaqah toggle is on — R1) and in the
tracker screen (`lib/features/sadaqah/`, reachable from the Home features grid) showing
week/month/all-time totals and a reverse-chronological history (R2–R4), all over the
existing `DailyRecords.sadaqahAmount` column. Tests:
`apps/mobile/test/core/database/sadaqah_and_qada_test.dart`.

### What exists today
- `DailyRecords.sadaqah` (bool) — toggle in checklist, fully functional
- `DailyRecords.sadaqahAmount` (real) — column exists in schema and syncs to Supabase,
  but **nothing in the app writes to it or displays it**

### What's missing (this spec's goals)
- Amount entry UI when toggling Sadaqah on
- Tracker screen showing totals and history
- Any display of amount values anywhere in the app

Deviations from the draft, both deliberate (apply once implemented):
- `DailyRecords.sadaqahAmount` stays `NOT NULL DEFAULT 0`. SQLite can only drop a NOT NULL
  by rebuilding the table, and `daily_records` is under FKs; "logged with no amount" is a
  display state (`sadaqahLoggedNoAmount`) rather than a schema one.
- Currency is a local-only, display-only label (`sadaqah_currency` in `user_settings`,
  edited from the tracker header). It is not in `UserPreferences.toMap()`, so it never
  reaches Supabase sync, and amounts are never converted — same simplification the Zakat
  calculator makes.

## Context

`DailyRecords.sadaqah` (bool) and `DailyRecords.sadaqahAmount` (real) already exist in
the schema (`apps/mobile/lib/core/database/app_database.dart:65`), and sync to Supabase
(`daily_records.sadaqah_amount` in `apps/mobile/docs/schema.sql:185`). In practice, only
`sadaqah` (a plain yes/no toggle) is ever set from the UI — via
`DailyRecordDao.toggleSadaqah` in `checklist_screen.dart:1030`.
`sadaqahAmount` is written only when *pulling* a remote row
(`daos.dart:517`); nothing in the app ever lets a user enter an amount, and nothing
displays a running total or history. The column has existed since the schema's design but
was never wired to any input or view.

## Goals

1. Let the user optionally log an amount (in whatever currency/unit they choose, same
   free-text-currency approach as the Zakat calculator) alongside the existing daily
   Sadaqah toggle.
2. A dedicated screen showing total given this week/month/all-time and a simple
   chronological history list — reusing the existing `DailyRecords` rows rather than a
   new table, since the data already lives there.

## Non-goals

- Multi-currency conversion or totals across mixed currencies — same simplification the
  Zakat calculator makes (a single free-text currency label, no conversion).
- Recipient tracking (who/where the charity went) — out of scope for v1.
- Recurring/pledged giving reminders — could reuse the existing `Reminders` feature later
  if requested; not built here. (Shipped 2027-01-01: the tracker has a "Set weekly
  reminder" shortcut opening the shared reminder sheet pre-filled for Friday with the
  sadaqah icon. That work also fixed custom reminders never being scheduled at all —
  they now program real daily/weekly alarms; see `ReminderTime` in
  `features/reminders/domain/reminder_time.dart`.)

## Functional requirements (EARS)

- R1: WHEN the user toggles Sadaqah on for today in the checklist, THE SYSTEM SHALL
  reveal an optional amount field (already-existing `sadaqahAmount` column) instead of
  only recording the boolean.
- R2: WHEN the user opens the Sadaqah tracker screen, THE SYSTEM SHALL show total amount
  given this week, this month, and all-time, computed from existing `DailyRecords` rows
  where `sadaqah` is true.
- R3: WHEN the user opens the Sadaqah tracker screen, THE SYSTEM SHALL list past
  Sadaqah-logged days in reverse chronological order with their amount (if any).
- R4: IF a Sadaqah-logged day has no amount entered, THEN THE SYSTEM SHALL show it in the
  history as logged-without-amount rather than as 0 (a real 0 and "didn't say" are not the
  same fact).

## Data model

None — reuses `DailyRecords.sadaqah` / `sadaqahAmount`, already present and already
syncing. This is a UI-only gap being closed, not a schema gap.
