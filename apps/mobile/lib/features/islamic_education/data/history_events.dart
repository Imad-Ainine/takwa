import 'timeline_models.dart';

/// Eras of the wider Islamic-history timeline.
const kHistoryEras = <TimelineEra>[
  TimelineEra(id: 'rashidun', titleEn: 'Rashidun Caliphate', titleAr: 'الخلافة الراشدة'),
  TimelineEra(id: 'umayyad', titleEn: 'Umayyad Era', titleAr: 'العصر الأموي'),
  TimelineEra(id: 'abbasid', titleEn: 'Abbasid Era', titleAr: 'العصر العباسي'),
  TimelineEra(id: 'andalus', titleEn: 'Al-Andalus', titleAr: 'الأندلس'),
  TimelineEra(id: 'ottoman', titleEn: 'Ottoman Era', titleAr: 'العصر العثماني'),
  TimelineEra(id: 'modern', titleEn: 'Modern Era', titleAr: 'العصر الحديث'),
];

/// Milestones of Islamic civilization after the Prophet's ﷺ lifetime.
/// Dates are the commonly accepted scholarly ones.
const kHistoryEvents = <TimelineEvent>[
  TimelineEvent(
    id: 'ridda-wars-632',
    eraId: 'rashidun',
    sortYear: 632,
    yearLabelEn: '632–634 CE',
    yearLabelAr: '632–634م',
    titleEn: 'Abu Bakr and the Ridda Wars',
    titleAr: 'أبو بكر وحروب الردة',
    descriptionEn:
        'Abu Bakr al-Siddiq, the first caliph, holds the young '
        'community together when tribes across Arabia break away '
        'after the Prophet\'s ﷺ death, and orders the compilation of '
        'the Qur\'an into one volume after Yamama.',
    descriptionAr:
        'يحفظ أبو بكر الصديق، أول خليفة، وحدة الجماعة الناشئة حين تنفصل '
        'قبائل الجزيرة بعد وفاة النبي ﷺ، ويأمر بجمع القرآن في مصحف واحد '
        'بعد وقعة اليمامة.',
  ),
  TimelineEvent(
    id: 'conquests-634',
    eraId: 'rashidun',
    sortYear: 634,
    yearLabelEn: '634–644 CE',
    yearLabelAr: '634–644م',
    titleEn: 'Umar ibn al-Khattab & the Great Conquests',
    titleAr: 'عمر بن الخطاب والفتوحات الكبرى',
    descriptionEn:
        'Under Umar, Muslim armies take Syria, Egypt and Persia from '
        'the two great empires of the age, and Jerusalem is received '
        'by treaty. The Hijri calendar begins under his caliphate.',
    descriptionAr:
        'في عهد عمر تفتح الجيوش المسلمة الشام ومصر وفارس من أعظم '
        'إمبراطوريتين في العصر، ويُسلَّم بيت المقدس صلحًا. ويبدأ التقويم '
        'الهجري في خلافته.',
  ),
  TimelineEvent(
    id: 'uthman-mushaf-650',
    eraId: 'rashidun',
    sortYear: 650,
    yearLabelEn: 'c. 650 CE',
    yearLabelAr: 'نحو 650م',
    titleEn: 'Uthman Standardizes the Mushaf',
    titleAr: 'عثمان يوحّد المصحف',
    descriptionEn:
        'To prevent regional differences in recitation from hardening '
        'into disputes over the text, the third caliph Uthman '
        'produces a standardized written codex and sends copies to '
        'the garrison cities.',
    descriptionAr:
        'منعًا من تحوّل اختلاف القراءات الإقليمية إلى نزاع حول النص، '
        'يُنتج الخليفة الثالث عثمان مصحفًا موحّدًا مكتوبًا ويبعث نسخه '
        'إلى الأمصار.',
  ),
  TimelineEvent(
    id: 'umayyad-661',
    eraId: 'umayyad',
    sortYear: 661,
    yearLabelEn: '661 CE',
    yearLabelAr: '661م',
    titleEn: 'Muawiya Founds the Umayyad Caliphate',
    titleAr: 'معاوية يؤسس الخلافة الأموية',
    descriptionEn:
        'After the first fitna and the assassination of Ali, Muawiya '
        'ibn Abi Sufyan establishes the Umayyad caliphate with its '
        'capital in Damascus — turning the caliphate into a hereditary '
        'empire spanning three continents.',
    descriptionAr:
        'بعد الفتنة الأولى ومقتل علي، يؤسس معاوية بن أبي سفيان الخلافة '
        'الأموية وعاصمتها دمشق — محوّلًا الخلافة إلى إمبراطورية وراثية '
        'تمتد على ثلاث قارات.',
  ),
  TimelineEvent(
    id: 'andalus-711',
    eraId: 'andalus',
    sortYear: 711,
    yearLabelEn: '711 CE',
    yearLabelAr: '711م',
    titleEn: 'Tariq ibn Ziyad Crosses to Spain',
    titleAr: 'طارق بن زياد يعبر إلى الأندلس',
    descriptionEn:
        'Tariq ibn Ziyad\'s forces cross from North Africa into '
        'Iberia — the rock of Gibraltar still bears his name (Jabal '
        'Tariq). Within a few years most of the peninsula is under '
        'Muslim rule, beginning al-Andalus.',
    descriptionAr:
        'تعبر قوات طارق بن زياد من شمال إفريقيا إلى شبه جزيرة إيبيريا — '
        'وما زال جبل طارق يحمل اسمه — فيكون معظم شبه الجزيرة تحت الحكم '
        'الإسلامي خلال سنوات قليلة، ويبدأ تاريخ الأندلس.',
  ),
  TimelineEvent(
    id: 'abbasid-750',
    eraId: 'abbasid',
    sortYear: 750,
    yearLabelEn: '750 CE',
    yearLabelAr: '750م',
    titleEn: 'The Abbasid Revolution',
    titleAr: 'الثورة العباسية',
    descriptionEn:
        'The Abbasids overthrow the Umayyads and move the capital to '
        'Baghdad, founded in 762 as a round "City of Peace" — soon '
        'the largest city on earth and the heart of the Islamic '
        'golden age of science and translation.',
    descriptionAr:
        'يُسقط العباسيون الأمويين وينقلون العاصمة إلى بغداد المؤسسة سنة '
        '762 مدينة مدوَّرة «مدينة السلام» — لتصبح أكبر مدن الأرض وقلب '
        'العصر الذهبي الإسلامي في العلم والترجمة.',
  ),
  TimelineEvent(
    id: 'cordoba-929',
    eraId: 'andalus',
    sortYear: 929,
    yearLabelEn: '929 CE',
    yearLabelAr: '929م',
    titleEn: 'Caliphate of Cordoba',
    titleAr: 'خلافة قرطبة',
    descriptionEn:
        'Abd al-Rahman III proclaims the Caliphate of Cordoba. Its '
        'capital\'s library holds some 400,000 volumes and its '
        'stewards vaccinate against smallpox-era disease knowledge '
        'flows north into Europe.',
    descriptionAr:
        'يعلن عبد الرحمن الثالث خلافة قرطبة. وتحمل مكتبة عاصمتها نحو '
        '400,000 مجلد، وتنتقل منها المعارف الطبية وغيرها شمالًا إلى '
        'أوروبا.',
  ),
  TimelineEvent(
    id: 'crusades-1099',
    eraId: 'abbasid',
    sortYear: 1099,
    yearLabelEn: '1099 CE',
    yearLabelAr: '1099م',
    titleEn: 'Crusaders Take Jerusalem',
    titleAr: 'الصليبيون يستولون على القدس',
    descriptionEn:
        'The First Crusade captures Jerusalem after a five-week '
        'siege. It will take Salah al-Din (Saladin) to retake the '
        'city in 1187 — and to grant its people a notably merciful '
        'amnesty in return.',
    descriptionAr:
        'تستولي الحملة الصليبية الأولى على القدس بعد حصار دام خمسة '
        'أسابيع. وسيحتاج صلاح الدين لاستردادها سنة 1187م — وليمنح '
        'أهلها عفوًا رحيمًا مميزًا في المقابل.',
  ),
  TimelineEvent(
    id: 'mongols-1258',
    eraId: 'abbasid',
    sortYear: 1258,
    yearLabelEn: '1258 CE',
    yearLabelAr: '1258م',
    titleEn: 'Mongols Sack Baghdad',
    titleAr: 'المغول ينهبون بغداد',
    descriptionEn:
        'Hulagu\'s Mongol army destroys Baghdad and ends the Abbasid '
        'caliphate there. Libraries are thrown into the Tigris — '
        'yet within a generation the Mongols\' own Ilkhanate adopts '
        'Islam, and Cairo becomes the new center of learning.',
    descriptionAr:
        'يدمّر جيش هولاكو المغولي بغداد وينهي الخلافة العباسية هناك، '
        'وتُلقى المكتبات في دجلة — ومع ذلك فخلال جيل واحد تعتنق دولة '
        'الإلخانات المغولية نفسها الإسلام، وتصبح القاهرة مركز العلم '
        'الجديد.',
  ),
  TimelineEvent(
    id: 'granada-1492',
    eraId: 'andalus',
    sortYear: 1492,
    yearLabelEn: '1492 CE',
    yearLabelAr: '1492م',
    titleEn: 'Fall of Granada',
    titleAr: 'سقوط غرناطة',
    descriptionEn:
        'Granada, the last Muslim-ruled city in Iberia, surrenders '
        'to Ferdinand and Isabella — the same year Columbus sails '
        'west. Al-Andalus\'s eight centuries of Muslim civilization '
        'in Spain come to an end.',
    descriptionAr:
        'تستسلم غرناطة، آخر مدينة إسلامية الحكم في إيبيريا، لفرديناند '
        'وإيزابيلا — في العام نفسه الذي يبحر فيه كولومبوس غربًا. وينتهي '
        'ثمانية قرون من الحضارة الإسلامية في الأندلس.',
  ),
  TimelineEvent(
    id: 'ottoman-1299',
    eraId: 'ottoman',
    sortYear: 1299,
    yearLabelEn: '1299 CE',
    yearLabelAr: '1299م',
    titleEn: 'Osman Founds the Ottoman State',
    titleAr: 'عثمان يؤسس الدولة العثمانية',
    descriptionEn:
        'Osman I establishes a small frontier principality in '
        'northwestern Anatolia. His successors will take the '
        'Balkans, then Constantinople in 1453, ruling a '
        'three-continent empire for six centuries.',
    descriptionAr:
        'يؤسس عثمان الأول إمارة حدودية صغيرة في شمال غرب الأناضول. '
        'وسيأخذ خلفاؤه البلقان ثم القسطنطينية سنة 1453م، حاكمين '
        'إمبراطورية في ثلاث قارات ستة قرون.',
  ),
  TimelineEvent(
    id: 'constantinople-1453',
    eraId: 'ottoman',
    sortYear: 1453,
    yearLabelEn: '1453 CE',
    yearLabelAr: '1453م',
    titleEn: 'Fall of Constantinople',
    titleAr: 'سقوط القسطنطينية',
    descriptionEn:
        'Mehmed II, aged 21, captures Constantinople after a 53-day '
        'siege using the largest bombards yet cast. The Hagia '
        'Sophia becomes a mosque, and the city — renamed Istanbul — '
        'anchors Ottoman civilization for 450 years.',
    descriptionAr:
        'يستولي محمد الثاني، عن 21 عامًا، على القسطنطينية بعد حصار '
        'دام 53 يومًا باستخدام أكبر المدافع المصنوعة حتى ذلك الحين. '
        'وتصبح آيا صوفيا جامعًا، وتغدو المدينة — إسطنبول — مرساة '
        'الحضارة العثمانية 450 عامًا.',
  ),
  TimelineEvent(
    id: 'colonial-19c',
    eraId: 'modern',
    sortYear: 1830,
    yearLabelEn: '19th century',
    yearLabelAr: 'القرن التاسع عشر',
    titleEn: 'Colonial Era & the Nahda',
    titleAr: 'العصر الاستعماري والنهضة',
    descriptionEn:
        'As European empires colonize most Muslim lands, a revival '
        '(Nahda) spreads through Cairo, Beirut and Istanbul: new '
        'schools, newspapers and reformers such as al-Afghani, Abduh '
        'and Rida re-argue Islam\'s place in the modern world.',
    descriptionAr:
        'مع استعمار الإمبراطوريات الأوروبية لمعظم بلاد المسلمين، تنتشر '
        'نهضة عبر القاهرة وبيروت وإسطنبول: مدارس وصحف جديدة ومصلحون '
        'كالأفغاني وعبده ورضا يعيدون بحث مكانة الإسلام في العالم '
        'الحديث.',
  ),
  TimelineEvent(
    id: 'ottoman-end-1924',
    eraId: 'modern',
    sortYear: 1924,
    yearLabelEn: '1924 CE',
    yearLabelAr: '1924م',
    titleEn: 'End of the Ottoman Caliphate',
    titleAr: 'نهاية الخلافة العثمانية',
    descriptionEn:
        'The Turkish republic abolishes the caliphate in 1924, '
        'closing thirteen centuries of an institution that began '
        'with Abu Bakr in 632. The Muslim world enters the age of '
        'nation-states.',
    descriptionAr:
        'تلغي الجمهورية التركية الخلافة سنة 1924م، منهية ثلاثة عشر '
        'قرنًا من مؤسسة بدأت بأبي بكر سنة 632م. ويدخل العالم الإسلامي '
        'عصر الدول القومية.',
  ),
  TimelineEvent(
    id: 'king-fahd-complex-1984',
    eraId: 'modern',
    sortYear: 1984,
    yearLabelEn: '1984 CE',
    yearLabelAr: '1984م',
    titleEn: 'King Fahd Complex Prints Millions of Mushafs',
    titleAr: 'مجمع الملك فهد يطبع ملايين المصاحف',
    descriptionEn:
        'The King Fahd Glorious Qur\'an Printing Complex in Madinah '
        'begins mass-producing meticulously proofread mushafs — '
        'hundreds of millions distributed worldwide, making the '
        '604-page Madinah mushaf the global standard.',
    descriptionAr:
        'يبدأ مجمع الملك فهد لطباعة المصحف الشريف في المدينة الإنتاج '
        'الواسع لمصاحف مدققة بعناية — مئات الملايين وُزعت حول العالم، '
        'ليصبح مصحف المدينة ذو الـ604 صفحات هو المعيار العالمي.',
  ),
];
