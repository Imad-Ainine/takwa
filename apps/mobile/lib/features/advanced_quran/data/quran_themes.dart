import 'verse_models.dart';

/// A Qur'an theme: a topic users browse by (patience, gratitude, mercy…)
/// bundled with the verses that speak to it.
///
/// Titles/descriptions/keywords are bilingual fields rather than ARB keys —
/// this is curated content, and the app picks the field matching the UI
/// locale (see the `xxxEn`/`xxxAr` convention used across feature data).
class QuranTheme {
  final String id;
  final String titleEn;
  final String titleAr;
  final String descriptionEn;
  final String descriptionAr;

  /// Extra search terms (both languages) so topic search finds a theme by
  /// the words users actually type, not only its exact title.
  final List<String> keywordsEn;
  final List<String> keywordsAr;

  final List<VerseRef> refs;

  const QuranTheme({
    required this.id,
    required this.titleEn,
    required this.titleAr,
    required this.descriptionEn,
    required this.descriptionAr,
    required this.keywordsEn,
    required this.keywordsAr,
    required this.refs,
  });
}

const kQuranThemes = <QuranTheme>[
  QuranTheme(
    id: 'patience',
    titleEn: 'Patience',
    titleAr: 'الصبر',
    descriptionEn:
        'The Qur\'an returns to patience again and again: steadfastness in '
        'hardship is never praised as weakness, but as the mark of those '
        'Allah loves and guides.',
    descriptionAr:
        'يكرر القرآن ذكر الصبر مرة بعد مرة: فالثبات في الشدائد ليس ضعفًا، '
        'بل علامة من يحبهم الله ويهديهم.',
    keywordsEn: ['sabr', 'steadfast', 'endurance', 'hardship', 'trial'],
    keywordsAr: ['تحمل', 'ثبات', 'شدائد', 'ابتلاء', 'مصيبة'],
    refs: [
      VerseRef(surah: 2, ayah: 153),
      VerseRef(surah: 2, ayah: 155),
      VerseRef(surah: 2, ayah: 156),
      VerseRef(surah: 2, ayah: 157),
      VerseRef(surah: 3, ayah: 200),
      VerseRef(surah: 11, ayah: 115),
    ],
  ),
  QuranTheme(
    id: 'gratitude',
    titleEn: 'Gratitude',
    titleAr: 'الشكر',
    descriptionEn:
        'Thankfulness is presented as both a response to blessing and a '
        'means of more of it — gratitude turns a gift into growth.',
    descriptionAr:
        'يُعرض الشكر بوصفه جوابًا على النعمة وسببًا لزيادتها؛ فالشكر يحوّل '
        'النعمة إلى نمو.',
    keywordsEn: ['shukr', 'thankful', 'blessing', 'increase'],
    keywordsAr: ['شكر', 'نعمة', 'زيادة', 'امتنان'],
    refs: [
      VerseRef(surah: 2, ayah: 152),
      VerseRef(surah: 14, ayah: 7),
      VerseRef(surah: 31, ayah: 12),
      VerseRef(surah: 34, ayah: 13),
      VerseRef(surah: 16, ayah: 114),
    ],
  ),
  QuranTheme(
    id: 'mercy',
    titleEn: 'Mercy',
    titleAr: 'الرحمة',
    descriptionEn:
        'Allah names Himself Ar-Rahman, Ar-Rahim again and again. His '
        'mercy precedes His wrath, encompasses everything, and is the '
        'lens through which every other name is read.',
    descriptionAr:
        'يصف القرآن الله بالرحمن الرحيم مرات لا تحصى. رحمته تسبق غضبه '
        'وتشمل كل شيء، وهي العدسة التي تُقرأ بها كل أسمائه الأخرى.',
    keywordsEn: ['rahma', 'compassion', 'forgiveness of Allah', 'kindness'],
    keywordsAr: ['رحمن', 'رحيم', 'لطف', 'رأفة'],
    refs: [
      VerseRef(surah: 21, ayah: 107),
      VerseRef(surah: 7, ayah: 156),
      VerseRef(surah: 6, ayah: 54),
      VerseRef(surah: 39, ayah: 53),
      VerseRef(surah: 17, ayah: 82),
    ],
  ),
  QuranTheme(
    id: 'forgiveness',
    titleEn: 'Forgiveness & Repentance',
    titleAr: 'المغفرة والتوبة',
    descriptionEn:
        'The door of repentance stays open until the sun rises from the '
        'west. No sin is too great for the One who forgives all sins.',
    descriptionAr:
        'باب التوبة مفتوح حتى تطلع الشمس من مغربها. لا ذنب أعظم من أن '
        'يغفره من يغفر الذنوب جميعًا.',
    keywordsEn: ['tawba', 'istighfar', 'repent', 'pardon', 'second chance'],
    keywordsAr: ['توبة', 'استغفار', 'عفو', 'غفران'],
    refs: [
      VerseRef(surah: 3, ayah: 135),
      VerseRef(surah: 4, ayah: 110),
      VerseRef(surah: 39, ayah: 53),
      VerseRef(surah: 42, ayah: 25),
      VerseRef(surah: 11, ayah: 114),
    ],
  ),
  QuranTheme(
    id: 'trust',
    titleEn: 'Trust in Allah',
    titleAr: 'التوكل على الله',
    descriptionEn:
        'Tawakkul is tying the camel and trusting Allah: take the means '
        'honestly, then rest your heart with the One who disposes all '
        'affairs.',
    descriptionAr:
        'التوكل هو عقل الناقة والتوكل على الله: خذ بالأسباب بصدق، ثم أرح '
        'قلبك بمن يدبر الأمور كلها.',
    keywordsEn: ['tawakkul', 'reliance', 'hasbunallah', 'sufficiency'],
    keywordsAr: ['توكل', 'اعتماد', 'كفاية', 'ثقة'],
    refs: [
      VerseRef(surah: 65, ayah: 3),
      VerseRef(surah: 3, ayah: 173),
      VerseRef(surah: 11, ayah: 56),
      VerseRef(surah: 8, ayah: 61),
      VerseRef(surah: 14, ayah: 12),
    ],
  ),
  QuranTheme(
    id: 'charity',
    titleEn: 'Charity & Giving',
    titleAr: 'الصدقة والعطاء',
    descriptionEn:
        'Giving is described as a loan to Allah that is multiplied many '
        'times over — wealth spent in His path is wealth truly kept.',
    descriptionAr:
        'يُوصف العطاء بأنه قرض لله يُضاعف أضعافًا كثيرة؛ فالمال الذي يُنفق '
        'في سبيل الله هو المال المحفوظ حقًا.',
    keywordsEn: ['sadaqah', 'zakat', 'spending', 'generosity'],
    keywordsAr: ['صدقة', 'زكاة', 'إنفاق', 'كرم', 'عطاء'],
    refs: [
      VerseRef(surah: 2, ayah: 261),
      VerseRef(surah: 2, ayah: 262),
      VerseRef(surah: 2, ayah: 271),
      VerseRef(surah: 3, ayah: 92),
      VerseRef(surah: 57, ayah: 18),
    ],
  ),
  QuranTheme(
    id: 'knowledge',
    titleEn: 'Knowledge',
    titleAr: 'العلم',
    descriptionEn:
        'The first revealed word was "Read". The Qur\'an honors those who '
        'know, describes learning as light, and asks believers to pray '
        'for increase in knowledge.',
    descriptionAr:
        'أول كلمة نزلت: «اقرأ». يكرم القرآن أهل العلم ويصف العلم بأنه نور، '
        'ويدعو المؤمنين أن يسألوا الله الزيادة منه.',
    keywordsEn: ['ilm', 'learning', 'read', 'understanding', 'wisdom'],
    keywordsAr: ['علم', 'قراءة', 'فهم', 'معرفة', 'حكمة'],
    refs: [
      VerseRef(surah: 96, ayah: 4),
      VerseRef(surah: 96, ayah: 5),
      VerseRef(surah: 20, ayah: 114),
      VerseRef(surah: 39, ayah: 9),
      VerseRef(surah: 58, ayah: 11),
    ],
  ),
  QuranTheme(
    id: 'justice',
    titleEn: 'Justice',
    titleAr: 'العدل',
    descriptionEn:
        'Justice is commanded even against one\'s own self and kin. The '
        'Qur\'an pairs it with excellence (ihsan) as the backbone of a '
        'righteous society.',
    descriptionAr:
        'العدل مأمور به ولو على النفس والأقربين. ويقرنه القرآن بالإحسان '
        'ليكونا معًا عماد المجتمع الصالح.',
    keywordsEn: ['adl', 'fairness', 'equity', 'rights'],
    keywordsAr: ['عدل', 'إنصاف', 'حقوق', 'قسط'],
    refs: [
      VerseRef(surah: 4, ayah: 135),
      VerseRef(surah: 5, ayah: 8),
      VerseRef(surah: 57, ayah: 25),
      VerseRef(surah: 16, ayah: 90),
    ],
  ),
  QuranTheme(
    id: 'parents',
    titleEn: 'Kindness to Parents',
    titleAr: 'بر الوالدين',
    descriptionEn:
        'After worshipping Allah alone, the next command is kindness to '
        'parents — so central that ingratitude to them is weighed '
        'alongside shirk.',
    descriptionAr:
        'بعد عبادة الله وحده يأتي الأمر بالإحسان إلى الوالدين في المرتبة '
        'الثانية؛ حتى إن عقوقهما يقارن بالشرك.',
    keywordsEn: ['birr', 'mother', 'father', 'family', 'parents rights'],
    keywordsAr: ['بر', 'والدين', 'أم', 'أب', 'أسرة'],
    refs: [
      VerseRef(surah: 17, ayah: 23),
      VerseRef(surah: 31, ayah: 14),
      VerseRef(surah: 46, ayah: 15),
      VerseRef(surah: 19, ayah: 14),
    ],
  ),
  QuranTheme(
    id: 'remembrance',
    titleEn: 'Remembrance of Allah',
    titleAr: 'ذكر الله',
    descriptionEn:
        'Hearts find rest in the remembrance of Allah. Dhikr is called '
        'the greater act of worship itself — the soul\'s daily food.',
    descriptionAr:
        '﴿ألا بذكر الله تطمئن القلوب﴾. والذكر هو أكبر العبادات نفسها — '
        'غذاء الروح اليومي.',
    keywordsEn: ['dhikr', 'remembrance', 'rest', 'hearts', 'tasbih'],
    keywordsAr: ['ذكر', 'طمأنينة', 'قلوب', 'تسبيح'],
    refs: [
      VerseRef(surah: 13, ayah: 28),
      VerseRef(surah: 29, ayah: 45),
      VerseRef(surah: 2, ayah: 152),
      VerseRef(surah: 33, ayah: 41),
    ],
  ),
  QuranTheme(
    id: 'paradise',
    titleEn: 'Paradise',
    titleAr: 'الجنة',
    descriptionEn:
        'Jannah is described with rivers, shade, spouses and rest — the '
        'reward of those who believed and did righteous deeds, rewarded '
        'beyond what any soul could imagine.',
    descriptionAr:
        'توصف الجنة بالأنهار والظلال والأزواج والراحة — جزاء الذين آمنوا '
        'وعملوا الصالحات بأجر لا يخطر على قلب بشر.',
    keywordsEn: ['jannah', 'heaven', 'gardens', 'reward', 'afterlife'],
    keywordsAr: ['جنة', 'نعيم', 'آخرة', 'ثواب'],
    refs: [
      VerseRef(surah: 2, ayah: 25),
      VerseRef(surah: 3, ayah: 15),
      VerseRef(surah: 18, ayah: 31),
      VerseRef(surah: 47, ayah: 12),
      VerseRef(surah: 55, ayah: 46),
    ],
  ),
  QuranTheme(
    id: 'worldly-life',
    titleEn: 'This Worldly Life',
    titleAr: 'الحياة الدنيا',
    descriptionEn:
        'The world is called play, amusement and delusion — real but '
        'brief. The Qur\'an keeps the believer\'s eyes on the lasting '
        'abode while living fully in this one.',
    descriptionAr:
        'تسمى الدنيا لهوًا ولعبًا ومتاعًا غرورًا — حقيقية لكنها قصيرة. '
        'ويبقي القرآن عين المؤمن على الدار الباقية مع حياة كاملة في '
        'هذه.',
    keywordsEn: ['dunya', 'world', 'delusion', 'temporary', 'life'],
    keywordsAr: ['دنيا', 'غرور', 'زائل', 'حياة'],
    refs: [
      VerseRef(surah: 29, ayah: 64),
      VerseRef(surah: 57, ayah: 20),
      VerseRef(surah: 3, ayah: 185),
      VerseRef(surah: 6, ayah: 32),
    ],
  ),
];
