import 'guide_models.dart';
import 'hajj_umrah_data.dart';
import 'janaza_data.dart';
import 'wudu_salah_data.dart';

/// Word-by-word Qur'an study data for a curated selection of short
/// surahs: every word with its Arabic form, transliteration and
/// meaning in English and Arabic, plus a one-line tadabbur
/// (reflection) for each ayah.
///
/// Scope is intentionally curated (Al-Fatiha and the closing short
/// surahs most often memorized and recited) so every entry can be
/// checked word by word; the structure extends to further surahs by
/// adding [WordByWordSurah] entries.
class WordByWordWord {
  const WordByWordWord({
    required this.arabic,
    required this.transliteration,
    required this.meaningEn,
    required this.meaningAr,
  });

  final String arabic;
  final String transliteration;
  final String meaningEn;
  final String meaningAr;
}

class WordByWordAyah {
  const WordByWordAyah({
    required this.number,
    required this.words,
    required this.reflectionEn,
    required this.reflectionAr,
  });

  /// Ayah number within its surah (1-based).
  final int number;
  final List<WordByWordWord> words;

  /// Short tadabbur reflection on this ayah.
  final String reflectionEn;
  final String reflectionAr;

  /// The ayah's Arabic text reconstructed from its words.
  String get arabicText => words.map((w) => w.arabic).join(' ');
}

class WordByWordSurah {
  const WordByWordSurah({
    required this.number,
    required this.nameEn,
    required this.nameAr,
    required this.ayahs,
  });

  final int number;
  final String nameEn;
  final String nameAr;
  final List<WordByWordAyah> ayahs;

  String name(bool isArabic) => isArabic ? nameAr : nameEn;
}

WordByWordWord _w(String arabic, String translit, String en, String ar) =>
    WordByWordWord(
      arabic: arabic,
      transliteration: translit,
      meaningEn: en,
      meaningAr: ar,
    );

