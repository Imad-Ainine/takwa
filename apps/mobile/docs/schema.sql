<!--
Regenerated from the live Supabase project (fmmgiykwebwruhxeztvs) on 2027-01-01.
Source of truth for applying schema changes remains supabase/migrations/ in this
repo; this file is a readable snapshot of the live database. Regenerate it after
schema changes instead of trusting it as the schema definition.
-->

## Table `achievements`

### Columns

| Name | Type | Constraints |
|------|------|-------------|
| `id` | `int8` | Primary Identity |
| `user_id` | `uuid` |  |
| `type` | `text` |  |
| `title_ar` | `text` |  Nullable |
| `desc_ar` | `text` |  Nullable |
| `emoji` | `text` |  Nullable |
| `points_reward` | `int4` |  Nullable |
| `earned_at` | `timestamptz` |  Nullable |

## Table `adhkar`

### Columns

| Name | Type | Constraints |
|------|------|-------------|
| `id` | `uuid` | Primary |
| `category` | `text` |  |
| `title` | `text` |  |
| `text` | `text` |  |
| `translation` | `text` |  Nullable |
| `benefits` | `text` |  Nullable |
| `recommended_count` | `int4` |  Nullable |
| `sort_order` | `int4` |  Nullable |
| `source` | `text` |  Nullable |
| `code` | `int4` |  Nullable |
| `category_id` | `uuid` |  Nullable |

## Table `adhkar_categories`

### Columns

| Name | Type | Constraints |
|------|------|-------------|
| `id` | `uuid` | Primary |
| `name_ar` | `text` |  |
| `emoji` | `text` |  Nullable |
| `sort_order` | `int4` |  Nullable |

## Table `asma_allah`

### Columns

| Name | Type | Constraints |
|------|------|-------------|
| `number` | `int4` | Primary |
| `name` | `text` |  |
| `transliteration` | `text` |  Nullable |
| `meaning` | `text` |  Nullable |
| `explanation` | `text` |  Nullable |
| `dua` | `text` |  Nullable |
| `quran_ref` | `text` |  Nullable |

## Table `book_reading_progress`

### Columns

| Name | Type | Constraints |
|------|------|-------------|
| `id` | `uuid` | Primary |
| `user_id` | `uuid` |  |
| `book_id` | `text` |  |
| `chapter_index` | `int4` |  |
| `page_index` | `int4` |  |
| `read_pages` | `jsonb` |  Nullable |
| `updated_at` | `timestamptz` |  Nullable |
| `pdf_page` | `int4` |  |
| `total_pdf_pages` | `int4` |  |
| `reading_seconds` | `int8` |  |

## Table `books`

### Columns

| Name | Type | Constraints |
|------|------|-------------|
| `id` | `text` | Primary |
| `title_ar` | `text` |  |
| `title_en` | `text` |  |
| `author_ar` | `text` |  |
| `author_en` | `text` |  |
| `description_ar` | `text` |  |
| `emoji` | `text` |  Nullable |
| `category` | `text` |  |
| `cover_url` | `text` |  Nullable |
| `pdf_url` | `text` |  Nullable |
| `publish_year` | `int4` |  Nullable |
| `cover_color` | `text` |  Nullable |
| `cover_color_2` | `text` |  Nullable |
| `created_at` | `timestamptz` |  Nullable |
| `updated_at` | `timestamptz` |  Nullable |

## Table `circle_members`

### Columns

| Name | Type | Constraints |
|------|------|-------------|
| `circle_id` | `uuid` | Primary |
| `user_id` | `uuid` | Primary |
| `joined_at` | `timestamptz` |  |
| `share_streak` | `bool` |  |
| `share_points` | `bool` |  |
| `share_checklist_done` | `bool` |  |
| `share_quran_pages` | `bool` |  |

## Table `circle_reactions`

### Columns

| Name | Type | Constraints |
|------|------|-------------|
| `id` | `uuid` | Primary |
| `circle_id` | `uuid` |  |
| `from_user_id` | `uuid` |  |
| `to_user_id` | `uuid` |  |
| `phrase_key` | `text` |  |
| `created_at` | `timestamptz` |  |

## Table `circles`

### Columns

