import 'package:takwa/l10n/app_localizations.dart';

enum QuizCategory { prophets, quran, seerah, salah }

String quizCategoryLabel(QuizCategory category, AppLocalizations l10n) {
  return switch (category) {
    QuizCategory.prophets => l10n.gameCategoryProphets,
    QuizCategory.quran => l10n.gameCategoryQuran,
    QuizCategory.seerah => l10n.gameCategorySeerah,
    QuizCategory.salah => l10n.gameCategorySalah,
  };
}

/// One multiple-choice question for the Islamic Quiz Game. Options are
/// parallel EN/AR lists (same order, [correctIndex] applies to both).
class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.category,
    required this.questionEn,
    required this.questionAr,
    required this.optionsEn,
    required this.optionsAr,
    required this.correctIndex,
  });

  final String id;
  final QuizCategory category;
  final String questionEn;
  final String questionAr;
  final List<String> optionsEn;
  final List<String> optionsAr;
  final int correctIndex;

  String question(bool isArabic) => isArabic ? questionAr : questionEn;
  List<String> options(bool isArabic) =>
      isArabic ? optionsAr : optionsEn;
}

/// The quiz question pool: six questions per category, written for
/// primary-school level.
const kQuizQuestions = <QuizQuestion>[
  // ── Prophets ──
  QuizQuestion(
    id: 'p1',
    category: QuizCategory.prophets,
    questionEn: 'Who was the first prophet?',
    questionAr: 'من كان أول نبي؟',
    optionsEn: ['Adam', 'Nuh', 'Ibrahim', 'Musa'],
    optionsAr: ['آدم', 'نوح', 'إبراهيم', 'موسى'],
    correctIndex: 0,
  ),
  QuizQuestion(
    id: 'p2',
    category: QuizCategory.prophets,
    questionEn: 'Which prophet built an ark because of a flood?',
    questionAr: 'أي نبي صنع سفينة بسبب الطوفان؟',
    optionsEn: ['Yunus', 'Nuh', 'Hud', 'Saleh'],
    optionsAr: ['يونس', 'نوح', 'هود', 'صالح'],
    correctIndex: 1,
  ),
  QuizQuestion(
    id: 'p3',
    category: QuizCategory.prophets,
    questionEn: 'Which prophet was swallowed by a big fish?',
    questionAr: 'أي نبي ابتلعه حوتٌ كبير؟',
    optionsEn: ['Musa', 'Ibrahim', 'Yunus', 'Yusuf'],
    optionsAr: ['موسى', 'إبراهيم', 'يونس', 'يوسف'],
    correctIndex: 2,
  ),
  QuizQuestion(
    id: 'p4',
    category: QuizCategory.prophets,
    questionEn: 'Who built the Kaaba with his son?',
    questionAr: 'من بنى الكعبة مع ابنه؟',
    optionsEn: ['Nuh', 'Ibrahim', 'Musa', 'Isa'],
    optionsAr: ['نوح', 'إبراهيم', 'موسى', 'عيسى'],
    correctIndex: 1,
  ),
  QuizQuestion(
    id: 'p5',
    category: QuizCategory.prophets,
    questionEn: 'Which prophet received the Torah?',
    questionAr: 'أي نبي نزلت عليه التوراة؟',
    optionsEn: ['Isa', 'Dawud', 'Musa', 'Ibrahim'],
    optionsAr: ['عيسى', 'داود', 'موسى', 'إبراهيم'],
    correctIndex: 2,
  ),
  QuizQuestion(
    id: 'p6',
    category: QuizCategory.prophets,
    questionEn:
        'In which cave did the Prophet Muhammad ﷺ receive the first revelation?',
    questionAr: 'في أي غار نزل الوحي أول مرة على النبي محمد ﷺ؟',
    optionsEn: ['Thawr', 'Hira', 'Nur', 'Arafat'],
    optionsAr: ['ثور', 'حراء', 'النور', 'عرفات'],
    correctIndex: 1,
  ),
  // ── Qur'an ──
  QuizQuestion(
    id: 'q1',
    category: QuizCategory.quran,
    questionEn: "How many surahs are in the Qur'an?",
    questionAr: 'كم عدد سور القرآن الكريم؟',
    optionsEn: ['100', '114', '120', '99'],
    optionsAr: ['100', '114', '120', '99'],
    correctIndex: 1,
  ),
  QuizQuestion(
    id: 'q2',
    category: QuizCategory.quran,
    questionEn: 'What is the longest surah in the Qur’an?',
    questionAr: 'ما أطول سورة في القرآن الكريم؟',
    optionsEn: ['Al-Fatiha', 'Al-Baqarah', 'Yunus', "Al-'Imran"],
    optionsAr: ['الفاتحة', 'البقرة', 'يونس', 'آل عمران'],
    correctIndex: 1,
  ),
  QuizQuestion(
    id: 'q3',
    category: QuizCategory.quran,
    questionEn: 'What is the shortest surah in the Qur’an?',
    questionAr: 'ما أقصر سورة في القرآن الكريم؟',
    optionsEn: ['Al-Ikhlas', 'An-Nas', 'Al-Kawthar', 'Al-Asr'],
    optionsAr: ['الإخلاص', 'الناس', 'الكوثر', 'العصر'],
    correctIndex: 2,
  ),
  QuizQuestion(
    id: 'q4',
    category: QuizCategory.quran,
    questionEn: "Into how many parts (ajza') is the Qur'an divided?",
    questionAr: 'كم عدد أجزاء القرآن الكريم؟',
    optionsEn: ['20', '25', '30', '40'],
    optionsAr: ['20', '25', '30', '40'],
    correctIndex: 2,
  ),
  QuizQuestion(
    id: 'q5',
    category: QuizCategory.quran,
    questionEn: 'Which surah do we recite in every rak‘ah of prayer?',
    questionAr: 'أي سورة نقرؤها في كل ركعة من الصلاة؟',
    optionsEn: ['Al-Fatiha', 'Al-Ikhlas', 'Al-Kahf', 'Ya-Sin'],
    optionsAr: ['الفاتحة', 'الإخلاص', 'الكهف', 'يس'],
    correctIndex: 0,
  ),
  QuizQuestion(
    id: 'q6',
    category: QuizCategory.quran,
    questionEn: "In which month was the Qur'an first revealed?",
    questionAr: 'في أي شهر نزل القرآن لأول مرة؟',
    optionsEn: ['Ramadan', 'Shawwal', 'Dhul-Hijjah', 'Muharram'],
    optionsAr: ['رمضان', 'شوال', 'ذو الحجة', 'محرم'],
    correctIndex: 0,
  ),
  // ── Seerah ──
  QuizQuestion(
    id: 's1',
    category: QuizCategory.seerah,
    questionEn: 'In which city was Prophet Muhammad ﷺ born?',
    questionAr: 'في أي مدينة وُلد النبي محمد ﷺ؟',
    optionsEn: ['Madinah', 'Makkah', 'Taif', 'Jerusalem'],
    optionsAr: ['المدينة', 'مكة', 'الطائف', 'القدس'],
    correctIndex: 1,
  ),
  QuizQuestion(
    id: 's2',
    category: QuizCategory.seerah,
    questionEn: "What was the Prophet's ﷺ mother's name?",
    questionAr: 'ما اسم والدة النبي ﷺ؟',
    optionsEn: ['Khadijah', 'Aminah', 'Fatimah', 'Maryam'],
    optionsAr: ['خديجة', 'آمنة', 'فاطمة', 'مريم'],
    correctIndex: 1,
  ),
  QuizQuestion(
    id: 's3',
    category: QuizCategory.seerah,
    questionEn: 'To which city did the Prophet ﷺ migrate (make Hijrah)?',
    questionAr: 'إلى أي مدينة هاجر النبي ﷺ؟',
    optionsEn: ['Makkah', 'Taif', 'Madinah', 'Abyssinia'],
    optionsAr: ['مكة', 'الطائف', 'المدينة', 'الحبشة'],
    correctIndex: 2,
  ),
  QuizQuestion(
    id: 's4',
    category: QuizCategory.seerah,
    questionEn: "Who was the Prophet's ﷺ first wife?",
    questionAr: 'من كانت أول زوجة للنبي ﷺ؟',
    optionsEn: ['Aisha', 'Khadijah', 'Hafsa', 'Zainab'],
    optionsAr: ['عائشة', 'خديجة', 'حفصة', 'زينب'],
    correctIndex: 1,
  ),
  QuizQuestion(
    id: 's5',
    category: QuizCategory.seerah,
    questionEn: 'How old was the Prophet ﷺ when he received revelation?',
    questionAr: 'كم كان عمر النبي ﷺ عندما نزل عليه الوحي؟',
    optionsEn: ['25', '33', '40', '45'],
    optionsAr: ['25', '33', '40', '45'],
    correctIndex: 2,
  ),
  QuizQuestion(
    id: 's6',
    category: QuizCategory.seerah,
    questionEn:
        'What did the spider do at the entrance of Cave Thawr while the Prophet ﷺ hid inside?',
    questionAr: 'ماذا فعل العنكبوت عند مدخل غار ثور بينما اختبأ النبي ﷺ بالداخل؟',
    optionsEn: [
      'Spun a web across the entrance',
      'Sang a song',
      'Made honey',
      'Dug a tunnel',
    ],
    optionsAr: [
      'نسج شبكة على المدخل',
      'غنّى أغنية',
      'صنع عسلًا',
      'حفر نفقًا',
    ],
    correctIndex: 0,
  ),
  // ── Salah ──
  QuizQuestion(
    id: 't1',
    category: QuizCategory.salah,
    questionEn: 'How many rak‘ahs is the Fajr prayer?',
    questionAr: 'كم عدد ركعات صلاة الفجر؟',
    optionsEn: ['2', '3', '4', '1'],
    optionsAr: ['2', '3', '4', '1'],
    correctIndex: 0,
  ),
  QuizQuestion(
    id: 't2',
    category: QuizCategory.salah,
    questionEn: 'How many rak‘ahs is the Maghrib prayer?',
    questionAr: 'كم عدد ركعات صلاة المغرب؟',
    optionsEn: ['2', '3', '4', '5'],
    optionsAr: ['2', '3', '4', '5'],
    correctIndex: 1,
  ),
  QuizQuestion(
    id: 't3',
    category: QuizCategory.salah,
    questionEn: 'What do we do to wash before praying?',
    questionAr: 'ماذا نفعل لنغتسل قبل الصلاة؟',
    optionsEn: ['Wudu', 'Take a nap', 'Go running', 'Eat a snack'],
    optionsAr: ['الوضوء', 'النوم', 'الجري', 'تناول وجبة خفيفة'],
    correctIndex: 0,
  ),
  QuizQuestion(
    id: 't4',
    category: QuizCategory.salah,
    questionEn: 'In which direction do we face when praying?',
    questionAr: 'إلى أي جهة نتجه عندما نصلي؟',
    optionsEn: [
      'Towards the Kaaba in Makkah',
      'Towards the sun',
      'Towards the moon',
      'Anywhere at all',
    ],
    optionsAr: [
      'نحو الكعبة في مكة',
      'نحو الشمس',
      'نحو القمر',
      'أي مكان',
    ],
    correctIndex: 0,
  ),
  QuizQuestion(
    id: 't5',
    category: QuizCategory.salah,
    questionEn: 'What is the call to prayer called?',
    questionAr: 'ما اسم النداء للصلاة؟',
    optionsEn: ['Adhan', 'Iqama', 'Tajwid', 'Dhikr'],
    optionsAr: ['الأذان', 'الإقامة', 'التجويد', 'الذكر'],
    correctIndex: 0,
  ),
  QuizQuestion(
    id: 't6',
    category: QuizCategory.salah,
    questionEn: 'How many times a day do we pray?',
    questionAr: 'كم مرة نصلي في اليوم؟',
    optionsEn: ['3', '4', '5', '7'],
    optionsAr: ['3', '4', '5', '7'],
    correctIndex: 2,
  ),
];
