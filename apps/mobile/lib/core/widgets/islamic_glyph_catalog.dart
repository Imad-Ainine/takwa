import 'package:flutter/widgets.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';

import 'islamic_glyph_emoji3d.dart';

/// How an [IslamicGlyph] gets its pixels.
///
/// The app's icon slots are fed plain strings — persisted model fields such as
/// `Dua.emoji`, `Book.emoji`, `AchievementDefinition.emoji`, plus string
/// arguments on private row widgets — so the string is a *reference* to a
/// source rather than the source itself. [resolveIslamicGlyph] turns it into
/// one of these.
enum IslamicGlyphKind {
  /// The platform's colour emoji. Always available, never tintable, and the
  /// box it lays out is the font's line box rather than `size × size`.
  emoji,

  /// A glyph from an icon font (`flutter_islamic_icons`, Material). Scales,
  /// tints, costs no asset bytes.
  icon,

  /// A vector asset. Tinted by default: these ship as single-colour line art
  /// drawn on the same 24×24 grid and stroke weight as the icon fonts, so an
  /// SVG and a font glyph at the same `size` read as one family.
  svg,

  /// A raster asset (`.png`/`.jpg`/`.webp`). Full colour by default — pass an
  /// explicit `color:` at the call site to tint it.
  png,

  /// A Lottie animation (`.lottie`/`.json`). Carries its own colours, so it
  /// cannot be tinted.
  lottie,
}

/// One icon's paint recipe. Build one with a named constructor; every kind
/// except [IslamicGlyphSource.emoji] also carries the emoji it degrades to when
/// its asset is missing or fails to decode.
@immutable
class IslamicGlyphSource {
  const IslamicGlyphSource._({
    required this.kind,
    required this.emoji,
    required this.icon,
    required this.asset,
    required this.tintable,
    required this.repeat,
    this.hiResAsset = '',
    this.followsTextSize = false,
  });

  const IslamicGlyphSource.emoji(String char)
    : this._(
        kind: IslamicGlyphKind.emoji,
        emoji: char,
        icon: null,
        asset: '',
        tintable: false,
        repeat: true,
      );

  const IslamicGlyphSource.icon(
    IconData glyph, {
    String fallbackEmoji = '',
  }) : this._(
         kind: IslamicGlyphKind.icon,
         emoji: fallbackEmoji,
         icon: glyph,
         asset: '',
         tintable: true,
         repeat: true,
       );

  const IslamicGlyphSource.svg(
    String path, {
    String fallbackEmoji = '',
    bool tintable = true,
  }) : this._(
         kind: IslamicGlyphKind.svg,
         emoji: fallbackEmoji,
         icon: null,
         asset: path,
         tintable: tintable,
         repeat: true,
       );

  const IslamicGlyphSource.png(
    String path, {
    String fallbackEmoji = '',
    bool tintable = false,
    bool followsTextSize = false,
  }) : this._(
         kind: IslamicGlyphKind.png,
         emoji: fallbackEmoji,
         icon: null,
         asset: path,
         tintable: tintable,
         repeat: true,
         followsTextSize: followsTextSize,
       );

  const IslamicGlyphSource.lottie(
    String path, {
    String fallbackEmoji = '',
    bool repeat = true,
  }) : this._(
         kind: IslamicGlyphKind.lottie,
         emoji: fallbackEmoji,
         icon: null,
         asset: path,
         tintable: false,
         repeat: repeat,
       );

  final IslamicGlyphKind kind;

  /// Rendered instead of this source when it cannot be painted. Empty means
  /// "there is nothing sensible to fall back to" and draws a placeholder.
  final String emoji;
  final IconData? icon;
  final String asset;

  /// Whether an absent `color:` at the call site still picks up the ambient
  /// icon colour. False for full-colour art, which would lose its meaning.
  final bool tintable;
  final bool repeat;

  /// A larger render of [asset] to use once the box passes [_hiResFrom], for
  /// rasters that would otherwise go soft on a cover or a disc. Empty when the
  /// single render is enough.
  final String hiResAsset;