| Name | Type | Constraints |
|------|------|-------------|
| `id` | `uuid` | Primary |
| `owner_id` | `uuid` |  |
| `name` | `text` |  |
| `invite_code` | `text` |  |
| `created_at` | `timestamptz` |  |

## Table `community_adhkar`

### Columns

| Name | Type | Constraints |
|------|------|-------------|
| `id` | `uuid` | Primary |
| `shared_by` | `uuid` |  Nullable |
| `text_ar` | `text` |  |
| `count` | `int4` |  Nullable |
| `category_hint` | `text` |  Nullable |
| `likes` | `int4` |  Nullable |
| `approved` | `bool` |  Nullable |
| `created_at` | `timestamptz` |  Nullable |

## Table `community_duas`

### Columns

| Name | Type | Constraints |
|------|------|-------------|
| `id` | `uuid` | Primary |
| `shared_by` | `uuid` |  Nullable |
| `title_ar` | `text` |  |
| `text_ar` | `text` |  |
| `occasion` | `text` |  Nullable |
| `source` | `text` |  Nullable |
| `emoji` | `text` |  Nullable |
| `likes` | `int4` |  Nullable |
| `approved` | `bool` |  Nullable |
| `created_at` | `timestamptz` |  Nullable |

## Table `custom_ibadah`

### Columns

| Name | Type | Constraints |
|------|------|-------------|
| `id` | `int4` | Primary |
| `user_id` | `uuid` | Primary |
| `name_ar` | `text` |  |
| `emoji` | `text` |  Nullable |
| `is_positive` | `bool` |  Nullable |
| `points` | `int4` |  Nullable |
| `is_active` | `bool` |  Nullable |
| `sort_order` | `int4` |  Nullable |
| `created_at` | `timestamptz` |  Nullable |

## Table `custom_ibadah_log`

### Columns

| Name | Type | Constraints |
|------|------|-------------|
| `id` | `uuid` | Primary |
| `user_id` | `uuid` |  |
| `ibadah_id` | `int4` |  |
| `date` | `date` |  |
| `done` | `bool` |  Nullable |
| `count` | `int4` |  Nullable |
| `created_at` | `timestamptz` |  Nullable |

## Table `daily_records`

### Columns

| Name | Type | Constraints |
|------|------|-------------|
| `user_id` | `uuid` | Primary |
| `date` | `date` | Primary |
| `fajr_status` | `text` |  Nullable |
| `dhuhr_status` | `text` |  Nullable |
| `asr_status` | `text` |  Nullable |
| `maghrib_status` | `text` |  Nullable |
| `isha_status` | `text` |  Nullable |
| `night_prayer` | `bool` |  Nullable |
| `witr` | `bool` |  Nullable |
| `rawatib` | `int4` |  Nullable |
| `quran_pages` | `int4` |  Nullable |
| `quran_verses` | `int4` |  Nullable |
| `quran_juzaa` | `float4` |  Nullable |
| `morning_adhkar` | `bool` |  Nullable |
| `evening_adhkar` | `bool` |  Nullable |
| `after_prayer_adhkar` | `bool` |  Nullable |
| `tasbeeh_count` | `int4` |  Nullable |
| `fasting_type` | `text` |  Nullable |
| `sadaqah` | `bool` |  Nullable |
| `sadaqah_amount` | `float4` |  Nullable |
| `net_points` | `int4` |  Nullable |
| `taqwa_points` | `int4` |  Nullable |
| `deducted_points` | `int4` |  Nullable |
| `mood` | `text` |  Nullable |
| `notes` | `text` |  Nullable |
| `created_at` | `timestamptz` |  Nullable |
| `updated_at` | `timestamptz` |  Nullable |
| `ghadh_basar` | `bool` |  Nullable |

## Table `douaa_categories`

### Columns

| Name | Type | Constraints |
|------|------|-------------|
| `id` | `uuid` | Primary |
| `name_ar` | `text` |  |
| `emoji` | `text` |  Nullable |
| `sort_order` | `int4` |  Nullable |

## Table `douaa_content`

### Columns

| Name | Type | Constraints |
|------|------|-------------|
| `id` | `uuid` | Primary |
| `category_id` | `uuid` |  Nullable |
| `title_ar` | `text` |  |
| `text_ar` | `text` |  |
| `reference` | `text` |  Nullable |
| `sort_order` | `int4` |  Nullable |

## Table `profiles`

### Columns

