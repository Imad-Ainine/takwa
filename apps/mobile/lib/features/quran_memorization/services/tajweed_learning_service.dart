// Tajweed Learning Service
//
// Service for interactive Tajweed learning with rules and examples.

import 'package:flutter/foundation.dart';

/// Service for managing Tajweed learning content.
class TajweedLearningService {
  /// Map of Tajweed rules by category.
  static final Map<String, List<TajweedRule>> _rulesByCategory = {};

  /// Quiz questions.
  static List<TajweedQuizQuestion> _quizQuestions = [];

  /// Initialize the service.
  static void initialize() {
    _loadTajweedRules();
    _loadQuizQuestions();
    debugPrint('Tajweed Learning Service initialized');
  }

  /// Load Tajweed rules.
  static void _loadTajweedRules() {
    // Makhaarij (Articulation Points)
    _rulesByCategory['makharij'] = [
      TajweedRule(
        id: 'makharij-1',
        category: 'makharij',
        arabicName: 'مخرج الحروف',
        title: 'Articulation Points of Letters',
        description: 'Every letter has a specific point of exit from the vocal tract.',
        details: '''
الثنايا: تخرج الحروف من أقصى اللسان
الوسط: تخرج الحروف من وسط اللسان
أخرى: تخرج الحروف من غير اللسان (من الحلق أو الشفتين)
الأمام: تخرج الحروف من مقدمة اللسان
        '''.trim(),
        examples: const [
          TajweedExample(
            text: 'قَالَ',
            arabic: 'قَالَ',
            rule: 'The letter ق exits from the deepest part of the tongue.',
          ),
          TajweedExample(
            text: 'كَتَبَ',
            arabic: 'كَتَبَ',
            rule: 'The letter ك exits from the middle of the tongue.',
          ),
        ],
        audioAsset: 'assets/audio/tajweed/makharij.mp3',
        isImportant: true,
      ),
      TajweedRule(
        id: 'makharij-2',
        category: 'makharij',
        arabicName: 'أ مثنايا الحروف',
        title: 'Deepest Letters (Al-AhFeed)',
        description: 'The deepest letters are: ق، غ، خ',
        details: '''
الletters الثلاثة على غيرها تعرف ب: القدم
ق - deepest point of tongue touching soft palate
غ - similar to ق but voiced
خ - similar exit but different sound
        '''.trim(),
        examples: const [
          TajweedExample(
            text: 'قُرْآن',
            arabic: 'قُرْآن',
            rule: 'The letter ق is one of the deepest letters.',
          ),
        ],
        audioAsset: 'assets/audio/tajweed/deepest-letters.mp3',
        isImportant: true,
      ),
    ];

    // Ghunnah (Nasal Sound)
    _rulesByCategory['ghunnah'] = [
      TajweedRule(
        id: 'ghunnah-1',
        category: 'ghunnah',
        arabicName: 'الغنة',
        title: 'Ghunnah (Nasal Sound)',
        description: 'Ghunnah is the nasal sound that accompanies noon and meem.',
        details: '''
الغنة صوت يخرج من الأنف مصحوبًا باللفظ
مدة الغنة: clarify بوضوح
تطبق على: النون الساكنة والتنوين، الميم الساكنة
        '''.trim(),
        examples: const [
          TajweedExample(
            text: 'مِنْ',
            arabic: 'مِنْ',
            rule: 'The noon with sukun has ghunnah for 2 counts.',
          ),
          TajweedExample(
            text: 'مَمْ',
            arabic: 'مَمْ',
            rule: 'The meem with sukun has ghunnah for 2 counts.',
          ),
        ],
        audioAsset: 'assets/audio/tajweed/ghunnah.mp3',
        isImportant: true,
      ),
    ];

    // Qalqalah (Echoing)
    _rulesByCategory['qalqalah'] = [
      TajweedRule(
        id: 'qalqalah-1',
        category: 'qalqalah',
        arabicName: 'القلقلة',
        title: 'Qalqalah (Echoing)',
        description: 'Qalqalah occurs when one of the qalqalah letters has sukun.',
        details: '''
حروف القلقلة: قطب جد
عند وجود sukun على أي من هذه الحروف، يحدث رجفة صغيرة
 أنواع القلقلة: große, mittlere, kleine
        '''.trim(),
        examples: const [
          TajweedExample(
            text: 'قُلْ',
            arabic: 'قُلْ',
            rule: 'The qaf with sukun produces qalqalah.',
          ),
          TajweedExample(
            text: 'جَلَسَ',
            arabic: 'جَلَسَ',
            rule: 'The jeem with sukun produces qalqalah.',
          ),
        ],
        audioAsset: 'assets/audio/tajweed/qalqalah.mp3',
        isImportant: true,
      ),
    ];

    // Makhraj (Exit Points) - Detailed
    _rulesByCategory['makhjari_detailed'] = [
      TajweedRule(
        id: 'makhjari-1',
        category: 'makhjari_detailed',
        arabicName: 'مخرج الشفتين',
        title: 'Exit of the Two Lips',
        description: 'Letters that exit from the lips.',
        details: '''
الحروف التي خرجها الشفتان:
ب - من كلام الشفتين
م - من كلام الشفتين (بالغنة)
و - تقريبًا من الشفتين
ف - من كلام الشفتين (السيبان)
        '''.trim(),
        examples: const [
          TajweedExample(
            text: 'بِسْمِ',
            arabic: 'بِسْمِ',
            rule: 'The letters ب and م and و and ف all involve the lips.',
          ),
        ],
        audioAsset: 'assets/audio/tajweed/lips-exit.mp3',
        isImportant: false,
      ),
    ];

    // Madd (Elongation)
    _rulesByCategory['madd'] = [
      TajweedRule(
        id: 'madd-1',
        category: 'madd',
        arabicName: 'المدود',
        title: 'Madd (Elongation)',
        description: 'Madd is elongating a sound for 2, 4, or 6 counts.',
        details: '''
أنواع المد:
المد الطبيعي: 2 حركات (أ، ي، و)
المد الفرجي: 4 أو 6 حركات
المد اللازم: 6 حركات
        '''.trim(),
        examples: const [
          TajweedExample(
            text: 'قَالَ',
            arabic: 'قَالَ',
            rule: 'The alif after fatha is madd natural for 2 counts.',
          ),
          TajweedExample(
            text: 'سُوء',
            arabic: 'سُوء',
            rule: 'The waw with sukun followed by similar letter is madd.',
          ),
        ],
        audioAsset: 'assets/audio/tajweed/madd.mp3',
        isImportant: true,
      ),
    ];

    // Tafkheem (Velarization)
    _rulesByCategory['tafkheem'] = [
      TajweedRule(
        id: 'tafkheem-1',
        category: 'tafkheem',
        arabicName: 'الترقيق والتفخيم',
        title: 'Tafkheem (Velarization) and Tarqeeq (Softening)',
        description: 'Some letters are pronounced with full mouth (tafkheem) and some with empty mouth (tarqeeq).',
        details: '''
حروف التفخيم: خ ص ض غ ط ق ظ
حروف الترقيق: الباقي
الراء لها حالتان: تفخيم وحلقة
        '''.trim(),
        examples: const [
          TajweedExample(
            text: 'رَبِّ',
            arabic: 'رَبِّ',
            rule: 'The ra can be tafkheem or tarqeeq depending on context.',
          ),
        ],
        audioAsset: 'assets/audio/tajweed/tafkheem.mp3',
        isImportant: true,
      ),
    ];

    // Laam rules
    _rulesByCategory['laam_rules'] = [
      TajweedRule(
        id: 'laam-1',
        category: 'laam_rules',
        arabicName: 'قاعدة الراء واللام',
        title: 'Rules of Laam and Raa',
        description: 'Special rules for laam and raa in Quran.',
        details: '''
اللام في "ال" لها حالتان:
تفخيم: إذا جاءت بعد حرف مفتوح أو متحرك
ترقيق: إذا جاءت بعد حرف فرعي
الراء أيضا لها حالتان
        '''.trim(),
        examples: const [
          TajweedExample(
            text: 'الرَّحْمَنُ',
            arabic: 'الرَّحْمَنُ',
            rule: 'The laam in "ال" is tarqeeq because after kasra.',
          ),
          TajweedExample(
            text: 'الرَّحِيمُ',
            arabic: 'الرَّحِيمُ',
            rule: 'The laam in "ال" is tarqeeq because after fatha then kasra.',
          ),
        ],
        audioAsset: 'assets/audio/tajweed/laam-rules.mp3',
        isImportant: true,
      ),
    ];

    // Nourani Qaida basics
    _rulesByCategory['nouani_qaida'] = [
      TajweedRule(
        id: 'nouani-1',
        category: 'nouani_qaida',
        arabicName: 'قاعدة نورانية',
        title: 'Nourani Qaida - Basics',
        description: 'Basic rules from Nourani Qaida for beginners.',
        details: '''
مقاطع نورانية:
بِسْمِ اللهِ الرَّحْمَنِ الرَّحِيمِ
أَلْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ
الرَّحْمَنِ الرَّحِيمِ
مَالِكِ يَوْمِ الدِّينِ
        '''.trim(),
        examples: const [
          TajweedExample(
            text: 'بِسْمِ اللهِ',
            arabic: 'بِسْمِ اللهِ',
            rule: 'Start with Bismillah with proper makharij.',
          ),
        ],
        audioAsset: 'assets/audio/tajweed/nouani-qaida.mp3',
        isImportant: false,
      ),
    ];
  }

