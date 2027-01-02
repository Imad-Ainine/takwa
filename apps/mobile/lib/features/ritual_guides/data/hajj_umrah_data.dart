import 'guide_models.dart';

/// Hajj & Umrah walkthrough content.
///
/// The Hajj flow follows Hajj at-Tamattu' (Umrah first, then Hajj in
/// the same journey) — the most common arrangement — with notes where
/// Qiran/Ifraad differ. Rites are presented in performance order:
/// Ihram at the Miqat, Makkah arrival rites, the days of Mina/Arafah/
/// Muzdalifah, the Day of Nahr, and the Tashreeq days.
const kUmrahGuide = Guide(
  id: 'umrah',
  titleEn: 'Umrah',
  titleAr: 'العمرة',
  subtitleEn: 'Ihram, Tawaf, Sa\u2019i and release \u2014 the lesser pilgrimage, step by step',
  subtitleAr: 'الإحرام والطواف والسعي والتحلل \u2014 العمرة الصغرى خطوة بخطوة',
  assetId: 'kaaba',
  steps: [
    GuideStep(
      id: 'umrah-ihram',
      titleEn: 'Intention and Ihram at the Miqat',
      titleAr: 'النية والإحرام عند الميقات',
      descriptionEn:
          'Before reaching the Miqat you cannot cross without Ihram. Bathe (ghusl), wear the Ihram garments for men (two white cloths; women wear modest dress with face and hands uncovered), pray two rak\u2019ahs, then make the intention for Umrah and begin the Talbiyah aloud.',
      descriptionAr:
          'قبل الوصول إلى الميقات لا يجوز تجاوزه دون إحرام. اغتسل، والبس ثياب الإحرام للرجال (إزار ورداء أبيضين، وللمرأة لباس محتشم دون غطاء للوجه والكفين)، وصلِّ ركعتين، ثم انوِ العمرة وابدأ التلبية جهرًا.',
      duaArabic:
          'لَبَّيْكَ اللَّهُمَّ لَبَّيْكَ، لَبَّيْكَ لَا شَرِيكَ لَكَ لَبَّيْكَ، إِنَّ الْحَمْدَ وَالنِّعْمَةَ لَكَ وَالْمُلْكَ، لَا شَرِيكَ لَكَ',
      duaTransliteration:
          'Labbayka Allahumma labbayk, labbayka la sharika laka labbayk, innal-hamda wan-ni\u2019mata laka wal-mulk, la sharika lak',
      duaTranslationEn:
          'Here I am, O Allah, here I am. Here I am \u2014 You have no partner, here I am. Indeed all praise, grace and sovereignty are Yours; You have no partner.',
      duaTranslationAr:
          'ها أنا ذا يا الله، ها أنا ذا. ها أنا ذا \u2014 لا شريك لك، ها أنا ذا. إن الحمد والنعمة والملك لك، لا شريك لك.',
      tipEn:
          'While in Ihram avoid scented products, cutting hair or nails, hunting, arguing, and marital relations until you exit Ihram.',
      tipAr:
          'وأنت محرم تجنّب العطور وقصّ الشعر والأظافر والصيد والجدال والجماع حتى تتحلل من إحرامك.',
      assetId: 'kaaba',
    ),
    GuideStep(
      id: 'umrah-tawaf',
      titleEn: 'Tawaf around the Kaaba',
      titleAr: 'الطواف حول الكعبة',
      descriptionEn:
          'Enter Masjid al-Haram calmly, right foot first, and begin Tawaf from the Black Stone corner, keeping the Kaaba on your left. Complete seven circuits counterclockwise, moving briskly (ramal) in the first three if you are able. Send prayers on the Prophet \ufdfa and make du\u2019a throughout; between the Yamani corner and the Black Stone recite the du\u2019a below.',
      descriptionAr:
          'ادخل المسجد الحرام بسكينة مقدّمًا رجلك اليمنى، وابدأ الطواف من ركن الحجر الأسود جاعلًا الكعبة عن يسارك. أكمل سبعة أشواط عكس عقارب الساعة، مسرعًا (رملًا) في الأشواط الثلاثة الأولى إن قدرت. صلِّ على النبي ﷺ وادعُ طوال طوافك، وبين الركن اليماني والحجر الأسود قل الدعاء التالي.',
      duaArabic:
          'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ',
      duaTransliteration:
          'Rabbana atina fid-dunya hasanah, wa fil-akhirati hasanah, wa qina \u2019adhab an-nar',
      duaTranslationEn:
          'Our Lord, give us good in this world and good in the Hereafter, and shield us from the punishment of the Fire.',
      duaTranslationAr:
          'ربنا آتنا في الدنيا حسنة وفي الآخرة حسنة وقنا عذاب النار.',
      tipEn:
          'Do not push through the crowds to kiss the Black Stone; pointing to it with "Allahu Akbar" from a distance is enough.',
      tipAr:
          'لا تزاحم لتقبيل الحجر الأسود؛ وتكفي الإشارة إليه بقول «الله أكبر» من بعيد.',
      assetId: 'kaaba',
    ),
    GuideStep(
      id: 'umrah-pray-zamzam',
      titleEn: 'Two Rak\u2019ahs and Zamzam Water',
      titleAr: 'ركعتا الطواف وماء زمزم',
      descriptionEn:
          'After Tawaf pray two rak\u2019ahs behind Maqam Ibrahim if space allows, otherwise anywhere in the mosque. Then drink Zamzam water facing the Qiblah, making du\u2019a \u2014 Zamzam is blessed water, drunk for whatever sincere intention you hold.',
      descriptionAr:
          'بعد الطواف صلِّ ركعتين خلف مقام إبراهيم إن تيسّر، وإلا ففي أي موضع من المسجد. ثم اشرب ماء زمزم مستقبلًا القبلة وادعُ الله \u2014 فماء زمزم ماء مبارك يُشرب لأي نية صادقة.',
      assetId: 'water-glass',
    ),
    GuideStep(
      id: 'umrah-sai',
      titleEn: 'Sa\u2019i between Safa and Marwah',
      titleAr: 'السعي بين الصفا والمروة',
      descriptionEn:
          'Go up Mount Safa facing the Kaaba: declare Allah\u2019s greatness, send prayers on the Prophet \ufdfa, and make du\u2019a. Then walk to Marwah \u2014 walking briskly between the two green markers for men. One length is Safa to Marwah; complete seven lengths, ending at Marwah. Remember Hajar\u2019s search for water as you walk.',
      descriptionAr:
          'اصعد جبل الصفا مستقبلًا الكعبة: كبّر وصلِّ على النبي ﷺ وادعُ الله. ثم امشِ إلى المروة \u2014 مسرعًا بين العلامتين الخضراوين للرجال. الشوط الواحد من الصفا إلى المروة؛ أكمل سبعة أشواط تنتهي عند المروة. وتذكّر سعي هاجر بحثًا عن الماء وأنت تمشي.',
      duaArabic:
          'اللَّهُ أَكْبَرُ، اللَّهُ أَكْبَرُ، اللَّهُ أَكْبَرُ، وَلِلَّهِ الْحَمْدُ',
      duaTransliteration: 'Allahu Akbar, Allahu Akbar, Allahu Akbar, wa lillahil-hamd',
      duaTranslationEn: 'Allah is the Greatest, Allah is the Greatest, Allah is the Greatest, and to Allah belongs all praise.',
      duaTranslationAr: 'الله أكبر، الله أكبر، الله أكبر، ولله الحمد.',
      tipEn:
          'There is no fixed set of words for Sa\u2019i beyond du\u2019a and remembrance \u2014 fill the walk with whatever du\u2019a you love.',
      tipAr:
          'لا توجد أذكار محددة للسعي غير الدعاء والذكر \u2014 املأ مشيك بما تحب من الأدعية.',
    ),
    GuideStep(
      id: 'umrah-release',
      titleEn: 'Haircut and Release from Ihram',
      titleAr: 'الحلق أو التقصير والتحلل',
      descriptionEn:
          'Complete Umrah by shaving the head or trimming the hair across it (women trim a fingertip-length from the ends of their hair). You are now released from Ihram: normal clothes, scent, and cut hair/nails are permitted again. May Allah accept your Umrah.',
      descriptionAr:
          'أكمل عمرتك بحلق الرأس أو تقصير الشعر من كل الرأس (وللمرأة تقصير أطراف شعرها بقدر أنملة). وقد تحللت من إحرامك: يجوز لك لبس الثياب العادية والتطيّب وقصّ الشعر والأظافر. تقبّل الله عمرتك.',
      tipEn:
          'Shaving is better for men; trimming suffices. Either completes the rite fully.',
      tipAr: 'الحلق أفضل للرجال؛ والتقصير يجزئ. وكلاهما يُتمّ النسك.',
    ),
  ],
);

