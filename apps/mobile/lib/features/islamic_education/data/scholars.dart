/// A scholar on the Ask-a-Scholar panel.
///
/// NOTE: these are placeholder panel entries for the local-first
/// integration. There is no scholar backend in the repo yet — questions
/// are stored on-device (see AskScholarService) and this dataset is where
/// the verified panel will be replaced by server-provided scholars when
/// the Supabase `scholars` table lands.
class Scholar {
  final String id;
  final String nameEn;
  final String nameAr;
  final String specializationEn;
  final String specializationAr;
  final String affiliationEn;
  final String affiliationAr;
  final bool verified;

  const Scholar({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.specializationEn,
    required this.specializationAr,
    required this.affiliationEn,
    required this.affiliationAr,
    this.verified = true,
  });

  /// Maps a `scholars` server row (snake_case columns).
  factory Scholar.fromServerRow(Map<String, dynamic> row) => Scholar(
    id: row['id'] as String? ?? '',
    nameEn: row['name_en'] as String? ?? '',
    nameAr: row['name_ar'] as String? ?? '',
    specializationEn: row['specialization_en'] as String? ?? '',
    specializationAr: row['specialization_ar'] as String? ?? '',
    affiliationEn: row['affiliation_en'] as String? ?? '',
    affiliationAr: row['affiliation_ar'] as String? ?? '',
    verified: row['verified'] as bool? ?? true,
  );
}

const kScholars = <Scholar>[
  Scholar(
    id: 'ahmad-mansour',
    nameEn: 'Dr. Ahmad Mansour',
    nameAr: 'د. أحمد منصور',
    specializationEn: 'Qur\'an & Tafsir',
    specializationAr: 'القرآن والتفسير',
    affiliationEn: 'Al-Azhar University',
    affiliationAr: 'جامعة الأزهر',
  ),
  Scholar(
    id: 'fatima-zahra',
    nameEn: 'Dr. Fatima Zahra',
    nameAr: 'د. فاطمة الزهراء',
    specializationEn: 'Fiqh of Worship',
    specializationAr: 'فقه العبادات',
    affiliationEn: 'Qarawiyyin University',
    affiliationAr: 'جامعة القرويين',
  ),
  Scholar(
    id: 'khalid-rahman',
    nameEn: 'Shaykh Khalid Rahman',
    nameAr: 'الشيخ خالد رحمن',
    specializationEn: 'Family & Society',
    specializationAr: 'الأسرة والمجتمع',
    affiliationEn: 'Islamic University of Madinah',
    affiliationAr: 'الجامعة الإسلامية بالمدينة',
  ),
  Scholar(
    id: 'maryam-saleh',
    nameEn: 'Dr. Maryam Saleh',
    nameAr: 'د. مريم صالح',
    specializationEn: 'Seerah & Islamic History',
    specializationAr: 'السيرة والتاريخ الإسلامي',
    affiliationEn: 'University of Jordan',
    affiliationAr: 'الجامعة الأردنية',
  ),
  Scholar(
    id: 'omar-farouk',
    nameEn: 'Shaykh Omar Farouk',
    nameAr: 'الشيخ عمر فاروق',
    specializationEn: 'Finance & Zakat',
    specializationAr: 'المالية والزكاة',
    affiliationEn: 'IIUM Malaysia',
    affiliationAr: 'الجامعة الإسلامية العالمية ماليزيا',
  ),
];

/// A pre-answered question in the FAQ section — the most-asked
/// questions, answered once so users (and the panel) don't repeat work.
class FaqItem {
  final String id;
  final String categoryId;
  final String questionEn;
  final String questionAr;
  final String answerEn;
  final String answerAr;

  const FaqItem({
    required this.id,
    required this.categoryId,
    required this.questionEn,
    required this.questionAr,
    required this.answerEn,
    required this.answerAr,
  });
}