  /// Load quiz questions.
  static void _loadQuizQuestions() {
    _quizQuestions = const [
      TajweedQuizQuestion(
        id: 'quiz-1',
        question: 'What are the letters of Qalqalah?',
        options: [
          'ت، ث، ج',
          'ق، ط، ب، ج، د',
          'ف، ع، ح',
          'ك، ل، م',
        ],
        correctIndex: 1,
        explanation: 'The letters of Qalqalah are: ق ط ب ج د',
      ),
      TajweedQuizQuestion(
        id: 'quiz-2',
        question: 'What is Ghunnah?',
        options: [
          'The sound of the throat',
          'The nasal sound with noon and meem',
          'The bouncing sound',
          'The heavy sound',
        ],
        correctIndex: 1,
        explanation: 'Ghunnah is the nasal sound that accompanies noon and meem.',
      ),
      TajweedQuizQuestion(
        id: 'quiz-3',
        question: 'How many counts for natural Madd?',
        options: [
          '1 count',
          '2 counts',
          '4 counts',
          '6 counts',
        ],
        correctIndex: 1,
        explanation: 'Natural Madd is for 2 counts (2 harakat).',
      ),
      TajweedQuizQuestion(
        id: 'quiz-4',
        question: 'Which letter is one of the deepest letters?',
        options: [
          'ت',
          'ك',
          'ق',
          'ل',
        ],
        correctIndex: 2,
        explanation: 'The deepest letters are: ق، غ، خ',
      ),
    ];
  }

