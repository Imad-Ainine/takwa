#!/usr/bin/env python3
import os

# Read the Arabic file
with open('/home/user/takwa/apps/mobile/lib/l10n/app_localizations_ar.dart', 'r') as f:
    content = f.read()

# Find the position to insert (before the closing })
insert_pos = content.rfind('}')
if insert_pos != -1:
    new_arabic_strings = '''
  // Quran Memorization Features
  String get hifzTrackerTitle => 'متتبع الحفظ';
  String get myMemorizationProgress => 'تقدم حفظي';
  String get myGoals => 'أهدافي';
  String get recentSessions => 'الجلسات الأخيرة';
  String get sectionAdded => 'تم إضافة القسم بنجاح';
  String get sectionName => 'اسم القسم';
  String get surahName => 'اسم السورة';
  String get startPage => 'الصفحة البدءية';
  String get endPage => 'الصفحة النهائية';
  String get memorizationType => 'النوع';
  String get surah => 'سورة';
  String get juz => 'جزء';
  String get hizb => 'حزبة';
  String get rub => 'ربع';
  String get memorizedPages => 'الصفحات المحفوظة';
  String get totalPages => 'الصفحات الإجمالية';
  String get updateProgress => 'تحديث التقدم';
  String get editGoal => 'تعديل الهدف';
  String get deleteGoal => 'حذف الهدف';
  String get goalAdded => 'تم إضافة الهدف بنجاح';
  String get goalName => 'اسم الهدف';
  String get targetPages => 'الصفحات المستهدفة';
  String get dailyTarget => 'الهدف اليومي';
  String get dailyPages => 'الصفحات اليومية';
  String get startDate => 'تاريخ البدء';
  String get targetDate => 'تاريخ الهدف';

  // Audio Comparison
  String get audioComparisonTitle => 'مقارنة الصوت';
  String get selectQari => 'اختر القاري';
  String get selectSurah => 'اختر السورة';
  String get recordRecitation => 'تسجيل التلاوة';
  String get compareRecitation => 'مقارنة التلاوة';
  String get recordingStarted => 'بدأت التسجيل';
  String get recordingSaved => 'تم حفظ التسجيل';
  String get recordingCancelled => 'تم إلغاء التسجيل';
  String get playQariAudio => 'تشغيل صوت القاري';
  String get playYourRecording => 'تشغيل تسجيلك';
  String get stopAll => 'إيقاف الكل';

  // Tajweed Learning
  String get tajweedLearningTitle => 'تعلم التجويد';
  String get takeQuiz => 'إجراء اختبار';
  String get categoryDescription => 'تعلم {category}';
  String get ruleTitle => '{title}';
  String get ruleDescription => 'الوصف';
  String get ruleDetails => 'التفاصيل';
  String get ruleExamples => 'أمثلة';
  String get playAudio => 'تشغيل الصوت';
  String get markImportant => 'وضع علامة مهم';
  String get markNotImportant => 'إزالة العلامة';

  // Verse by Verse
  String get verseByVerseTitle => 'حفظ الآية آية';
  String get selectLevel => 'اختر المستوى';
  String get beginnerLevel => 'مبتدئ';
  String get intermediateLevel => 'متوسط';
  String get advancedLevel => 'متقدم';
  String get selectAyahs => 'اختر الآيات';
  String get startMemorization => 'بدء الحفظ';
  String get needsReview => 'وضع للمراجعة';
  String get memorized => 'وضع محفوظ';
  String get memorizationTips => 'نصائح الحفظ';
  String get previous => 'السابقة';
  String get next => 'الآتية';
  String get play => 'تشغيل';
  String get pause => 'إيقاف مؤقت';
  String get resume => 'استئناف';

  // Memorization Tips Text
  String get memorizationTip1 => 'استمع للآية عدة مرات قبل الحفظ';
  String get memorizationTip2 => 'افهم المعنى لمساعدة الحفظ';
  String get memorizationTip3 => 'قسّم الآيات الطويلة لأجزاء أصغر';
  String get memorizationTip4 => 'كرر كل آية 10-20 مرة';
  String get memorizationTip5 => 'رتل من الذاكرة دون النظر';
  String get memorizationTip6 => 'استمع شخص وأصححك';
  String get memorizationTip7 => 'راجع ما حفظته بانتظام';
  String get memorizationTip8 => 'كن متسقاً - احفظ قليلاً كل يوم';
'''

    new_content = content[:insert_pos] + new_arabic_strings + '\n}'

    with open('/home/user/takwa/apps/mobile/lib/l10n/app_localizations_ar.dart', 'w') as f:
        f.write(new_content)

    print("Arabic localization strings added successfully")
