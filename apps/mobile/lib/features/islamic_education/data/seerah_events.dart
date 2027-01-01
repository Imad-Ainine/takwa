import 'timeline_models.dart';

/// Eras of the Seerah timeline, in the order they should appear as
/// filter chips.
const kSeerahEras = <TimelineEra>[
  TimelineEra(id: 'early-life', titleEn: 'Early Life', titleAr: 'النشأة الأولى'),
  TimelineEra(id: 'makkah', titleEn: 'Makkan Period', titleAr: 'العهد المكي'),
  TimelineEra(id: 'madinah', titleEn: 'Madinah Period', titleAr: 'العهد المدني'),
];

/// The Seerah dataset — key events of Prophet Muhammad's ﷺ life in
/// chronological order. Dates follow the commonly accepted sirah
/// chronology; where scholars differ by a year, the majority view is
/// used.
const kSeerahEvents = <TimelineEvent>[
  TimelineEvent(
    id: 'birth-571',
    eraId: 'early-life',
    sortYear: 571,
    yearLabelEn: '571 CE',
    yearLabelAr: '571م',
    titleEn: 'Birth of Muhammad ﷺ',
    titleAr: 'مولد النبي ﷺ',
    descriptionEn:
        'Muhammad ﷺ is born in Makkah, in the Year of the Elephant — '
        'the year Abraha\'s army, come with elephants to destroy the '
        'Ka\'bah, was turned back.',
    descriptionAr:
        'وُلد محمد ﷺ في مكة في عام الفيل — وهو العام الذي ردّ الله فيه '
        'جيش أبرهة القادم بالفيلة لهدم الكعبة.',
  ),
  TimelineEvent(
    id: 'mother-death-577',
    eraId: 'early-life',
    sortYear: 577,
    yearLabelEn: 'c. 577 CE',
    yearLabelAr: 'نحو 577م',
    titleEn: 'Death of His Mother Amina',
    titleAr: 'وفاة أمه آمنة',
    descriptionEn:
        'Orphaned first of his father Abdullah (before birth), '
        'Muhammad ﷺ loses his mother Amina at about six years old on '
        'the return from Yathrib, and is raised by his grandfather '
        'Abd al-Muttalib.',
    descriptionAr:
        'يتيّم الأب قبل مولده، يفقد محمد ﷺ أمه آمنة وهو في نحو السادسة '
        'عند عودتها من يثرب، فيكفله جده عبد المطلب.',
  ),
  TimelineEvent(
    id: 'grandfather-578',
    eraId: 'early-life',
    sortYear: 578,
    yearLabelEn: 'c. 578 CE',
    yearLabelAr: 'نحو 578م',
    titleEn: 'Death of Abd al-Muttalib',
    titleAr: 'وفاة عبد المطلب',
    descriptionEn:
        'His grandfather Abd al-Muttalib dies when Muhammad ﷺ is about '
        'eight, entrusting him to his uncle Abu Talib, who raises him '
        'for the next four decades and becomes his staunchest defender.',
    descriptionAr:
        'يتوفى جده عبد المطلب ومحمد ﷺ في نحو الثامنة، فيوصي به لعمه أبي '
        'طالب الذي يربيه أربعة عقود ويكون أشد المدافعين عنه.',
  ),
  TimelineEvent(
    id: 'trade-syria-583',
    eraId: 'early-life',
    sortYear: 583,
    yearLabelEn: 'c. 583 CE',
    yearLabelAr: 'نحو 583م',
    titleEn: 'First Caravan to Syria',
    titleAr: 'أول رحلة تجارية إلى الشام',
    descriptionEn:
        'At about twelve, Muhammad ﷺ travels with Abu Talib\'s trade '
        'caravan to Syria, where the monk Bahira is reported to have '
        'recognized the signs of prophethood in the young traveler.',
    descriptionAr:
        'في نحو الثانية عشرة يسافر محمد ﷺ مع قافلة عمه أبي طالب التجارية '
        'إلى الشام، حيث يُروى أن الراهب بحيراء رأى فيه علامات النبوة.',
  ),
  TimelineEvent(
    id: 'honest-trader-595',
    eraId: 'early-life',
    sortYear: 595,
    yearLabelEn: 'c. 595 CE',
    yearLabelAr: 'نحو 595م',
    titleEn: 'Marriage to Khadijah',
    titleAr: 'الزواج من خديجة',
    descriptionEn:
        'Khadijah bint Khuwaylid, a respected merchant who has heard '
        'of his honesty (she called him al-Amin, the trustworthy), '
        'proposes marriage. He is 25, she is older and widowed twice; '
        'their marriage lasts 25 years until her death.',
    descriptionAr:
        'خديجة بنت خويلد، التاجرة المحترمة التي سمعت بأمانته (سمّته '
        'الأمين)، تعرض الزواج عليه. عمره 25 وعمرها أكبر منه وقد ترمّلت '
        'مرتين؛ ويستمر زواجهما 25 عامًا حتى وفاتها.',
  ),
  TimelineEvent(
    id: 'black-stone-605',
    eraId: 'early-life',
    sortYear: 605,
    yearLabelEn: 'c. 605 CE',
    yearLabelAr: 'نحو 605م',
    titleEn: 'Placing the Black Stone',
    titleAr: 'وضع الحجر الأسود',
    descriptionEn:
        'When Quraysh rebuild the Ka\'bah and dispute over who should '
        'place the Black Stone, Muhammad ﷺ proposes putting it on a '
        'cloth carried by all the chiefs together, then lifting it '
        'into place himself — ending the quarrel with wisdom.',
    descriptionAr:
        'عند إعادة بناء قريش للكعبة وتنازعهم على وضع الحجر الأسود، يقترح '
        'محمد ﷺ وضعه على ثوب تحمله جميع الأشراف معًا ثم رفعه بيده إلى '
        'موضعه — منهيا النزاع بحكمة.',
  ),
  TimelineEvent(
    id: 'first-revelation-610',
    eraId: 'makkah',
    sortYear: 610,
    yearLabelEn: '610 CE · 13 BH',
    yearLabelAr: '610م · 13 ق.هـ',
    titleEn: 'First Revelation in Cave Hira',
    titleAr: 'أول الوحي في غار حراء',
    descriptionEn:
        'At 40, while worshipping in Cave Hira, Muhammad ﷺ receives '
        'the first revelation: "Read, in the name of your Lord who '
        'created." Khadijah believes him immediately and becomes the '
        'first Muslim.',
    descriptionAr:
        'في الأربعين، وهو متعبد في غار حراء، يتلقى محمد ﷺ أول الوحي: '
        '«اقرأ باسم ربك الذي خلق». وتؤمن به خديجة فورًا فتكون أول من '
        'أسلم.',
  ),
  TimelineEvent(
    id: 'public-preaching-613',
    eraId: 'makkah',
    sortYear: 613,
    yearLabelEn: '613 CE',
    yearLabelAr: '613م',
    titleEn: 'Public Preaching Begins',
    titleAr: 'بدء الدعوة العلنية',
    descriptionEn:
        'After three years of quiet invitation, Muhammad ﷺ preaches '
        'publicly from Mount Safa. Persecution begins in earnest: '
        'followers are mocked, boycotted socially, and some tortured '
        '— Bilal ibn Rabah among them.',
    descriptionAr:
        'بعد ثلاث سنوات من الدعوة السرية، يدعو محمد ﷺ علنًا من على جبل '
        'الصفا. ويبدأ الاضطهاد بجدية: استهزاء بالدعاة ومقاطعة اجتماعية '
        'وتعذيب — وكان بلال بن رباح من المعذَّبين.',
  ),
  TimelineEvent(
    id: 'abyssinia-615',
    eraId: 'makkah',
    sortYear: 615,
    yearLabelEn: '615 CE',
    yearLabelAr: '615م',
    titleEn: 'Migration to Abyssinia',
    titleAr: 'الهجرة إلى الحبشة',
    descriptionEn:
        'To escape persecution, a first group of Muslims migrates to '
        'Christian Abyssinia. Its king, the Negus, refuses to hand '
        'them back to Quraysh after hearing Ja\'far recite from Surah '
        'Maryam.',
    descriptionAr:
        'هربًا من الاضطهاد، تهاجر مجموعة أولى من المسلمين إلى الحبشة '
        'النصرانية. ويرفض ملكها النجاشي تسليمهم لقريش بعد سماعه جعفرًا '
        'يتلو من سورة مريم.',
  ),
  TimelineEvent(
    id: 'boycott-616',
    eraId: 'makkah',
    sortYear: 616,
    yearLabelEn: '616–619 CE',
    yearLabelAr: '616–619م',
    titleEn: 'The Boycott of Banu Hashim',
    titleAr: 'حصار بني هاشم',
    descriptionEn:
        'Quraysh imposes a total boycott on Banu Hashim and Banu '
        'al-Muttalib: no trade, no marriage, no dealings. The siege '
        'in the ravine of Abu Talib lasts three years and ends only '
        'when the pact-document is found eaten by termites.',
    descriptionAr:
        'تفرض قريش مقاطعة شاملة على بني هاشم وبني المطلب: لا بيع ولا '
        'زواج ولا معاملات. ويستمر الحصار في شعب أبي طالب ثلاث سنوات ولا '
        'ينتهي إلا حين وُجدت صحيفة المقاطعة قد أكلتها الأرضة.',
  ),
  TimelineEvent(
    id: 'year-sorrow-619',
    eraId: 'makkah',
    sortYear: 619,
    yearLabelEn: '619 CE',
    yearLabelAr: '619م',
    titleEn: 'The Year of Sorrow',
    titleAr: 'عام الحزن',
    descriptionEn:
        'Within months, Muhammad ﷺ loses both Khadijah — his first '
        'believer and wife of 25 years — and Abu Talib, his uncle and '
        'lifelong protector. The Quraysh persecution intensifies with '
        'no tribal shield left.',
    descriptionAr:
        'في أشهر قليلة يفقد محمد ﷺ خديجة — أول مؤمنة به وزوجته 25 عامًا '
        '— وعمه أبا طالب حاميه مدى الحياة. ويشتد اضطهاد قريش بلا درع '
        'قبلية باقية.',
  ),
  TimelineEvent(
    id: 'taif-620',
    eraId: 'makkah',
    sortYear: 620,
    yearLabelEn: 'c. 620 CE',
    yearLabelAr: 'نحو 620م',
    titleEn: 'The Journey to Taif',
    titleAr: 'رحلة الطائف',
    descriptionEn:
        'Seeking a new hearing, Muhammad ﷺ travels to Taif and is '
        'stoned by its people, bleeding and rejected. On the return '
        'he declines the offer to crush the city, praying instead for '
        'its descendants to worship Allah alone.',
    descriptionAr:
        'يسافر محمد ﷺ إلى الطائف طلبًا لسمع جديد فيُرجَم ويُدمى ويُرد. '
        'وفي العودة يرفض عرض إهلاك المدينة، داعيًا بدلًا من ذلك لذريتها '
        'أن يعبدوا الله وحده.',
  ),
  TimelineEvent(
    id: 'aqaba-622',
    eraId: 'makkah',
    sortYear: 622,
    yearLabelEn: '622 CE',
    yearLabelAr: '622م',
    titleEn: 'Pledges of Aqaba',
    titleAr: 'بيعتا العقبة',
    descriptionEn:
        'During Hajj season, delegations from Yathrib pledge to '
        'protect and obey Muhammad ﷺ as they would their own families. '
        'Madinah becomes the promised refuge — and the Hijrah follows '
        'within months.',
    descriptionAr:
        'في موسم الحج، يبايع وفود من يثرب محمدًا ﷺ على نصرته وحمايته كما '
        'يحمون أهلهم. وتصبح المدينة الملجأ الموعود — وتتبع الهجرة خلال '
        'أشهر.',
  ),
  TimelineEvent(
    id: 'hijrah-622',
    eraId: 'madinah',
    sortYear: 622,
    yearLabelEn: '622 CE · 1 AH',
    yearLabelAr: '622م · 1هـ',
    titleEn: 'The Hijrah to Madinah',
    titleAr: 'الهجرة إلى المدينة',
    descriptionEn:
        'Leaving Makkah by night with Abu Bakr, Muhammad ﷺ migrates to '
        'Madinah — the event that opens Year 1 of the Islamic calendar. '
        'The first mosque (Quba) is founded on the way.',
    descriptionAr:
        'يخرج محمد ﷺ ليلًا من مكة مع أبي بكر مهاجرًا إلى المدينة — وهو '
        'الحدث الذي يفتتح السنة الأولى من التقويم الإسلامي. ويؤسَّس أول '
        'مسجد (قباء) في الطريق.',
  ),
  TimelineEvent(
    id: 'constitution-madinah-622',
    eraId: 'madinah',
    sortYear: 622,
    yearLabelEn: '622 CE · 1 AH',
    yearLabelAr: '622م · 1هـ',
    titleEn: 'Charter of Madinah',
    titleAr: 'صحيفة المدينة',
    descriptionEn:
        'Muhammad ﷺ drafts a written constitution uniting the '
        'Muhajirun, Ansar and Jewish tribes of Madinah into one '
        'community with mutual rights — among the earliest written '
        'civic charters in history.',
    descriptionAr:
        'يضع محمد ﷺ دستورًا مكتوبًا يوحّد المهاجرين والأنصار وقبائل '
        'اليهود في المدينة أمة واحدة ذات حقوق متبادلة — من أقدم المواثيق '
        'المدنية المكتوبة في التاريخ.',
  ),
  TimelineEvent(
    id: 'badr-624',
    eraId: 'madinah',
    sortYear: 624,
    yearLabelEn: '624 CE · 2 AH',
    yearLabelAr: '624م · 2هـ',
    titleEn: 'Battle of Badr',
    titleAr: 'غزوة بدر',
    descriptionEn:
        'Outnumbered roughly three to one (313 against about 1,000), '
        'the Muslims win decisively at Badr during Ramadan. The '
        'Qur\'an frames it as divine help: "You did not kill them; '
        'Allah killed them."',
    descriptionAr:
        'بعدد ينقصهم نحو ثلاثة أضعاف (313 مقابل نحو 1000) ينتصر المسلمون '
        'في بدر في رمضان انتصارًا حاسمًا. ويعرض القرآن ذلك نصرًا من '
        'الله: ﴿وما رميت إذ رميت ولكن الله رمى﴾.',
  ),
  TimelineEvent(
    id: 'uhud-625',
    eraId: 'madinah',
    sortYear: 625,
    yearLabelEn: '625 CE · 3 AH',
    yearLabelAr: '625م · 3هـ',
    titleEn: 'Battle of Uhud',
    titleAr: 'غزوة أحد',
    descriptionEn:
        'At Uhud the tide turns when archers leave their post for '
        'spoils. Muhammad ﷺ is wounded and seventy companions are '
        'martyred, including Hamza. The Qur\'an teaches the lesson '
        'without softening it.',
    descriptionAr:
        'في أحد ينقلب سير المعركة حين ترك الرماة مواقعهم للغنائم. ويُجرح '
        'محمد ﷺ ويستشهد سبعون صحابيًا بينهم حمزة. ويعلّم القرآن الدرس '
        'دون تخفيف.',
  ),
  TimelineEvent(
    id: 'trench-627',
    eraId: 'madinah',
    sortYear: 627,
    yearLabelEn: '627 CE · 5 AH',
    yearLabelAr: '627م · 5هـ',
    titleEn: 'Battle of the Trench',
    titleAr: 'غزوة الخندق',
    descriptionEn:
        'Facing a confederate army of 10,000, the Muslims dig a '
        'defensive trench around Madinah on Salman the Persian\'s '
        'advice. The siege lifts when the allies fall to discord and '
        'storm — "and Allah repelled those who disbelieved."',
    descriptionAr:
        'أمام جيش الأحزاب البالغ 10,000 يحفر المسلمون خندقًا دفاعيًا حول '
        'المدينة بمشورة سلمان الفارسي. وينتهي الحصار باختلاف الحلفاء '
        'وهبوب الريح — ﴿ورد الله الذين كفروا بغيظهم﴾.',
  ),
  TimelineEvent(
    id: 'hudaybiyyah-628',
    eraId: 'madinah',
    sortYear: 628,
    yearLabelEn: '628 CE · 6 AH',
    yearLabelAr: '628م · 6هـ',
    titleEn: 'Treaty of Hudaybiyyah',
    titleAr: 'صلح الحديبية',
    descriptionEn:
        'Blocked from Makkah on the way to\'Umrah, Muhammad ﷺ agrees '
        'to terms that look humiliating — returning pilgrims, delaying '
        'a year — but the Qur\'an calls it "a clear victory", because '
        'it opens the road home.',
    descriptionAr:
        'يُمنع محمد ﷺ من مكة في طريق العمرة فيقبل شروطًا تبدو مذلّة — '
        'رد المعتمرين وتأجيل سنة — لكن القرآن يسميها «فتحًا مبينًا» '
        'لأنها فتحت طريق العودة.',
  ),
  TimelineEvent(
    id: 'conquest-makkah-630',
    eraId: 'madinah',
    sortYear: 630,
    yearLabelEn: '630 CE · 8 AH',
    yearLabelAr: '630م · 8هـ',
    titleEn: 'Conquest of Makkah',
    titleAr: 'فتح مكة',
    descriptionEn:
        'With 10,000 men Muhammad ﷺ enters Makkah and declares a '
        'general amnesty: "No blame shall rest upon you today." '
        'The idols in the Ka\'bah are removed and it is restored to '
        'the worship of Allah alone.',
    descriptionAr:
        'بـ10,000 رجل يدخل محمد ﷺ مكة ويعلن عفوًا عامًا: «لا تثريب '
        'عليكم اليوم». وتُزال الأصنام من الكعبة وتُعاد لعبادة الله وحده.',
  ),
  TimelineEvent(
    id: 'farewell-sermon-632',
    eraId: 'madinah',
    sortYear: 632,
    yearLabelEn: '632 CE · 10 AH',
    yearLabelAr: '632م · 10هـ',
    titleEn: 'The Farewell Sermon',
    titleAr: 'خطبة الوداع',
    descriptionEn:
        'On the Farewell Pilgrimage at Arafat, Muhammad ﷺ lays down '
        'the foundations: the sanctity of life and wealth, the rights '
        'of women, the abolition of usury and blood-revenge — and '
        'leaves the Qur\'an and his Sunnah as the guide.',
    descriptionAr:
        'في حجة الوداع بعرفة، يضع محمد ﷺ الأسس: حرمة الدم والمال، وحقوق '
        'المرأة، وإبطال الربا والثأر — ويترك القرآن وسنته دليلًا.',
  ),
  TimelineEvent(
    id: 'passing-632',
    eraId: 'madinah',
    sortYear: 632,
    yearLabelEn: '632 CE · 11 AH',
    yearLabelAr: '632م · 11هـ',
    titleEn: 'Death of the Prophet ﷺ',
    titleAr: 'وفاة النبي ﷺ',
    descriptionEn:
        'After a short illness in Madinah, Muhammad ﷺ dies in Aisha\'s '
        'room, aged 63. Abu Bakr steadies the shaken community with '
        'the words: "Whoever worshipped Muhammad — Muhammad has died. '
        'Whoever worshipped Allah — Allah is Ever-Living."',
    descriptionAr:
        'بعد مرض قصير في المدينة، يتوفى محمد ﷺ في حجرة عائشة عن 63 عامًا. '
        'ويثبّت أبو بكر الجماعة المضطربة بقوله: «من كان يعبد محمدًا فإن '
        'محمدًا قد مات، ومن كان يعبد الله فإن الله حي لا يموت».',
  ),
];