  /// Whether an omitted `size:` inherits the ambient text size the way an emoji
  /// does, instead of taking the widget's 24px default. True for the auto-mapped
  /// emoji renders, which replaced an emoji mid-sentence.
  final bool followsTextSize;
}

/// A registered icon: where it comes from, and what to call it out loud.
@immutable
class IslamicGlyphEntry {
  const IslamicGlyphEntry(this.source, {this.description});

  final IslamicGlyphSource source;

  /// Default screen-reader text. English, because the catalogue is a `const`
  /// map and cannot reach `AppLocalizations` — a call site that has a
  /// localized string should pass `semanticLabel:` and win.
  final String? description;
}

const _mosque = IslamicGlyphEntry(
  IslamicGlyphSource.svg('assets/icons/mosque.svg', fallbackEmoji: '🕌'),
  description: 'Mosque',
);
const _crescent = IslamicGlyphEntry(
  IslamicGlyphSource.svg('assets/icons/crescent.svg', fallbackEmoji: '🌙'),
  description: 'Crescent moon',
);
const _dawn = IslamicGlyphEntry(
  IslamicGlyphSource.svg('assets/icons/dawn.svg', fallbackEmoji: '🌅'),
  description: 'Dawn',
);
const _midday = IslamicGlyphEntry(
  IslamicGlyphSource.svg('assets/icons/midday.svg', fallbackEmoji: '☀️'),
  description: 'Midday',
);
const _afternoon = IslamicGlyphEntry(
  IslamicGlyphSource.svg('assets/icons/afternoon.svg', fallbackEmoji: '🌇'),
  description: 'Late afternoon',
);
const _sunset = IslamicGlyphEntry(
  IslamicGlyphSource.svg('assets/icons/sunset.svg', fallbackEmoji: '🌆'),
  description: 'Sunset',
);
const _night = IslamicGlyphEntry(
  IslamicGlyphSource.svg('assets/icons/night.svg', fallbackEmoji: '🌃'),
  description: 'Night',
);
const _prayer = IslamicGlyphEntry(
  IslamicGlyphSource.icon(FlutterIslamicIcons.prayer, fallbackEmoji: '🤲'),
  description: 'Prayer',
);
const _dua = IslamicGlyphEntry(
  IslamicGlyphSource.icon(FlutterIslamicIcons.takbir, fallbackEmoji: '🤲'),
  description: 'Raised hands in supplication',
);
const _beads = IslamicGlyphEntry(
  IslamicGlyphSource.svg('assets/icons/prayer-beads.svg', fallbackEmoji: '📿'),
  description: 'Prayer beads',
);
const _book = IslamicGlyphEntry(
  IslamicGlyphSource.svg('assets/icons/open-book.svg', fallbackEmoji: '📖'),
  description: 'Open book',
);
const _books = IslamicGlyphEntry(
  IslamicGlyphSource.svg('assets/icons/book-stack.svg', fallbackEmoji: '📚'),
  description: 'Bookshelf',
);
const _kaaba = IslamicGlyphEntry(
  IslamicGlyphSource.svg('assets/icons/kaaba.svg', fallbackEmoji: '🕋'),
  description: 'Kaaba',
);
const _compass = IslamicGlyphEntry(
  IslamicGlyphSource.svg('assets/icons/qibla-compass.svg', fallbackEmoji: '🧭'),
  description: 'Compass',
);
const _lantern = IslamicGlyphEntry(
  IslamicGlyphSource.svg('assets/icons/lantern.svg', fallbackEmoji: '🏮'),
  description: 'Ramadan lantern',
);
const _rubElHizb = IslamicGlyphEntry(
  IslamicGlyphSource.svg('assets/icons/rub-el-hizb.svg', fallbackEmoji: '۞'),
  description: 'Rub el Hizb',
);