| Name | Type | Constraints |
|------|------|-------------|
| `id` | `uuid` | Primary |
| `username` | `text` |  Nullable |
| `email` | `text` |  Nullable |
| `avatar_emoji` | `text` |  Nullable |
| `total_points` | `int4` |  Nullable |
| `current_streak` | `int4` |  Nullable |
| `highest_streak` | `int4` |  Nullable |
| `quran_pages` | `int4` |  Nullable |
| `created_at` | `timestamptz` |  Nullable |
| `updated_at` | `timestamptz` |  Nullable |
| `gender` | `text` |  Nullable |

## Table `prohibitions_log`

### Columns

| Name | Type | Constraints |
|------|------|-------------|
| `id` | `uuid` | Primary |
| `user_id` | `uuid` |  |
| `record_id` | `int4` |  Nullable |
| `date` | `date` |  |
| `category` | `text` |  |
| `committed` | `bool` |  Nullable |
| `times_count` | `int4` |  Nullable |
| `deduct_points` | `int4` |  Nullable |
| `notes` | `text` |  Nullable |
| `created_at` | `timestamptz` |  Nullable |

## Table `reminders`

### Columns

| Name | Type | Constraints |
|------|------|-------------|
| `id` | `uuid` | Primary |
| `user_id` | `uuid` |  |
| `local_id` | `int4` |  |
| `title` | `text` |  |
| `icon_name` | `text` |  |
| `time` | `text` |  |
| `is_enabled` | `bool` |  |
| `created_at` | `timestamptz` |  Nullable |
| `updated_at` | `timestamptz` |  Nullable |

## Table `user_adhkar`

### Columns

| Name | Type | Constraints |
|------|------|-------------|
| `id` | `uuid` | Primary |
| `user_id` | `uuid` |  |
| `text_ar` | `text` |  |
| `count` | `int4` |  Nullable |
| `category_hint` | `text` |  Nullable |
| `created_at` | `timestamptz` |  Nullable |

## Table `user_duas`

### Columns

| Name | Type | Constraints |
|------|------|-------------|
| `id` | `uuid` | Primary |
| `user_id` | `uuid` |  |
| `title_ar` | `text` |  |
| `text_ar` | `text` |  |
| `occasion` | `text` |  Nullable |
| `source` | `text` |  Nullable |
| `emoji` | `text` |  Nullable |
| `created_at` | `timestamptz` |  Nullable |

## Table `user_settings`

### Columns