final kWordByWordSurahs = <WordByWordSurah>[
  WordByWordSurah(
    number: 1,
    nameEn: 'Al-Fatiha',
    nameAr: 'الفاتحة',
    ayahs: [
      WordByWordAyah(
        number: 1,
        reflectionEn:
            'Every act begins covered by Allah\u2019s mercy \u2014 the Basmalah frames the whole Qur\u2019an.',
        reflectionAr:
            'كل عمل يبدأ باستحضار رحمة الله \u2014 فالبسملة تفتتح المصحف كله.',
        words: [
          _w('بِسْمِ', 'bismi', 'In the name', 'باسم'),
          _w('اللَّهِ', 'Allahi', 'of Allah', 'الله'),
          _w('الرَّحْمَٰنِ', 'ar-Rahmani', 'the Most Gracious', 'الرحمن'),
          _w('الرَّحِيمِ', 'ar-Rahim', 'the Most Merciful', 'الرحيم'),
        ],
      ),
      WordByWordAyah(
        number: 2,
        reflectionEn:
            'Praise belongs to Allah alone because lordship of all worlds belongs to Him alone.',
        reflectionAr: 'الحمد لله وحده لأن الربوبية للعوالم كلها له وحده.',
        words: [
          _w('الْحَمْدُ', 'al-hamdu', 'All praise', 'الحمد'),
          _w('لِلَّهِ', 'lillahi', 'be to Allah', 'لله'),
          _w('رَبِّ', 'rabbi', 'Lord', 'ربّ'),
          _w('الْعَالَمِينَ', 'al-\u2019alamin', 'of the worlds', 'العالمين'),
        ],
      ),
      WordByWordAyah(
        number: 3,
        reflectionEn:
            'Mercy is named twice after praise: Allah\u2019s mercy precedes His judgment.',
        reflectionAr:
            'ذُكرت الرحمة مرتين بعد الحمد: فالنعمة والرحمة تسبقان الجزاء.',
        words: [
          _w('الرَّحْمَٰنِ', 'ar-Rahmani', 'the Most Gracious', 'الرحمن'),
          _w('الرَّحِيمِ', 'ar-Rahim', 'the Most Merciful', 'الرحيم'),
        ],
      ),
      WordByWordAyah(
        number: 4,
        reflectionEn:
            'Ownership of the Day of Judgment concentrates the mind: every deed will be weighed.',
        reflectionAr:
            'ملكية يوم الجزاء تُركّز القلب: فكل عمل سيُوزن ويُحاسب عليه.',
        words: [
          _w('مَالِكِ', 'maliki', 'Master', 'مالك'),
          _w('يَوْمِ', 'yawmi', 'of the Day', 'يوم'),
          _w('الدِّينِ', 'ad-din', 'of Judgment', 'الدين والجزاء'),
        ],
      ),
      WordByWordAyah(
        number: 5,
        reflectionEn:
            'Worship and seeking help are directed to Allah alone \u2014 no partner in either.',
        reflectionAr:
            'العبادة والاستعانة لله وحده \u2014 لا شريك في أيٍّ منهما.',
        words: [
          _w('إِيَّاكَ', 'iyyaka', 'You alone', 'إياك وحدك'),
          _w('نَعْبُدُ', 'na\u2019budu', 'we worship', 'نعبد'),
          _w('وَإِيَّاكَ', 'wa-iyyaka', 'and You alone', 'وإياك وحدك'),
          _w('نَسْتَعِينُ', 'nasta\u2019in', 'we seek help', 'نستعين'),
        ],
      ),
      WordByWordAyah(
        number: 6,
        reflectionEn:
            'The greatest daily request: guidance to the straight path, repeated in every prayer.',
        reflectionAr:
            'أعظم مطلب يومي: الهداية إلى الصراط المستقيم، تتكرر في كل صلاة.',
        words: [
          _w('اهْدِنَا', 'ihdina', 'Guide us', 'اهدنا'),
          _w('الصِّرَاطَ', 'as-sirata', 'the Path', 'الصراط'),
          _w('الْمُسْتَقِيمَ', 'al-mustaqim', 'the Straight', 'المستقيم'),
        ],
      ),
      WordByWordAyah(
        number: 7,
        reflectionEn:
            'Safety lies in the company of those favored by Allah, away from both anger and straying.',
        reflectionAr:
            'الأمان في طريق من أنعم الله عليهم، بعيدًا عن الغضب والضلال معًا.',
        words: [
          _w('صِرَاطَ', 'sirata', 'The path', 'صراط'),
          _w('الَّذِينَ', 'alladhina', 'of those', 'الذين'),
          _w('أَنْعَمْتَ', 'an\u2019amta', 'You have favored', 'أنعمت عليهم'),
          _w('عَلَيْهِمْ', '\u2019alayhim', 'upon them', 'عليهم'),
          _w('غَيْرِ', 'ghayri', 'not', 'غير'),
          _w('الْمَغْضُوبِ', 'al-maghdubi', 'those who earned anger', 'المغضوب'),
          _w('عَلَيْهِمْ', '\u2019alayhim', 'upon them', 'عليهم'),
          _w('وَلَا', 'wa-la', 'nor', 'ولا'),
          _w('الضَّالِّينَ', 'ad-dallin', 'those who stray', 'الضالّين'),
        ],
      ),
    ],
  ),
  WordByWordSurah(
    number: 103,
    nameEn: 'Al-\u2019Asr',
    nameAr: 'العصر',
    ayahs: [
      WordByWordAyah(
        number: 1,
        reflectionEn:
            'Allah swears by time itself \u2014 the very capital every human is given.',
        reflectionAr: 'أقسم الله بالدهر نفسه \u2014 رأس مال كل إنسان.',
        words: [_w('وَالْعَصْرِ', 'wal-\u2019asr', 'By time', 'والعصر')],
      ),
      WordByWordAyah(
        number: 2,
        reflectionEn:
            'Time passing is loss unless it is filled with faith and righteous action.',
        reflectionAr:
            'مرور الزمن خسارة ما لم يُملأ بالإيمان والعمل الصالح.',
        words: [
          _w('إِنَّ', 'inna', 'Indeed', 'إنّ'),
          _w('الْإِنسَانَ', 'al-insana', 'mankind', 'الإنسان'),
          _w('لَفِي', 'la-fi', 'is surely in', 'لفي'),
          _w('خُسْرٍ', 'khusrin', 'loss', 'خسر'),
        ],
      ),
      WordByWordAyah(
        number: 3,
        reflectionEn:
            'Four qualities rescue from loss: faith, righteous deeds, and mutual counsel to truth and patience.',
        reflectionAr:
            'أربع خصال تنجي من الخسارة: الإيمان والعمل الصالح والتواصي بالحق والصبر.',
        words: [
          _w('إِلَّا', 'illa', 'Except', 'إلا'),
          _w('الَّذِينَ', 'alladhina', 'those who', 'الذين'),
          _w('آمَنُوا', 'amanu', 'believe', 'آمنوا'),
          _w('وَعَمِلُوا', 'wa-\u2019amilus', 'and do', 'وعملوا'),
          _w('الصَّالِحَاتِ', 'as-salihati', 'righteous deeds', 'الصالحات'),
          _w('وَتَوَاصَوْا', 'wa-tawasaw', 'and advise one another', 'وتواصوا'),
          _w('بِالْحَقِّ', 'bil-haqqi', 'to truth', 'بالحق'),
          _w('وَتَوَاصَوْا', 'wa-tawasaw', 'and advise one another', 'وتواصوا'),
          _w('بِالصَّبْرِ', 'bis-sabri', 'to patience', 'بالصبر'),
        ],
      ),
    ],
  ),
  WordByWordSurah(
    number: 108,
    nameEn: 'Al-Kawthar',
    nameAr: 'الكوثر',
    ayahs: [
      WordByWordAyah(
        number: 1,
        reflectionEn:
            'To the Prophet \ufdfa, mocked as "cut off," Allah grants Al-Kawthar \u2014 abundance without end.',
        reflectionAr:
            'للنبي ﷺ الذي سُخِر منه بأنه «أبتر»، أعطى الله الكوثر \u2014 عطاءً لا ينقطع.',
        words: [
          _w('إِنَّا', 'inna', 'Indeed We', 'إنا'),
          _w('أَعْطَيْنَاكَ', 'a\u2019taynaka', 'have granted you', 'أعطيناك'),
          _w('الْكَوْثَرَ', 'al-kawthar', 'Al-Kawthar (abundance)', 'الكوثر'),
        ],
      ),
      WordByWordAyah(
        number: 2,
        reflectionEn:
            'Gratitude for gifts answers with prayer and sacrifice \u2014 worship returns the blessing to its Giver.',
        reflectionAr:
            'شكر النعم يكون بالصلاة والنحر \u2014 فالعبادة تُعيد النعمة إلى صاحبها.',
        words: [
          _w('فَصَلِّ', 'fa-salli', 'So pray', 'فصلِّ'),
          _w('لِرَبِّكَ', 'li-rabbika', 'to your Lord', 'لربك'),
          _w('وَانْحَرْ', 'wa-nhar', 'and sacrifice', 'وانحر'),
        ],
      ),
      WordByWordAyah(
        number: 3,
        reflectionEn:
            'Whoever hates the truth is the one truly cut off from every good, not the Prophet.',
        reflectionAr:
            'مبغضُ الهدى هو الأبتر الحقيقي المنقطع من كل خير، لا النبي ﷺ.',
        words: [
          _w('إِنَّ', 'inna', 'Indeed', 'إنّ'),
          _w('شَانِئَكَ', 'shani\u2019aka', 'your enemy', 'شانئك ومبغضك'),
          _w('هُوَ', 'huwa', 'he', 'هو'),
          _w('الْأَبْتَرُ', 'al-abtar', 'is the cut-off one', 'الأبتر'),
        ],
      ),
    ],
  ),
  WordByWordSurah(
    number: 112,
    nameEn: 'Al-Ikhlas',
    nameAr: 'الإخلاص',
    ayahs: [
      WordByWordAyah(
        number: 1,
        reflectionEn:
            'Say: He is Allah, One. The whole creed of Islam is gathered in this opening.',
        reflectionAr: 'قل: هو الله أحد. عقيدة الإسلام كلها مجتمعة في هذا الافتتاح.',
        words: [
          _w('قُلْ', 'qul', 'Say', 'قل'),
          _w('هُوَ', 'huwa', 'He', 'هو'),
          _w('اللَّهُ', 'Allahu', 'Allah', 'الله'),
          _w('أَحَدٌ', 'ahadun', '(is) One', 'أحد'),
        ],
      ),
      WordByWordAyah(
        number: 2,
        reflectionEn:
            'As-Samad: to Him all creation turns for its needs, and He needs nothing.',
        reflectionAr:
            'الصمد: إليه يقصد الخلق كلهم لحاجاتهم، وهو غني عن كل شيء.',
        words: [
          _w('اللَّهُ', 'Allahu', 'Allah', 'الله'),
          _w('الصَّمَدُ', 'as-samad', 'the Eternal Refuge', 'الصمد'),
        ],
      ),
      WordByWordAyah(
        number: 3,
        reflectionEn:
            'Neither begetting nor born: Allah transcends every creaturely likeness.',
        reflectionAr: 'لم يلد ولم يولد: تنزّه الله عن كل مشابهة للخلق.',
        words: [
          _w('لَمْ', 'lam', 'Not', 'لم'),
          _w('يَلِدْ', 'yalid', 'He begets', 'يلد'),
          _w('وَلَمْ', 'wa-lam', 'nor', 'ولم'),
          _w('يُولَدْ', 'yulad', 'is He born', 'يولد'),
        ],
      ),
      WordByWordAyah(
        number: 4,
        reflectionEn:
            'Nothing in existence is His equal; the surah closes every door to likening Allah to creation.',
        reflectionAr:
            'ليس له شيء كفوًا أحد؛ فالسورة تُغلق كل باب لتشبيه الله بخلقه.',
        words: [
          _w('وَلَمْ', 'wa-lam', 'And not', 'ولم'),
          _w('يَكُن', 'yakun', 'there is', 'يكن'),
          _w('لَّهُ', 'lahu', 'to Him', 'له'),
          _w('كُفُوًا', 'kufuwan', 'an equivalent', 'كفؤًا'),
          _w('أَحَدٌ', 'ahadun', 'anyone', 'أحد'),
        ],
      ),
    ],
  ),
  WordByWordSurah(
    number: 113,
    nameEn: 'Al-Falaq',
    nameAr: 'الفلق',
    ayahs: [
      WordByWordAyah(
        number: 1,
        reflectionEn:
            'Seek refuge with the Lord of daybreak \u2014 He who splits darkness with morning light.',
        reflectionAr:
            'استعذ برب الفلق \u2014 الذي يفلق الظلام بنور الصباح.',
        words: [
          _w('قُلْ', 'qul', 'Say', 'قل'),
          _w('أَعُوذُ', 'a\u2019udhu', 'I seek refuge', 'أعوذ'),
          _w('بِرَبِّ', 'bi-rabbi', 'in the Lord', 'بربّ'),
          _w('الْفَلَقِ', 'al-falaq', 'of the daybreak', 'الفلق'),
        ],
      ),
      WordByWordAyah(
        number: 2,
        reflectionEn:
            'The first refuge: from the evil of everything Allah created \u2014 nothing escapes His knowledge.',
        reflectionAr:
            'أول الاستعاذات: من شر ما خلق \u2014 فلا شيء يخرج عن علمه.',
        words: [
          _w('مِن', 'min', 'From', 'من'),
          _w('شَرِّ', 'sharri', 'the evil', 'شرّ'),
          _w('مَا', 'ma', 'of what', 'ما'),
          _w('خَلَقَ', 'khalaqa', 'He created', 'خلق'),
        ],
      ),
      WordByWordAyah(
        number: 3,
        reflectionEn:
            'Darkness is singled out: in the night, harms spread unseen, so refuge is doubled.',
        reflectionAr:
            'خُصّت الظلمة: ففي الليل تنتشر الآفات خفية، فتتضاعف الاستعاذة.',
        words: [
          _w('وَمِن', 'wa-min', 'And from', 'ومن'),
          _w('شَرِّ', 'sharri', 'the evil', 'شرّ'),
          _w('غَاسِقٍ', 'ghasiqin', 'of darkness', 'غاسق'),
          _w('إِذَا', 'idha', 'when', 'إذا'),
          _w('وَقَبَ', 'waqaba', 'it settles', 'وقف وانتشر'),
        ],
      ),
      WordByWordAyah(
        number: 4,
        reflectionEn:
            'Magic harms by knots and whispers; certainty in Allah\u2019s protection nullifies it.',
        reflectionAr:
            'ضرر السحر بالعُقد والنفث؛ واليقين بحفظ الله يُبطله.',
        words: [
          _w('وَمِن', 'wa-min', 'And from', 'ومن'),
          _w('شَرِّ', 'sharri', 'the evil', 'شرّ'),
          _w('النَّفَّاثَاتِ', 'an-naffathati', 'of the blowers', 'النفاثات'),
          _w('فِي', 'fi', 'in', 'في'),
          _w('الْعُقَدِ', 'al-\u2019uqad', 'the knots', 'العقد'),
        ],
      ),
      WordByWordAyah(
        number: 5,
        reflectionEn:
            'Envy strikes when it acts; remembering Allah at its moment breaks its power.',
        reflectionAr:
            'الحسد يضرّ إذا وقع؛ وذكر الله عند وقوعه يكسر قوته.',
        words: [
          _w('وَمِن', 'wa-min', 'And from', 'ومن'),
          _w('شَرِّ', 'sharri', 'the evil', 'شرّ'),
          _w('حَاسِدٍ', 'hasidin', 'of an envier', 'حاسد'),
          _w('إِذَا', 'idha', 'when', 'إذا'),
          _w('حَسَدَ', 'hasada', 'he envies', 'حسد'),
        ],
      ),
    ],
  ),
  WordByWordSurah(
    number: 114,
    nameEn: 'An-Nas',
    nameAr: 'الناس',
    ayahs: [
      WordByWordAyah(
        number: 1,
        reflectionEn:
            'Begin with Lordship: the One who created and owns mankind is the refuge.',
        reflectionAr: 'ابدأ بالربوبية: فمن خلق الناس وملكهم هو الملاذ.',
        words: [
          _w('قُلْ', 'qul', 'Say', 'قل'),
          _w('أَعُوذُ', 'a\u2019udhu', 'I seek refuge', 'أعوذ'),
          _w('بِرَبِّ', 'bi-rabbi', 'in the Lord', 'بربّ'),
          _w('النَّاسِ', 'an-nas', 'of mankind', 'الناس'),
        ],
      ),
      WordByWordAyah(
        number: 2,
        reflectionEn:
            'Then kingship: Allah alone rules every affair of the sons of Adam.',
        reflectionAr: 'ثم بالملك: فالله وحده ملك أمور بني آدم كلها.',
        words: [
          _w('مَلِكِ', 'maliki', 'King', 'ملك'),
          _w('النَّاسِ', 'an-nas', 'of mankind', 'الناس'),
        ],
      ),
      WordByWordAyah(
        number: 3,
        reflectionEn:
            'Then godhood: He alone is worshipped; refuge with Him is refuge with the only God.',
        reflectionAr: 'ثم بالألوهية: فهو وحده المعبود؛ والاستعاذة به استعاذة بالإله وحده.',
        words: [
          _w('إِلَٰهِ', 'ilahi', 'God', 'إله'),
          _w('النَّاسِ', 'an-nas', 'of mankind', 'الناس'),
        ],
      ),
      WordByWordAyah(
        number: 4,
        reflectionEn:
            'The whisperer retreats at remembrance and returns at heedlessness \u2014 guard the tongue and heart.',
        reflectionAr:
            'الوسواس الخنّاس يختفي عند الذكر ويعود عند الغفلة \u2014 فاحفظ لسانك وقلبك.',
        words: [
          _w('مِن', 'min', 'From', 'من'),
          _w('شَرِّ', 'sharri', 'the evil', 'شرّ'),
          _w('الْوَسْوَاسِ', 'al-waswasi', 'of the whisperer', 'الوسواس'),
          _w('الْخَنَّاسِ', 'al-khannasi', 'who withdraws', 'الخناس'),
        ],
      ),
      WordByWordAyah(
        number: 5,
        reflectionEn:
            'Whispers target the chest \u2014 the seat of intention \u2014 so awareness must guard it.',
        reflectionAr:
            'الوسوسة تستهدف الصدر \u2014 مقرّ النية \u2014 فاليقظة تحرسه.',
        words: [
          _w('الَّذِي', 'alladhi', 'Who', 'الذي'),
          _w('يُوَسْوِسُ', 'yuwaswisu', 'whispers', 'يوسوس'),
          _w('فِي', 'fi', 'in', 'في'),
          _w('صُدُورِ', 'suduri', 'chests', 'صدور'),
          _w('النَّاسِ', 'an-nas', 'of mankind', 'الناس'),
        ],
      ),
      WordByWordAyah(
        number: 6,
        reflectionEn:
            'Jinn and mankind alike: every whisperer among both kinds is covered by this refuge.',
        reflectionAr:
            'من الجنة والناس جميعًا: كل موسوس من الصنفين تشمله هذه الاستعاذة.',
        words: [
          _w('مِنَ', 'mina', 'Among', 'من'),
          _w('الْجِنَّةِ', 'al-jinnati', 'jinn', 'الجنة'),
          _w('وَالنَّاسِ', 'wan-nasi', 'and mankind', 'والناس'),
        ],
      ),
    ],
  ),
];

/// All guides in hub display order.
const kAllRitualGuides = <Guide>[
  kHajjGuide,
  kUmrahGuide,
  kWuduGuide,
  kSalahGuide,
  kJanazaGuide,
];