/// The icon catalogue: a semantic key, the emoji it replaces, and sometimes a
/// prayer-time alias, all pointing at the same entry.
///
/// Deliberately narrow. Everything not listed here keeps rendering as the
/// emoji it always was, which matters where the emoji is content rather than
/// chrome — a grid of achievements tinted `✨🌿💎🥘` would look half-migrated
/// if only some of them resolved to line icons. Widen it by adding an entry
/// and its aliases; no call site changes.
const Map<String, IslamicGlyphEntry> islamicGlyphCatalog = {
  'mosque': _mosque,
  '🕌': _mosque,

  'crescent': _crescent,
  'moon': _crescent,
  '🌙': _crescent,

  'fajr': _dawn,
  'dawn': _dawn,
  'sunrise': _dawn,
  '🌅': _dawn,

  'dhuhr': _midday,
  'midday': _midday,
  '🌤': _midday,
  '☀️': _midday,

  'asr': _afternoon,
  'afternoon': _afternoon,
  '🌇': _afternoon,

  'maghrib': _sunset,
  'sunset': _sunset,
  '🌆': _sunset,

  'isha': _night,
  'night': _night,
  '🌃': _night,

  'prayer': _prayer,
  'praying': _prayer,

  'dua': _dua,
  'supplication': _dua,
  '🤲': _dua,

  'beads': _beads,
  'tasbih': _beads,
  '📿': _beads,

  'book': _book,
  'quran-open': _book,
  '📖': _book,

  'books': _books,
  'library': _books,
  '📚': _books,

  'kaaba': _kaaba,
  '🕋': _kaaba,

  'compass': _compass,
  'qibla': _compass,
  '🧭': _compass,

  'lantern': _lantern,
  'fanous': _lantern,
  '🏮': _lantern,

  'rub-el-hizb': _rubElHizb,
  '۞': _rubElHizb,
};