const kFaqItems = <FaqItem>[
  FaqItem(
    id: 'faq-break-wudu-gum',
    categoryId: 'prayer',
    questionEn: 'Does chewing gum break wudu\'?',
    questionAr: 'هل مضغ العلكة ينقض الوضوء؟',
    answerEn:
        'No. Chewing gum does not break wudu\' by itself. What would '
        'matter is swallowing a piece of food that has flavor/color '
        'dissolved in saliva while fasting — none of that applies to '
        'wudu\' itself.',
    answerAr:
        'لا. مضغ العلكة لا ينقض الوضوء بذاته. وما يؤثر هو ابتلاع بقايا '
        'طعام في الصوم، ولا علاقة لذلك بالوضوء نفسه.',
  ),
  FaqItem(
    id: 'faq-missed-prayers',
    categoryId: 'prayer',
    questionEn: 'I missed prayers for years. How do I make them up?',
    questionAr: 'فاتتني صلوات لسنوات. كيف أقضيها؟',
    answerEn:
        'The majority require making up every missed prayer in order, '
        'without delay once you are able — start with the missed ones '
        'alongside each daily prayer (adding an extra prayer with each '
        'of the five) until caught up, and repent for the delay. Some '
        'scholars hold abundant voluntary prayer replaces them; follow '
        'the view you are taught and do not despair of Allah\'s mercy.',
    answerAr:
        'الجمهور على وجوب قضاء كل صلاة فائتة مرتبًا دون تأخير متى '
        'قدرت — ابدأ بالفائتة مع كل صلاة يومية (زد صلاة قضاء مع كل فرض) '
        'حتى تنتهي، وتُب من التأخير. وبعض العلماء يرى كثرة النوافل '
        'تغني عنها؛ فاتبع ما عُلِّمت ولا تقنط من رحمة الله.',
  ),
  FaqItem(
    id: 'faq-zakat-salary',
    categoryId: 'zakat',
    questionEn: 'Do I pay zakat on my monthly salary?',
    questionAr: 'هل أزكّي راتبي الشهري؟',
    answerEn:
        'Zakat is due on money saved above the nisab (85g of gold\'s '
        'value) for a full lunar year — 2.5% of the saved amount. '
        'Money spent during the month is not zakatable; what remains '
        'saved accumulates toward your zakat date. Use the Zakat '
        'Calculator in the app for the computation.',
    answerAr:
        'الزكاة واجبة على المال المدّخر فوق النصاب (قيمة 85 غرامًا من '
        'الذهب) إذا حال عليه الحول القمري — بنسبة 2.5% من المبلغ '
        'المدّخر. وما يُنفق خلال الشهر لا زكاة فيه؛ والباقي يتراكم إلى '
        'موعد زكاتك. استخدم حاسبة الزكاة في التطبيق للحساب.',
  ),
  FaqItem(
    id: 'faq-fasting-injections',
    categoryId: 'fasting',
    questionEn: 'Do medical injections break the fast?',
    questionAr: 'هل الإبر الطبية تفسد الصوم؟',
    answerEn:
        'The majority of contemporary fiqh councils rule that '
        'injections — intramuscular or intravenous — do not break '
        'the fast, because they are not food or drink reaching the '
        'stomach through a natural passage. Nutritional IV drips are '
        'treated differently by many scholars; check your case '
        'specifically.',
    answerAr:
        'جمهور المجامع الفقهية المعاصرة على أن الإبر — عضلية كانت أو '
        'وريدية — لا تفسد الصوم، لأنها ليست طعامًا ولا شرابًا يصل '
        'المعدة من منفذ طبيعي. أما المحاليل المغذية فحكمها مختلف عند '
        'كثيرين؛ فاسأل عن حالتك بتحديد.',
  ),
  FaqItem(
    id: 'faq-interest-loan',
    categoryId: 'finance',
    questionEn: 'Is a bank loan with interest allowed?',
    questionAr: 'هل القرض البنكي بفوائد جائز؟',
    answerEn:
        'Interest (riba) on loans is prohibited by Qur\'an 2:275 in '
        'the view of the overwhelming majority of scholars, past and '
        'present. Islamic banks offer asset-based alternatives '
        '(murabaha, ijara, musharaka); for housing or business '
        'financing, ask with your actual contract so the structure '
        'can be assessed.',
    answerAr:
        'فوائد القروض (الربا) محرمة بنص البقرة 275 عند جمهور العلماء '
        'قديمًا وحديثًا. وتقدم المصارف الإسلامية بدائل قائمة على الأصول '
        '(مرابحة وإجارة ومشاركة)؛ ولتمويل السكن أو التجارة اسأل وعقدك '
        'الفعلي بين يديك ليُقيَّم هيكله.',
  ),
  FaqItem(
    id: 'faq-womens-prayer-mosque',
    categoryId: 'prayer',
    questionEn: 'Can women pray in the mosque?',
    questionAr: 'هل يجوز للمرأة الصلاة في المسجد؟',
    answerEn:
        'Yes — the Prophet ﷺ said "Do not prevent the female servants '
        'of Allah from His mosques." It is permitted and rewarded when '
        'she chooses it, with modest dress and without perfume; '
        'praying at home carries equal reward in the well-known '
        'teachings, so both choices are honored.',
    answerAr:
        'نعم — قال النبي ﷺ: «لا تمنعوا إماء الله مساجد الله». وهو جائز '
        'ومأجور متى اختارته المرأة بلباس محتشم ودون طيب؛ والصلاة في '
        'البيت لها الأجر نفسه في الأحاديث المشهورة، فالخياران '
        'محترمان.',
  ),
];