| Name | Type | Constraints |
|------|------|-------------|
| `user_id` | `uuid` | Primary |
| `madhab` | `text` |  Nullable |
| `ramadan_mode` | `text` |  Nullable |
| `calc_method` | `text` |  Nullable |
| `prayer_reminder` | `text` |  Nullable |
| `muhasaba_reminder` | `text` |  Nullable |
| `evening_reminder_time` | `text` |  Nullable |
| `language` | `text` |  Nullable |
| `wake_up_before_fajr` | `text` |  Nullable |
| `morning_adhkar_reminder` | `text` |  Nullable |
| `evening_adhkar_reminder` | `text` |  Nullable |
| `favorite_adhkar` | `jsonb` |  Nullable |
| `favorite_duas` | `jsonb` |  Nullable |
| `created_at` | `timestamptz` |  Nullable |
| `updated_at` | `timestamptz` |  Nullable |
| `pre_adhan_notif` | `bool` |  Nullable |
| `iqama_notif` | `bool` |  Nullable |
| `wake_up_time` | `text` |  Nullable |
| `daily_duas_on` | `bool` |  Nullable |
| `special_reminders_on` | `bool` |  Nullable |
| `fasting_reminders_on` | `bool` |  Nullable |
| `theme_mode` | `text` |  Nullable |
| `adhkar_notif_enabled` | `bool` |  Nullable |
| `morning_adhkar_time` | `text` |  Nullable |
| `evening_adhkar_time` | `text` |  Nullable |
| `sleep_adhkar_time` | `text` |  Nullable |
| `after_fajr_adhkar` | `bool` |  Nullable |
| `after_asr_adhkar` | `bool` |  Nullable |
| `adhan_sound` | `text` |  Nullable |
| `overlay_popups_enabled` | `bool` |  Nullable |
| `adhan_sound_enabled` | `bool` |  Nullable |
| `adhan_screen_enabled` | `bool` |  Nullable |
| `popup_interval_minutes` | `int4` |  Nullable |
| `adhan_mode` | `text` |  Nullable |
| `adhan_volume_level` | `float8` |  Nullable |
| `silent_mode_enabled` | `bool` |  Nullable |
| `silent_vibration_enabled` | `bool` |  Nullable |
| `silent_mode_alert_style` | `text` |  Nullable |
| `silent_adhan_prayers` | `text` |  Nullable |
| `silent_notif_prayers` | `text` |  Nullable |
| `flip_to_silence_enabled` | `bool` |  Nullable |
| `adhan_alarm_enabled` | `bool` |  Nullable |
| `wake_screen_enabled` | `bool` |  Nullable |
| `ongoing_notif_enabled` | `bool` |  Nullable |
| `auto_silent_after_adhan` | `bool` |  Nullable |
| `adhan_in_silent_enabled` | `bool` |  Nullable |
| `notifs_in_silent_enabled` | `bool` |  Nullable |
| `vibrate_with_adhan` | `bool` |  Nullable |
| `silent_duration_mins` | `int4` |  Nullable |
| `high_latitude_rule` | `text` |  Nullable |
| `fajr_offset` | `int4` |  Nullable |
| `sunrise_offset` | `int4` |  Nullable |
| `dhuhr_offset` | `int4` |  Nullable |
| `asr_offset` | `int4` |  Nullable |
| `maghrib_offset` | `int4` |  Nullable |
| `isha_offset` | `int4` |  Nullable |
| `sleep_adhkar_reminder` | `bool` |  Nullable |
| `adhkar_after_prayer_minutes` | `int4` |  Nullable |
| `dua_reminder_time` | `text` |  Nullable |
| `friday_kahf_reminder_time` | `text` |  Nullable |
| `friday_salawat_reminder_time` | `text` |  Nullable |
| `digest_enabled` | `bool` |  Nullable |
| `digest_time` | `text` |  Nullable |
| `smart_silencing_enabled` | `bool` |  Nullable |
| `contextual_reminders_enabled` | `bool` |  Nullable |
| `reminder_bundling_enabled` | `bool` |  Nullable |
| `bundle_window_minutes` | `int4` |  Nullable |

## Table `circle_challenge_participations`

### Columns

| Name | Type | Constraints |
|------|------|-------------|
| `circle_id` | `uuid` | Primary |
| `user_id` | `uuid` | Primary |
| `challenge_id` | `text` | Primary |
| `display_name` | `text` |  |
| `duration_days` | `int4` |  |
| `joined_at` | `text` |  |
| `check_in_days` | `text[]` |  |
| `updated_at` | `timestamptz` |  |

## Table `circle_messages`

### Columns

| Name | Type | Constraints |
|------|------|-------------|
| `id` | `uuid` | Primary |
| `circle_id` | `uuid` |  |
| `sender_id` | `uuid` |  |
| `body` | `text` |  |
| `created_at` | `timestamptz` |  |

## Table `freemius_events`

### Columns

| Name | Type | Constraints |
|------|------|-------------|
| `id` | `int8` | Primary Identity |
| `event_uid` | `text` |  |
| `event_type` | `text` |  |
| `freemius_user_id` | `text` |  Nullable |
| `license_id` | `text` |  Nullable |
| `subscription_id` | `text` |  Nullable |
| `payload` | `jsonb` |  |
| `received_at` | `timestamptz` |  |
| `apply_status` | `text` |  |
| `apply_error` | `text` |  Nullable |
| `processed_at` | `timestamptz` |  Nullable |

## Table `khatma_sessions`

### Columns

| Name | Type | Constraints |
|------|------|-------------|
| `id` | `text` | Primary |
| `user_id` | `uuid` | Primary |
| `label` | `text` |  |
| `type` | `text` |  |
| `start_date` | `timestamptz` |  |
| `end_date` | `timestamptz` |  Nullable |
| `completed_date` | `timestamptz` |  Nullable |
| `cancelled_date` | `timestamptz` |  Nullable |
| `start_page` | `int4` |  |
| `current_page` | `int4` |  |
| `pages_read` | `int4` |  |
| `notifications_enabled` | `bool` |  |
| `daily_pages` | `int4` |  Nullable |
| `total_reading_seconds` | `int4` |  |
| `reading_sessions_count` | `int4` |  |
| `created_at` | `timestamptz` |  |
| `updated_at` | `timestamptz` |  |