/// Emoji that render as SalahIcons 3D artwork in `assets/salah3d/`. Keys are
/// emoji without U+FE0F. Checked before the Noto renders, so these win. The
/// settings gear is the one exception. It uses `assets/tamcon3d/settings.webp`
/// because SalahIcons has no gear.
const Map<String, IslamicGlyphEntry> kEmojiIcon3d = {
  '🕌': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/mosque.png', fallbackEmoji: '🕌', followsTextSize: true)),
  '🕋': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/kaaba.png', fallbackEmoji: '🕋', followsTextSize: true)),
  '🧭': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/qiblah-compass.png', fallbackEmoji: '🧭', followsTextSize: true)),
  '📿': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/tasbih.png', fallbackEmoji: '📿', followsTextSize: true)),
  '🌙': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/crescent.png', fallbackEmoji: '🌙', followsTextSize: true)),
  '☽': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/crescent.png', fallbackEmoji: '☽', followsTextSize: true)),
  '☪': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/crescent.png', fallbackEmoji: '☪', followsTextSize: true)),
  '✅': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/prayed-on-time.png', fallbackEmoji: '✅', followsTextSize: true)),
  '⏳': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/next-prayer-countdown.png', fallbackEmoji: '⏳', followsTextSize: true)),
  '👥': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/jamaah.png', fallbackEmoji: '👥', followsTextSize: true)),
  '📋': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/prayer-timetable.png', fallbackEmoji: '📋', followsTextSize: true)),
  '🤖': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/quran-app.png', fallbackEmoji: '🤖', followsTextSize: true)),
  '🏪': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/halal-groceries.png', fallbackEmoji: '🏪', followsTextSize: true)),
  '🌐': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/time-and-direction.png', fallbackEmoji: '🌐', followsTextSize: true)),
  '🛡': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/sutrah.png', fallbackEmoji: '🛡', followsTextSize: true)),
  '⚖': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/istikhara.png', fallbackEmoji: '⚖', followsTextSize: true)),
  '⚠': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/prayer-notification.png', fallbackEmoji: '⚠', followsTextSize: true)),
  '📂': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/quran-shelf.png', fallbackEmoji: '📂', followsTextSize: true)),
  '🔋': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/daily-reading-goal.png', fallbackEmoji: '🔋', followsTextSize: true)),
  '🪟': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/mashrabiya.png', fallbackEmoji: '🪟', followsTextSize: true)),
  '🌅': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/sunrise.png', fallbackEmoji: '🌅', followsTextSize: true)),
  '📖': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/mushaf.png', fallbackEmoji: '📖', followsTextSize: true)),
  '🤲': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/dua.png', fallbackEmoji: '🤲', followsTextSize: true)),
  '✨': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/geometric-star.png', fallbackEmoji: '✨', followsTextSize: true)),
  '⭐': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/geometric-star.png', fallbackEmoji: '⭐', followsTextSize: true)),
  '🌟': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/quran-reflections.png', fallbackEmoji: '🌟', followsTextSize: true)),
  '🔥': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/prayer-streak.png', fallbackEmoji: '🔥', followsTextSize: true)),
  '🏆': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/prayer-streak.png', fallbackEmoji: '🏆', followsTextSize: true)),
  '🏅': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/lesson-complete.png', fallbackEmoji: '🏅', followsTextSize: true)),
  '🔒': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/sutrah.png', fallbackEmoji: '🔒', followsTextSize: true)),
  '🔔': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/prayer-notification.png', fallbackEmoji: '🔔', followsTextSize: true)),
  '📱': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/quran-app.png', fallbackEmoji: '📱', followsTextSize: true)),
  '📲': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/quran-app-star.png', fallbackEmoji: '📲', followsTextSize: true)),
  '📧': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/giving-salam.png', fallbackEmoji: '📧', followsTextSize: true)),
  '✉': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/giving-salam.png', fallbackEmoji: '✉', followsTextSize: true)),
  '💬': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/ask-a-scholar.png', fallbackEmoji: '💬', followsTextSize: true)),
  '💡': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/learning-salah.png', fallbackEmoji: '💡', followsTextSize: true)),
  '📅': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/hijri-calendar.png', fallbackEmoji: '📅', followsTextSize: true)),
  '📚': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/dua-book.png', fallbackEmoji: '📚', followsTextSize: true)),
  '⏰': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/prayer-alarm.png', fallbackEmoji: '⏰', followsTextSize: true)),
  '⏱': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/iqamah-time.png', fallbackEmoji: '⏱', followsTextSize: true)),
  '🎵': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/adhan-audio-controls.png', fallbackEmoji: '🎵', followsTextSize: true)),
  '🎧': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/listen-quran.png', fallbackEmoji: '🎧', followsTextSize: true)),
  '🌿': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/istighfar.png', fallbackEmoji: '🌿', followsTextSize: true)),
  '🌱': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/new-muslim-guide.png', fallbackEmoji: '🌱', followsTextSize: true)),
  '🙏': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/dua.png', fallbackEmoji: '🙏', followsTextSize: true)),
  '👨': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/family-visit.png', fallbackEmoji: '👨', followsTextSize: true)),
  '👩': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/family-visit.png', fallbackEmoji: '👩', followsTextSize: true)),
  '👧': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/family-visit.png', fallbackEmoji: '👧', followsTextSize: true)),
  '👦': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/family-visit.png', fallbackEmoji: '👦', followsTextSize: true)),
  '💫': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/geometric-star.png', fallbackEmoji: '💫', followsTextSize: true)),
  '☀': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/dhuhr.png', fallbackEmoji: '☀', followsTextSize: true)),
  '⚙': IslamicGlyphEntry(IslamicGlyphSource.png('assets/tamcon3d/settings.webp', fallbackEmoji: '⚙', followsTextSize: true)),
  '🔍': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/search-ayah.png', fallbackEmoji: '🔍', followsTextSize: true)),
  '🌃': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/isha.png', fallbackEmoji: '🌃', followsTextSize: true)),
  '🌆': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/maghrib.png', fallbackEmoji: '🌆', followsTextSize: true)),
  '🌇': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/asr.png', fallbackEmoji: '🌇', followsTextSize: true)),
  '🌤': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/dhuhr.png', fallbackEmoji: '🌤', followsTextSize: true)),
  '📍': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/location-pin.png', fallbackEmoji: '📍', followsTextSize: true)),
  '📊': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/prayer-tracker.png', fallbackEmoji: '📊', followsTextSize: true)),
  '💰': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/zakat-calculator.png', fallbackEmoji: '💰', followsTextSize: true)),
  '💧': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/sadaqah.png', fallbackEmoji: '💧', followsTextSize: true)),
  '🔁': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/missed-prayer.png', fallbackEmoji: '🔁', followsTextSize: true)),
  '👨‍👩‍👧‍👦': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/halaqa.png', fallbackEmoji: '👨‍👩‍👧‍👦', followsTextSize: true)),
  '🌑': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/evening-adhkar.png', fallbackEmoji: '🌑', followsTextSize: true)),
  '🛌': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/sleep-adhkar.png', fallbackEmoji: '🛌', followsTextSize: true)),
  '🌊': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/dua-requests.png', fallbackEmoji: '🌊', followsTextSize: true)),
  '🌾': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/food-donation.png', fallbackEmoji: '🌾', followsTextSize: true)),
  '🫀': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/healing-dua.png', fallbackEmoji: '🫀', followsTextSize: true)),
  '❤': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/parents-dua.png', fallbackEmoji: '❤', followsTextSize: true)),
  '✈': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/travel-dua.png', fallbackEmoji: '✈', followsTextSize: true)),
  '🌧': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/rain-dua.png', fallbackEmoji: '🌧', followsTextSize: true)),
  '🏠': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/entering-home-dua.png', fallbackEmoji: '🏠', followsTextSize: true)),
  '🍽': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/eating-dua.png', fallbackEmoji: '🍽', followsTextSize: true)),
  '🕊': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/sukun.png', fallbackEmoji: '🕊', followsTextSize: true)),
  '👔': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/new-clothes.png', fallbackEmoji: '👔', followsTextSize: true)),
  '🌍': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/community-meal.png', fallbackEmoji: '🌍', followsTextSize: true)),
  '🗣': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/pronunciation.png', fallbackEmoji: '🗣', followsTextSize: true)),
  '📝': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/inkwell.png', fallbackEmoji: '📝', followsTextSize: true)),
  '❁': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/geometric-star.png', fallbackEmoji: '❁', followsTextSize: true)),
  '🌌': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/last-third-of-night.png', fallbackEmoji: '🌌', followsTextSize: true)),
  '🚪': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/leaving-home-dua.png', fallbackEmoji: '🚪', followsTextSize: true)),
  '⚔': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/seerah-study.png', fallbackEmoji: '⚔', followsTextSize: true)),
  '🤝': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/volunteering.png', fallbackEmoji: '🤝', followsTextSize: true)),
  '🥘': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/food-donation.png', fallbackEmoji: '🥘', followsTextSize: true)),
  '👁': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/tajweed.png', fallbackEmoji: '👁', followsTextSize: true)),
  '🎖': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/lesson-complete.png', fallbackEmoji: '🎖', followsTextSize: true)),
  '🏮': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/lantern.png', fallbackEmoji: '🏮', followsTextSize: true)),
  '🤍': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/caring-for-parents.png', fallbackEmoji: '🤍', followsTextSize: true)),
  '📜': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/hadith-book.png', fallbackEmoji: '📜', followsTextSize: true)),
  '🏹': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/sunnah-tracker.png', fallbackEmoji: '🏹', followsTextSize: true)),
  '💎': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/gold-and-silver.png', fallbackEmoji: '💎', followsTextSize: true)),
  '🍞': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/food-donation.png', fallbackEmoji: '🍞', followsTextSize: true)),
  '🏡': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/family-visit.png', fallbackEmoji: '🏡', followsTextSize: true)),
  '📢': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/mosque-announcements.png', fallbackEmoji: '📢', followsTextSize: true)),
  '🎨': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/calligraphy-pen.png', fallbackEmoji: '🎨', followsTextSize: true)),
  '📦': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/donation-box.png', fallbackEmoji: '📦', followsTextSize: true)),
  '🧳': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/pilgrimage-luggage.png', fallbackEmoji: '🧳', followsTextSize: true)),
  '🧐': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/word-by-word.png', fallbackEmoji: '🧐', followsTextSize: true)),
  '👂': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/listening-lesson.png', fallbackEmoji: '👂', followsTextSize: true)),
  '😠': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/sukun.png', fallbackEmoji: '😠', followsTextSize: true)),
  '💪': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/shukr.png', fallbackEmoji: '💪', followsTextSize: true)),
  '💌': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/giving-salam.png', fallbackEmoji: '💌', followsTextSize: true)),
  '🙂': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/neighbour-kindness.png', fallbackEmoji: '🙂', followsTextSize: true)),
  '💤': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/sleep-adhkar.png', fallbackEmoji: '💤', followsTextSize: true)),
  '🆘': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/medical-aid.png', fallbackEmoji: '🆘', followsTextSize: true)),
  '⛓': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/debt-relief.png', fallbackEmoji: '⛓', followsTextSize: true)),
  '🖤': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/caring-for-parents.png', fallbackEmoji: '🖤', followsTextSize: true)),
  '🛤': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/travel-prayer.png', fallbackEmoji: '🛤', followsTextSize: true)),
  '👑': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/khatm.png', fallbackEmoji: '👑', followsTextSize: true)),
  '💊': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/medical-aid.png', fallbackEmoji: '💊', followsTextSize: true)),
  '🩹': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/healing-dua.png', fallbackEmoji: '🩹', followsTextSize: true)),
  '🩺': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/medical-aid.png', fallbackEmoji: '🩺', followsTextSize: true)),
  '🏘': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/neighbour-kindness.png', fallbackEmoji: '🏘', followsTextSize: true)),
  '🌬': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/rain-dua.png', fallbackEmoji: '🌬', followsTextSize: true)),
  '🌩': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/rain-dua.png', fallbackEmoji: '🌩', followsTextSize: true)),
  '🚶': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/leaving-home-dua.png', fallbackEmoji: '🚶', followsTextSize: true)),
  '🎓': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/learning-together.png', fallbackEmoji: '🎓', followsTextSize: true)),
  '✍': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/writing-practice.png', fallbackEmoji: '✍', followsTextSize: true)),
  '🥗': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/halal-groceries.png', fallbackEmoji: '🥗', followsTextSize: true)),
  '🧥': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/new-clothes.png', fallbackEmoji: '🧥', followsTextSize: true)),
  '👳': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/prayer-cap.png', fallbackEmoji: '👳', followsTextSize: true)),
  '🧕': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/modest-clothing-women.png', fallbackEmoji: '🧕', followsTextSize: true)),
  '📌': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/bookmark.png', fallbackEmoji: '📌', followsTextSize: true)),
  '🌄': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/sunrise.png', fallbackEmoji: '🌄', followsTextSize: true)),
  '💛': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/caring-for-parents.png', fallbackEmoji: '💛', followsTextSize: true)),
  '✓': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/check-mark.png', fallbackEmoji: '✓', followsTextSize: true)),
  '✗': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/cross-mark.png', fallbackEmoji: '✗', followsTextSize: true)),
  '❌': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/x-circle.png', fallbackEmoji: '❌', followsTextSize: true)),
  '➕': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/plus-button.png', fallbackEmoji: '➕', followsTextSize: true)),
  '→': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/arrow-right.png', fallbackEmoji: '→', followsTextSize: true)),
  '←': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/arrow-left.png', fallbackEmoji: '←', followsTextSize: true)),
  '↩': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/arrow-back-curve.png', fallbackEmoji: '↩️', followsTextSize: true)),
  '♿': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/wheelchair.png', fallbackEmoji: '♿', followsTextSize: true)),
  '⚪': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/white-circle.png', fallbackEmoji: '⚪', followsTextSize: true)),
  '✦': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/sparkle-overlay.png', fallbackEmoji: '✦', followsTextSize: true)),
  '➜': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/arrow-forward-curve.png', fallbackEmoji: '➜', followsTextSize: true)),
  '⬜': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/white-square.png', fallbackEmoji: '⬜', followsTextSize: true)),
  '☀': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/sun.png', fallbackEmoji: '☀️', followsTextSize: true)),
  '🎉': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/party-popper.png', fallbackEmoji: '🎉', followsTextSize: true)),
  '👆': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/point-right.png', fallbackEmoji: '👆', followsTextSize: true)),
  '👈': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/point-left.png', fallbackEmoji: '👈', followsTextSize: true)),
  '💾': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/floppy-disk.png', fallbackEmoji: '💾', followsTextSize: true)),
  '🌓': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/moon-cloud.png', fallbackEmoji: '🌓', followsTextSize: true)),
  '📁': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/folder.png', fallbackEmoji: '📁', followsTextSize: true)),
  '📤': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/upload.png', fallbackEmoji: '📤', followsTextSize: true)),
  '📳': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/vibrate-off.png', fallbackEmoji: '📳', followsTextSize: true)),
  '🔄': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/sync-loop.png', fallbackEmoji: '🔄', followsTextSize: true)),
  '🔇': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/speaker-off.png', fallbackEmoji: '🔇', followsTextSize: true)),
  '🔈': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/speaker-low.png', fallbackEmoji: '🔈', followsTextSize: true)),
  '🔊': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/speaker-high.png', fallbackEmoji: '🔊', followsTextSize: true)),
  '🔕': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/speaker-mute.png', fallbackEmoji: '🔕', followsTextSize: true)),
  '🔤': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/keyboard.png', fallbackEmoji: '🔤', followsTextSize: true)),
  '🚫': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/no-entry.png', fallbackEmoji: '🚫', followsTextSize: true)),
  '🤫': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/hushed.png', fallbackEmoji: '🤫', followsTextSize: true)),
  '🧠': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/brain.png', fallbackEmoji: '🧠', followsTextSize: true)),
  '⚔': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/swords.png', fallbackEmoji: '⚔️', followsTextSize: true)),
  '⚖': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/scales.png', fallbackEmoji: '⚖️', followsTextSize: true)),
  '⚙': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/settings-gear.png', fallbackEmoji: '⚙️', followsTextSize: true)),
  '⚠': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/warning-triangle.png', fallbackEmoji: '⚠️', followsTextSize: true)),
  '⛓': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/chains.png', fallbackEmoji: '⛓️', followsTextSize: true)),
  '✈': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/airplane.png', fallbackEmoji: '✈️', followsTextSize: true)),
  '✍': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/pen.png', fallbackEmoji: '✍️', followsTextSize: true)),
  '❤': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/heart.png', fallbackEmoji: '❤️', followsTextSize: true)),
  '🌤': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/sun-behind-cloud.png', fallbackEmoji: '🌤️', followsTextSize: true)),
  '🌧': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/rain-cloud.png', fallbackEmoji: '🌧️', followsTextSize: true)),
  '🌩': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/storm-cloud.png', fallbackEmoji: '🌩️', followsTextSize: true)),
  '🌬': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/breeze.png', fallbackEmoji: '🌬️', followsTextSize: true)),
  '🍽': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/plate-meal.png', fallbackEmoji: '🍽️', followsTextSize: true)),
  '🎖': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/military-medal.png', fallbackEmoji: '🎖️', followsTextSize: true)),
  '🎚': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/slider-vertical.png', fallbackEmoji: '🎚️', followsTextSize: true)),
  '🏘': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/house-group.png', fallbackEmoji: '🏘️', followsTextSize: true)),
  '👁': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/eye.png', fallbackEmoji: '👁️', followsTextSize: true)),
  '🕊': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/dove.png', fallbackEmoji: '🕊️', followsTextSize: true)),
  '🗣': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/speech-bubble.png', fallbackEmoji: '🗣️', followsTextSize: true)),
  '🛡': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/shield.png', fallbackEmoji: '🛡️', followsTextSize: true)),
  '🛤': IslamicGlyphEntry(IslamicGlyphSource.png('assets/salah3d/railway-track.png', fallbackEmoji: '🛤️', followsTextSize: true)),
};