const kHajjGuide = Guide(
  id: 'hajj',
  titleEn: 'Hajj',
  titleAr: 'الحج',
  subtitleEn: 'The five days of Hajj at-Tamattu\u2019 \u2014 from Ihram to Tawaf al-Wada',
  subtitleAr: 'أيام الحج الخمسة في حج التمتع \u2014 من الإحرام إلى طواف الوداع',
  assetId: 'kaaba',
  steps: [
    GuideStep(
      id: 'hajj-prepare',
      titleEn: 'Prepare: Rights Settled, Intention Pure',
      titleAr: 'الاستعداد: حقوق مؤداة ونية خالصة',
      descriptionEn:
          'Before travel: repent sincerely, settle debts and trusts, restore wronged rights, write a will, leave provisions for family, and choose righteous traveling companions. Hajj is a journey to Allah \u2014 a Hajj accepted by Him has no reward short of Paradise.',
      descriptionAr:
          'قبل السفر: تُب توبة صادقة، واقضِ الديون والأمانات، ورُدّ الحقوق إلى أهلها، واكتب وصيتك، واترك نفقة لأهلك، واختر رفقاء صالحين. فالحج رحلة إلى الله \u2014 وليس للحج المبرور جزاء إلا الجنة.',
      tipEn:
          'Learn the rites before you go; several common mistakes (delaying Wuquf, leaving Arafah early) can invalidate Hajj.',
      tipAr:
          'تعلّم المناسك قبل سفرك؛ فأخطاء شائعة كتأخير الوقوف أو مغادرة عرفات مبكرًا قد تبطل الحج.',
    ),
    GuideStep(
      id: 'hajj-ihram',
      titleEn: 'Ihram at the Miqat for Umrah',
      titleAr: 'الإحرام من الميقات للعمرة',
      descriptionEn:
          'In Hajj at-Tamattu\u2019 you first perform Umrah. At the Miqat (by air, this is announced as you approach Jeddah): bathe, dress in Ihram, pray two rak\u2019ahs, intend Umrah, and raise the Talbiyah frequently until you begin Tawaf.',
      descriptionAr:
          'في حج التمتع تؤدي العمرة أولًا. وعند الميقات (في الطائرة يُعلن عنه عند الاقتراب من جدة): اغتسل، والبس إحرامك، وصلِّ ركعتين، وانوِ العمرة، وأكثر من التلبية حتى تبدأ الطواف.',
      duaArabic:
          'لَبَّيْكَ اللَّهُمَّ لَبَّيْكَ، لَبَّيْكَ لَا شَرِيكَ لَكَ لَبَّيْكَ، إِنَّ الْحَمْدَ وَالنِّعْمَةَ لَكَ وَالْمُلْكَ، لَا شَرِيكَ لَكَ',
      duaTransliteration:
          'Labbayka Allahumma labbayk, labbayka la sharika laka labbayk, innal-hamda wan-ni\u2019mata laka wal-mulk, la sharika lak',
      duaTranslationEn:
          'Here I am, O Allah, here I am. Here I am \u2014 You have no partner, here I am. Indeed all praise, grace and sovereignty are Yours; You have no partner.',
      duaTranslationAr:
          'ها أنا ذا يا الله، ها أنا ذا. ها أنا ذا \u2014 لا شريك لك، ها أنا ذا. إن الحمد والنعمة والملك لك، لا شريك لك.',
      assetId: 'kaaba',
    ),
    GuideStep(
      id: 'hajj-makkah-rites',
      titleEn: 'Tawaf, Prayer, Zamzam and Sa\u2019i in Makkah',
      titleAr: 'الطواف والصلاة وزمزم والسعي في مكة',
      descriptionEn:
          'In Makkah perform Tawaf (7 circuits), pray two rak\u2019ahs, drink Zamzam, then Sa\u2019i between Safa and Marwah (7 lengths). Shave or trim to exit the Umrah Ihram \u2014 you are now in normal clothing, free until the 8th of Dhul-Hijjah. Each Sa\u2019i length begins with facing the Kaaba at Safa/Marwah, glorifying Allah and making du\u2019a.',
      descriptionAr:
          'في مكة طُف سبعة أشواط، وصلِّ ركعتين، واشرب زمزم، ثم اسعَ بين الصفا والمروة سبعة أشواط. واحلق أو قصّر لتتحلل من إحرام العمرة \u2014 وتعود إلى ثيابك العادية حتى اليوم الثامن من ذي الحجة. ويبدأ كل شوط بالتكبير والدعاء عند الصفا والمروة مستقبلًا الكعبة.',
      tipEn:
          'Rest well in these days \u2014 the days ahead are long. Manage fluids and shade carefully in the heat.',
      tipAr: 'خذ قسطًا من الراحة في هذه الأيام \u2014 فالأيام القادمة طويلة. وانتهج السوائل والظل في الحر.',
      assetId: 'kaaba',
    ),
    GuideStep(
      id: 'hajj-tarwiyah',
      titleEn: '8 Dhul-Hijjah \u2014 Day of Tarwiyah at Mina',
      titleAr: '٨ ذي الحجة \u2014 يوم التروية في منى',
      descriptionEn:
          'On the morning of the 8th, bathe and enter Ihram for Hajj from your lodging in Makkah, intending Hajj and raising the Talbiyah. Proceed to Mina and pray Dhuhr, \u2019Asr, Maghrib, \u2019Isha and Fajr there, shortening four-rak\u2019ah prayers to two as a traveler. Spend the day and night in remembrance.',
      descriptionAr:
          'في صباح اليوم الثامن اغتسل وأحرم بالحج من مكان نزولك في مكة ناويًا الحج وملبيًا. ثم توجّه إلى منى وصلِّ فيها الظهر والعصر والمغرب والعشاء والفجر، مقصرًا الصلوات الرباعية ركعتين كمسافر. واقضِ يومك وليلتك في الذكر.',
      tipEn:
          'Keep your camp location noted (photo/name) \u2014 Mina\u2019s tent city is easy to get lost in; carry your ID and a charged phone.',
      tipAr:
          'دوّن موقع مخيمك (صورة/اسم) \u2014 فمدينة خيام منى سهلة التوهان؛ واحمل هويتك وهاتفًا مشحونًا.',
    ),
    GuideStep(
      id: 'hajj-arafah',
      titleEn: '9 Dhul-Hijjah \u2014 The Day of Arafah (Wuquf)',
      titleAr: '٩ ذي الحجة \u2014 يوم عرفة (الوقوف)',
      descriptionEn:
          'After sunrise on the 9th, travel to Arafah. From noon until sunset: combine Dhuhr and \u2019Asr (jam\u2019) at their time, then stand in Wuquf \u2014 remaining present anywhere within Arafah\u2019s boundaries (the valley of Uranah is outside). Pour out your heart in du\u2019a; this standing is the heart of Hajj \u2014 whoever misses it has missed Hajj. Do not leave before sunset.',
      descriptionAr:
          'بعد شروق الشمس في اليوم التاسع توجّه إلى عرفة. ومن الزوال إلى الغروب: اجمع الظهر والعصر (جمعًا) في وقتهما، ثم قف في الوقوف \u2014 البقاء حاضرًا في أي موضع داخل حدود عرفة (ووادي عُرنة خارجها). وأكثر الدعاء من قلبك؛ فالوقوف هو قلب الحج \u2014 من فاته فقد فاته الحج. ولا تغادر قبل الغروب.',
      duaArabic:
          'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ، وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ',
      duaTransliteration:
          'La ilaha illallah wahdahu la sharika lah, lahul-mulku wa lahul-hamdu, wa huwa \u2019ala kulli shay\u2019in qadir',
      duaTranslationEn:
          'There is no god but Allah alone, without partner. His is the sovereignty and praise, and He has power over all things.',
      duaTranslationAr:
          'لا إله إلا الله وحده لا شريك له، له الملك وله الحمد، وهو على كل شيء قدير.',
      tipEn:
          'The Prophet \ufdfa said the best du\u2019a is the du\u2019a of the Day of Arafah \u2014 prepare your list of needs before you arrive.',
      tipAr:
          'قال النبي ﷺ: خير الدعاء دعاء يوم عرفة \u2014 فجهّز قائمة حاجاتك قبل الوصول.',
      assetId: 'arafat',
    ),
    GuideStep(
      id: 'hajj-muzdalifah',
      titleEn: 'Night at Muzdalifah and the Pebbles',
      titleAr: 'المبيت بمزدلفة وجمع الحصى',
      descriptionEn:
          'After sunset leave Arafah calmly for Muzdalifah (do not race or push). Pray Maghrib and \u2019Isha combined at \u2019Isha\u2019s time. Spend the night there \u2014 the weak may leave after midnight \u2014 and collect the small pebbles for the coming days\u2019 Rami (about 7 per day, pebble-sized). Pray Fajr at its first time, then stand in du\u2019a at Mash\u2019ar al-Haram facing the Qiblah before departing as the sun rises.',
      descriptionAr:
          'بعد الغروب غادر عرفة بهدوء إلى مزدلفة (دون مزاحمة). وصلِّ المغرب والعشاء جمعًا في وقت العشاء. وبِتْ فيها \u2014 وللضعفاء الانصراف بعد منتصف الليل \u2014 واجمع الحصى الصغير لرمي الجمرات في الأيام القادمة (نحو سبع لكل يوم بحجم الحصى). وصلِّ الفجر في أول وقته، وقف عند المشعر الحرام داعيًا مستقبلًا القبلة قبل الانصراف مع طلوع الشمس.',
      tipEn:
          'Muzdalifah is open ground \u2014 sleep where you stop, keep valuables on you, and agree a meeting point with your group.',
      tipAr:
          'مزدلفة فضاء مفتوح \u2014 نَمْ حيث توقفت، واحتفظ بممتلكاتك، واتفق مع مجموعتك على نقطة لقاء.',
    ),
    GuideStep(
      id: 'hajj-nahr',
      titleEn: '10 Dhul-Hijjah \u2014 Rami, Sacrifice, Shaving, Tawaf al-Ifadah',
      titleAr: '١٠ ذي الحجة \u2014 الرمي والنحر والحلق وطواف الإفاضة',
      descriptionEn:
          'On Eid morning, having reached Mina, stone Jamrat al-Aqabah with 7 pebbles, each with "Allahu Akbar". Offer the sacrifice (appoint an agent if needed), then shave or trim \u2014 this is the first release from Ihram (everything becomes lawful except marital relations). Then go to Makkah for Tawaf al-Ifadah (7 circuits) and pray two rak\u2019ahs; in Tamattu\u2019 you also perform Sa\u2019i. After delivering the sacrifice and Tawaf, you are fully released.',
      descriptionAr:
          'في صباح يوم العيد، بعد الوصول إلى منى، ارمِ جمرة العقبة بسبع حصيات مع كل واحدة «الله أكبر». وقّدّم الهدي (أو وكّل من يذبح عنك)، ثم احلق أو قصّر \u2014 وهو التحلل الأول (يحل كل شيء إلا الجماع). ثم توجّه إلى مكة لطواف الإفاضة (٧ أشواط) وصلِّ ركعتين؛ وفي التمتع تسعى أيضًا. وبعد الهدي والطواف تكون تحللت التحلل الكامل.',
      duaArabic: 'بِسْمِ اللَّهِ وَاللَّهُ أَكْبَرُ',
      duaTransliteration: 'Bismillahi wallahu Akbar',
      duaTranslationEn: 'In the name of Allah, and Allah is the Greatest.',
      duaTranslationAr: 'بسم الله والله أكبر.',
      tipEn:
          'Follow the official Rami timing guidance for your camp \u2014 avoiding peak crowding is both safer and valid.',
      tipAr: 'اتبع توجيهات حملتك الرسمية لأوقات الرمي \u2014 فتجنب ذروة الزحام أسلم وجائز.',
      assetId: 'kaaba',
    ),
    GuideStep(
      id: 'hajj-tashreeq',
      titleEn: 'Days of Tashreeq (11\u201313) \u2014 Rami and Staying in Mina',
      titleAr: 'أيام التشريق (١١\u201313) \u2014 رمي الجمرات والمبيت بمنى',
      descriptionEn:
          'Spend the nights of the 11th, 12th (and 13th if you stay) in Mina. Each afternoon after zawal, stone the three Jamrat \u2014 the small, middle, then al-Aqabah \u2014 with 7 pebbles each, standing to make du\u2019a after the first two. Leaving Mina on the 12th before sunset is permitted; staying to the 13th is better. Eat, drink and remember Allah abundantly.',
      descriptionAr:
          'بِتْ ليالي الحادي عشر والثاني عشر (والثالث عشر إن بقيت) في منى. وكل ظهرٍ بعد الزوال ارمِ الجمرات الثلاث \u2014 الصغرى ثم الوسطى ثم العقبة \u2014 بسبع حصيات لكل منها، واقفًا للدعاء بعد الأولى والثانية. ويجوز الخروج من منى في الثاني عشر قبل الغروب، والبقاء للثالث عشر أفضل. وكُل واشرب واذكر الله كثيرًا.',
      tipEn:
          'Rami before zawal does not count for that day. Drink water often and move in your group\u2019s timing window.',
      tipAr: 'الرمي قبل الزوال لا يُجزئ عن ذلك اليوم. واشرب الماء كثيرًا وامتثل توقيت مجموعتك.',
    ),
    GuideStep(
      id: 'hajj-wada',
      titleEn: 'Tawaf al-Wada \u2014 The Farewell',
      titleAr: 'طواف الوداع',
      descriptionEn:
          'Before leaving Makkah (or Mina on your way out), perform Tawaf al-Wada \u2014 seven farewell circuits \u2014 as the last act in the Sacred Mosque, after which you do not linger for other prayers. Women in menstruation are excused from this Tawaf. Then set out for home with a heart full of gratitude, resolved to keep the Hajj\u2019s lessons.',
      descriptionAr:
          'قبل مغادرة مكة (أو منى في طريق الخروج) طُف طواف الوداع \u2014 سبعة أشواط \u2014 آخر عهدك بالمسجد الحرام، ولا تمكث بعده لصلاة أخرى. وللمرأة الحائض عذر في تركه. ثم انطلق إلى وطنك بقلب ممتلئ بالشكر وعزم على حفظ دروس الحج.',
      tipEn:
          'Plan your departure so the farewell Tawaf is genuinely last \u2014 pray your final prayers in the mosque before it, not after.',
      tipAr: 'رتّب مغادرتك ليكون طواف الوداع آخر أعمالك فعلًا \u2014 صلِّ صلواتك الأخيرة في المسجد قبله لا بعده.',
      assetId: 'kaaba',
    ),
  ],
);
