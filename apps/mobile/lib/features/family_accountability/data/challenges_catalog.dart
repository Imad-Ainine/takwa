import 'package:flutter/material.dart';

import 'challenge_models.dart';

/// The bundled group-challenge catalog: short, shared worship goals
/// meant to be taken on together (individually checked in, in the
/// spirit of circle accountability).
const kChallengesCatalog = <ChallengeCatalogItem>[
  ChallengeCatalogItem(
    id: 'fajr-on-time-7',
    category: ChallengeCategory.prayer,
    titleEn: 'Fajr On Time',
    titleAr: 'صلاة الفجر في وقتها',
    descriptionEn:
        'Wake for Fajr and pray it on time for 7 mornings in a row. Set the alarm, win the day.',
    descriptionAr:
        'استيقظ لصلاة الفجر وصلِّها في وقتها 7 صباحات متتالية. اضبط المنبه واكسب يومك.',
    durationDays: 7,
    icon: Icons.wb_twilight_rounded,
  ),
  ChallengeCatalogItem(
    id: 'five-prayers-14',
    category: ChallengeCategory.prayer,
    titleEn: 'Five Prayers On Time',
    titleAr: 'الصلوات الخمس في وقتها',
    descriptionEn:
        'Pray all five daily prayers in their time for 14 days — no prayer left for later.',
    descriptionAr:
        'صَلِّ الصلوات الخمس في أوقاتها لمدة 14 يومًا — دون تأجيل أي صلاة.',
    durationDays: 14,
    icon: Icons.schedule_rounded,
  ),
  ChallengeCatalogItem(
    id: 'morning-adhkar-30',
    category: ChallengeCategory.adhkar,
    titleEn: 'Morning Adhkar Daily',
    titleAr: 'أذكار الصباح يوميًا',
    descriptionEn:
        'Complete your morning adhkar after Fajr every day for a month and feel the difference.',
    descriptionAr:
        'أكمل أذكار الصباح بعد الفجر كل يوم لمدة شهر واشعر بالفرق.',
    durationDays: 30,
    icon: Icons.wb_sunny_outlined,
  ),
  ChallengeCatalogItem(
    id: 'quran-page-30',
    category: ChallengeCategory.quran,
    titleEn: "One Page of Qur'an Daily",
    titleAr: 'صفحة من القرآن يوميًا',
    descriptionEn:
        'Read at least one page of the Qur’an every day for 30 days — small pages, steady light.',
    descriptionAr:
        'اقرأ صفحة واحدة على الأقل من القرآن كل يوم لمدة 30 يومًا — صفحات صغيرة ونور ثابت.',
    durationDays: 30,
    icon: Icons.menu_book_rounded,
  ),
  ChallengeCatalogItem(
    id: 'mon-thu-fast',
    category: ChallengeCategory.fasting,
    titleEn: 'Monday & Thursday Fasts',
    titleAr: 'صيام الاثنين والخميس',
    descriptionEn:
        'Fast the Sunnah days — Mondays and Thursdays — eight fasts over the next month.',
    descriptionAr: 'صُم أيام السنة — الاثنين والخميس — ثمانية أيام خلال الشهر القادم.',
    durationDays: 8,
    icon: Icons.dark_mode_rounded,
  ),
  ChallengeCatalogItem(
    id: 'night-prayer-10',
    category: ChallengeCategory.prayer,
    titleEn: 'Night Prayer (Qiyam)',
    titleAr: 'صلاة الليل (القيام)',
    descriptionEn:
        'Pray even two rak‘ahs in the last third of the night for 10 nights.',
    descriptionAr: 'صَلِّ ركعتين على الأقل في الثلث الأخير من الليل لمدة 10 ليالٍ.',
    durationDays: 10,
    icon: Icons.nights_stay_rounded,
  ),
];