/// Kinds inferred from an asset path, for icons used in exactly one place
/// without an entry of their own: `IslamicGlyph('assets/lottie/x.lottie')`.
const Map<String, IslamicGlyphKind> _pathKinds = {
  '.svg': IslamicGlyphKind.svg,
  '.png': IslamicGlyphKind.png,
  '.jpg': IslamicGlyphKind.png,
  '.jpeg': IslamicGlyphKind.png,
  '.webp': IslamicGlyphKind.png,
  '.lottie': IslamicGlyphKind.lottie,
  '.json': IslamicGlyphKind.lottie,
};

/// Turns whatever a call site holds into a source, or `null` when the string
/// is an ordinary emoji (or any text at all) and should draw as one.
///
/// Lookup order:
///
/// 1. A SalahIcons or TamCon 3D artwork for a **literal emoji** listed in
///    [kEmojiIcon3d].
/// 2. A shipped Noto 3D render of any other literal emoji. Full colour,
///    cross-platform consistent.
/// 3. The hand-written catalogue entry — semantic names (`'mosque'`, `'fajr'`,
///    prayer aliases, symbols such as `۞`). Tintable line art, right for
///    the gold/chrome slots that uses `IslamicGlyph('crescent')` and kin.
/// 4. An asset path (`'assets/icons/x.svg'` etc.
///
/// An emoji string like `'🕌'` therefore resolves to its 3D PNG (matches
/// Muslim Pro); the same visual can still be reached as tintable line art via the
/// semantic key `'mosque'` when chrome needs it.
IslamicGlyphEntry? resolveIslamicGlyph(String glyph) {
  if (!glyph.contains('/')) {
    final icon3d = kEmojiIcon3d[glyph.replaceAll('\uFE0F', '')];
    if (icon3d != null) return icon3d;

    final emoji3d = _emoji3dEntry(glyph);
    if (emoji3d != null) {
      return emoji3d;
    }
  }

  final known = islamicGlyphCatalog[glyph];
  if (known != null) return known;

  if (glyph.contains('/')) {
    final dot = glyph.lastIndexOf('.');
    if (dot < 0) return null;
    final kind = _pathKinds[glyph.substring(dot).toLowerCase()];
    if (kind == null) return null;
    return IslamicGlyphEntry(
      IslamicGlyphSource._(
        kind: kind,
        emoji: '',
        icon: null,
        asset: glyph,
        tintable: kind == IslamicGlyphKind.svg,
        repeat: true,
      ),
    );
  }
  return null;
}