## Table `mosque_admins`

### Columns

| Name | Type | Constraints |
|------|------|-------------|
| `mosque_id` | `text` | Primary |
| `user_id` | `uuid` | Primary |
| `created_at` | `timestamptz` |  |

## Table `mosque_reviews`

### Columns

| Name | Type | Constraints |
|------|------|-------------|
| `id` | `uuid` | Primary |
| `mosque_id` | `text` |  |
| `user_id` | `uuid` |  |
| `author_name` | `text` |  |
| `rating` | `int4` |  |
| `text_en` | `text` |  |
| `text_ar` | `text` |  |
| `created_at` | `timestamptz` |  |

## Table `premium_entitlements`

### Columns

| Name | Type | Constraints |
|------|------|-------------|
| `user_id` | `uuid` | Primary |
| `source` | `text` |  |
| `status` | `text` |  |
| `plan_id` | `text` |  Nullable |
| `plan_title` | `text` |  Nullable |
| `is_trial` | `bool` |  |
| `cancel_at_period_end` | `bool` |  |
| `current_period_end` | `timestamptz` |  Nullable |
| `email` | `text` |  Nullable |
| `freemius_user_id` | `text` |  Nullable |
| `license_id` | `text` |  Nullable |
| `subscription_id` | `text` |  Nullable |
| `last_event_id` | `int8` |  Nullable |
| `created_at` | `timestamptz` |  |
| `updated_at` | `timestamptz` |  |

## Table `qada_counters`

### Columns

| Name | Type | Constraints |
|------|------|-------------|
| `user_id` | `uuid` | Primary |
| `prayer_name` | `text` | Primary |
| `owed_count` | `int4` |  |
| `completed_count` | `int4` |  |
| `updated_at` | `timestamptz` |  |

## Table `quran_bookmarks`

### Columns

| Name | Type | Constraints |
|------|------|-------------|
| `id` | `uuid` | Primary |
| `user_id` | `uuid` |  |
| `surah_num` | `int4` |  |
| `ayah_num` | `int4` |  |
| `page` | `int4` |  |
| `surah_name` | `text` |  |
| `saved_at` | `timestamptz` |  |
| `created_at` | `timestamptz` |  |

## Table `quran_last_read`

### Columns

| Name | Type | Constraints |
|------|------|-------------|
| `user_id` | `uuid` | Primary |
| `surah_num` | `int4` |  |
| `ayah_num` | `int4` |  |
| `page` | `int4` |  |
| `surah_name` | `text` |  |
| `saved_at` | `timestamptz` |  |
| `updated_at` | `timestamptz` |  |

## Table `scholar_questions`

### Columns

| Name | Type | Constraints |
|------|------|-------------|
| `id` | `uuid` | Primary |
| `user_id` | `uuid` |  |
| `scholar_id` | `text` |  Nullable |
| `category_id` | `text` |  |
| `name` | `text` |  Nullable |
| `question` | `text` |  |
| `status` | `text` |  |
| `answer` | `text` |  Nullable |
| `answered_by` | `uuid` |  Nullable |
| `answered_at` | `timestamptz` |  Nullable |
| `created_at` | `timestamptz` |  |
| `updated_at` | `timestamptz` |  |

## Table `scholars`

### Columns

| Name | Type | Constraints |
|------|------|-------------|
| `id` | `text` | Primary |
| `user_id` | `uuid` |  Nullable |
| `name_en` | `text` |  |
| `name_ar` | `text` |  |
| `specialization_en` | `text` |  |
| `specialization_ar` | `text` |  |
| `affiliation_en` | `text` |  |
| `affiliation_ar` | `text` |  |
| `verified` | `bool` |  |
| `is_active` | `bool` |  |
| `created_at` | `timestamptz` |  |

## Table `volunteer_applications`

### Columns

| Name | Type | Constraints |
|------|------|-------------|
| `id` | `uuid` | Primary |
| `need_id` | `text` |  |
| `mosque_id` | `text` |  |
| `user_id` | `uuid` |  |
| `status` | `text` |  |
| `created_at` | `timestamptz` |  |