  /// Get rules by category.
  static List<TajweedRule>? getRulesByCategory(String category) {
    return _rulesByCategory[category];
  }

  /// Get all categories.
  static List<String> get categories {
    return _rulesByCategory.keys.toList();
  }

  /// Get a specific rule by ID.
  static TajweedRule? getRule(String id) {
    for (final rules in _rulesByCategory.values) {
      for (final rule in rules) {
        if (rule.id == id) return rule;
      }
    }
    return null;
  }

  /// Get quiz questions.
  static List<TajweedQuizQuestion> getQuizQuestions() {
    return List.unmodifiable(_quizQuestions);
  }

  /// Get a random quiz question.
  static TajweedQuizQuestion? getRandomQuizQuestion() {
    if (_quizQuestions.isEmpty) return null;
    return _quizQuestions[DateTime.now().millisecondsSinceEpoch %
        _quizQuestions.length];
  }

  /// Check quiz answer.
  static bool checkAnswer(String questionId, int selectedIndex) {
    TajweedQuizQuestion? question;
    for (final q in _quizQuestions) {
      if (q.id == questionId) {
        question = q;
        break;
      }
    }
    if (question == null) return false;
    return question.correctIndex == selectedIndex;
  }

  /// Get categories with descriptions.
  static Map<String, String> get categoryDescriptions {
    return {
      'makharij': 'Articulation Points - How letters exit the mouth',
      'ghunnah': 'Nasal sounds with noon and meem',
      'qalqalah': 'Echoing/baffling sound on sukun letters',
      'madd': 'Elongation of vowel sounds',
      'tafkheem': 'Heavy and light pronunciation',
      'laam_rules': 'Special rules for laam and raa',
      'nouani_qaida': 'Beginner Tajweed basics',
    };
  }
}

/// A Tajweed rule.
class TajweedRule {
  final String id;
  final String category;
  final String arabicName;
  final String title;
  final String description;
  final String details;
  final List<TajweedExample> examples;
  final String audioAsset;
  final bool isImportant;

  const TajweedRule({
    required this.id,
    required this.category,
    required this.arabicName,
    required this.title,
    required this.description,
    required this.details,
    required this.examples,
    required this.audioAsset,
    this.isImportant = false,
  });
}

/// An example for a Tajweed rule.
class TajweedExample {
  final String text;
  final String arabic;
  final String rule;

  const TajweedExample({
    required this.text,
    required this.arabic,
    required this.rule,
  });
}

/// A quiz question.
class TajweedQuizQuestion {
  final String id;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  const TajweedQuizQuestion({
    required this.id,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });
}