/// Above this many logical pixels a 128px render starts to soften on a 3x
/// screen, so [IslamicGlyphSource.hiResAsset] takes over.
const double kGlyphHiResFrom = 40;

/// The `assets/emoji3d/` filename stem for an emoji, or `null` when [glyph] is
/// not a bare emoji or has no render shipped.
///
/// U+FE0F is dropped because upstream does not name files with it; U+200D is
/// kept because a ZWJ sequence's filename contains it.
@visibleForTesting
String? emoji3dSlug(String glyph) {
  final parts = <String>[];
  for (final rune in glyph.runes) {
    if (rune == 0xfe0f) continue;
    if (!_isEmojiRune(rune)) return null;
    parts.add(rune.toRadixString(16));
  }
  if (parts.isEmpty) return null;
  final slug = parts.join('_');
  return kEmoji3dShipped.contains(slug) ? slug : null;
}

bool _isEmojiRune(int rune) =>
    (rune >= 0x1f000 && rune <= 0x1faff) ||
    (rune >= 0x2600 && rune <= 0x27bf) ||
    (rune >= 0x2b00 && rune <= 0x2bff) ||
    rune == 0x200d;

IslamicGlyphEntry? _emoji3dEntry(String glyph) {
  final slug = emoji3dSlug(glyph);
  if (slug == null) return null;
  final name = 'emoji_u$slug.png';
  return IslamicGlyphEntry(
    IslamicGlyphSource._(
      kind: IslamicGlyphKind.png,
      // Still the emoji, so a PNG that fails to decode draws what it replaced.
      emoji: glyph,
      icon: null,
      asset: 'assets/emoji3d/$name',
      tintable: false,
      repeat: true,
      hiResAsset: kEmoji3dHiRes.contains(slug) ? 'assets/emoji3d/512/$name' : '',
      followsTextSize: true,
    ),
  );
}
