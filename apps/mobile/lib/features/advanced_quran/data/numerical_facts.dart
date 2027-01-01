/// One numerical fact about the Qur'an. Counts in this dataset are the
/// widely-reported figures; where counting methods differ (e.g. including
/// or excluding the basmalah, or counting derivative forms of a word) the
/// description says so instead of presenting one number as absolute.
class NumericalFact {
  final String id;
  final String categoryId;
  final String titleEn;
  final String titleAr;

  /// The headline number, kept as display text (e.g. `6,236`, `VIII`).
  final String value;

  final String descriptionEn;
  final String descriptionAr;

  const NumericalFact({
    required this.id,
    required this.categoryId,
    required this.titleEn,
    required this.titleAr,
    required this.value,
    required this.descriptionEn,
    required this.descriptionAr,
  });
}

/// Bilingual category labels for [NumericalFact.categoryId]s.
const kNumericalFactCategories = <String, ({String en, String ar})>{
  'structure': (en: 'Structure', ar: 'البنية'),
  'records': (en: 'Records', ar: 'أرقام قياسية'),
  'words': (en: 'Words & Letters', ar: 'الكلمات والحروف'),
};

const kNumericalFacts = <NumericalFact>[
  NumericalFact(
    id: 'surahs-114',
    categoryId: 'structure',
    titleEn: 'Surahs',
    titleAr: 'عدد السور',
    value: '114',
    descriptionEn:
        'The Qur\'an is arranged into 114 surahs, from Al-Fatihah (7 '
        'verses) to An-Nas (6 verses). They are ordered roughly by '
        'length — longest to shortest — not chronologically.',
    descriptionAr:
        'يُرتَّب القرآن في 114 سورة، من الفاتحة (7 آيات) إلى الناس '
        '(6 آيات). وهي مرتبة تقريبًا من الأطول إلى الأقصر، لا تاريخيًا.',
  ),
  NumericalFact(
    id: 'verses-6236',
    categoryId: 'structure',
    titleEn: 'Verses',
    titleAr: 'عدد الآيات',
    value: '6,236',
    descriptionEn:
        'The commonly cited verse count is 6,236 — excluding the '
        'basmalahs at the head of surahs. Counting those 113 '
        'basmalahs (plus the one inside Surah An-Naml) gives 6,348. '
        'Small differences between counts come from where readers '
        'divide long verses, not from different texts.',
    descriptionAr:
        'عدد الآيات المشهور 6,236 — دون حساب البسملات في أوائل السور. '
        'وبحسابها (113 بسملة، زائد واحدة داخل سورة النمل) يصبح العدد '
        '6,348. والفروقات الصغيرة بين العدّات تأتي من مواضع تقسيم '
        'الآيات الطويلة، لا من اختلاف النصوص.',
  ),
  NumericalFact(
    id: 'ajza-30',
    categoryId: 'structure',
    titleEn: 'Ajza (Parts)',
    titleAr: 'الأجزاء',
    value: '30',
    descriptionEn:
        'For ease of daily reading the Qur\'an is divided into 30 '
        'equal ajza\' (parts), one per day over a month. Each juz\' '
        'is further split into 2 hizb and 8 rub\' al-hizb (quarters) — '
        '240 quarters in total.',
    descriptionAr:
        'لأجل القراءة اليومية قُسّم القرآن إلى 30 جزءًا متساويًا، جزء '
        'كل يوم على مدار شهر. وينقسم كل جزء إلى حزبين و8 أرباع حزب — '
        'فيصبح المجموع 240 ربعًا.',
  ),
  NumericalFact(
    id: 'pages-604',
    categoryId: 'structure',
    titleEn: 'Pages (Madinah Mushaf)',
    titleAr: 'صفحات المصحف (المدينة)',
    value: '604',
    descriptionEn:
        'The standard Madinah mushaf printed by the King Fahd Complex '
        'has 604 pages, with every juz\' beginning on a right-hand page '
        'so a reader always opens a fresh part on the right.',
    descriptionAr:
        'عدد صفحات مصحف المدينة المعياري الصادر عن مجمع الملك فهد 604 '
        'صفحات، ويبدأ كل جزء في صفحة يمنى دائمًا ليتيسر فتح الجزء الجديد '
        'باليمنى.',
  ),
  NumericalFact(
    id: 'longest-surah',
    categoryId: 'records',
    titleEn: 'Longest Surah: Al-Baqarah',
    titleAr: 'أطول سورة: البقرة',
    value: '286',
    descriptionEn:
        'Al-Baqarah ("The Cow") is the longest surah with 286 verses — '
        'nearly 5% of the entire Qur\'an in a single chapter. It is '
        'also the first surah revealed in Madinah.',
    descriptionAr:
        'سورة البقرة أطول سورة بـ286 آية — أي نحو 5% من القرآن كله في '
        'سورة واحدة. وهي أيضًا أول سورة نزلت في المدينة.',
  ),
  NumericalFact(
    id: 'shortest-surah',
    categoryId: 'records',
    titleEn: 'Shortest Surah: Al-Kawthar',
    titleAr: 'أقصر سورة: الكوثر',
    value: '3',
    descriptionEn:
        'Al-Kawthar ("Abundance") has just 3 verses and 10 words — yet '
        'a whole surah of the eternal Qur\'an fits in a single breath.',
    descriptionAr:
        'سورة الكوثر 3 آيات فقط و10 كلمات — ومع ذلك فهي سورة كاملة من '
        'القرآن الخالد تسعها نَفَس واحد.',
  ),
  NumericalFact(
    id: 'first-revealed',
    categoryId: 'records',
    titleEn: 'First Revelation',
    titleAr: 'أول ما نزل',
    value: '96:1–5',
    descriptionEn:
        'The majority of scholars hold that the first verses revealed '
        'were the first five of Surah Al-\'Alaq — "Read, in the name of '
        'your Lord who created…" — making reading the very first '
        'command of the revelation.',
    descriptionAr:
        'يرى جمهور العلماء أن أول ما نزل هو الخمس الآيات الأولى من سورة '
        'العلق — «اقرأ باسم ربك الذي خلق» — فتكون القراءة أول أمر في '
        'الوحي.',
  ),
  NumericalFact(
    id: 'makki-madani',
    categoryId: 'structure',
    titleEn: 'Makki & Madani Surahs',
    titleAr: 'السور المكية والمدنية',
    value: '86 / 28',
    descriptionEn:
        'By the common classification, 86 surahs are Makki (revealed '
        'before the Hijrah, focused on belief and the Hereafter) and '
        '28 are Madani (revealed in Madinah, focused more on law and '
        'society). Classifications differ slightly on disputed surahs.',
    descriptionAr:
        'في التصنيف المشهور، 86 سورة مكية (نزلت قبل الهجرة وتركز على '
        'العقيدة والآخرة) و28 مدنية (نزلت في المدينة وتركز أكثر على '
        'الأحكام والمجتمع). وتختلف التصنيفات قليلًا في السور المختلف '
        'فيها.',
  ),
  NumericalFact(
    id: 'musa-136',
    categoryId: 'records',
    titleEn: 'Musa Mentioned Most',
    titleAr: 'موسى الأكثر ذكرًا',
    value: '136',
    descriptionEn:
        'The prophet Musa (Moses) is named 136 times — more than any '
        'other person in the Qur\'an — and his story is told in more '
        'surahs than any other prophet\'s.',
    descriptionAr:
        'ذُكر اسم موسى عليه السلام 136 مرة — أكثر من أي شخص آخر في '
        'القرآن — وقصته وردت في سور أكثر من أي نبي آخر.',
  ),
  NumericalFact(
    id: 'word-allah',
    categoryId: 'words',
    titleEn: 'The Word "Allah"',
    titleAr: 'لفظ الجلالة',
    value: '≈2,699',
    descriptionEn:
        'The word "Allah" itself occurs roughly 2,699 times in the '
        'Qur\'an by the common count. Inclusive counts that also '
        'measure attached forms (like "billah" — "by Allah") come out '
        'higher, which is why published figures vary.',
    descriptionAr:
        'يرد لفظ الجلالة «الله» نحو 2,699 مرة في القرآن بالعدّ المشهور. '
        'والأعداد الأعلى تشمل الصيغ المتصلة (مثل «بالله»)، ولذلك تختلف '
        'الأرقام المنشورة.',
  ),
  NumericalFact(
    id: 'muqattaat-29',
    categoryId: 'words',
    titleEn: 'Surahs Opening with Disconnected Letters',
    titleAr: 'سور افتُتحت بحروف مقطعة',
    value: '29',
    descriptionEn:
        'Twenty-nine surahs open with mysterious letter-clusters like '
        'Alif-Lam-Meem and Ya-Seen. They are among the most discussed '
        'phenomena in Qur\'anic studies — a standing invitation to '
        'contemplate how divine speech is woven.',
    descriptionAr:
        'تسع وعشرون سورة تُفتتح بحروف مقطعة مثل «الم» و«يس». وهي من أكثر '
        'ظواهر الدراسات القرآنية بحثًا — دعوة دائمة للتأمل في كيفية نسيج '
        'الكلام الإلهي.',
  ),
  NumericalFact(
    id: 'juz-amma-starts',
    categoryId: 'structure',
    titleEn: 'Where Juz\' Amma Begins',
    titleAr: 'بداية جزء عمّ',
    value: '78',
    descriptionEn:
        'The 30th and most-memorized juz\' — Juz\' Amma — begins at '
        'Surah 78, An-Naba\', and contains the 37 short surahs from '
        'An-Naba\' to An-Nas, the backbone of daily prayer recitation.',
    descriptionAr:
        'يبدأ الجزء الثلاثون والأكثر حفظًا — جزء عمّ — بسورة النبأ (78)، '
        'ويضم السور القصيرة السبع والثلاثين من النبأ إلى الناس، وهي عماد '
        'قراءة الصلوات اليومية.',
  ),
];
