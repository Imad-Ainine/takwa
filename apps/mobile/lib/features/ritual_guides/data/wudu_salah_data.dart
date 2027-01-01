import 'guide_models.dart';

/// The adult Wudu & Salah walkthroughs: the ablution in its proper
/// order (obligatory acts marked) and one complete prayer from the
/// opening Takbir to the Taslim, with the recitations of each
/// position. Complements the kids' Namaz teaching in
/// parenting_children with the full adult reference.
const kWuduGuide = Guide(
  id: 'wudu',
  titleEn: 'Wudu (Ablution)',
  titleAr: 'الوضوء',
  subtitleEn: 'Purify yourself for prayer \u2014 in order, three times each',
  subtitleAr: 'تطهّر للصلاة \u2014 مرتبة، وثلاث مرات لكل عضو',
  assetId: 'wudu',
  steps: [
    GuideStep(
      id: 'wudu-intention',
      titleEn: 'Intention and Bismillah',
      titleAr: 'النية والبسملة',
      descriptionEn:
          'Purify your intention in your heart \u2014 wudu is an act of worship done for Allah, to remove ritual impurity and permit prayer. Then say Bismillah: "In the name of Allah." Place your vessel/container to your right and face the Qiblah if easy.',
      descriptionAr:
          'أخلص نيتك في قلبك \u2014 فالوضوء عبادة لله تُزيل الحدث وتُبيح الصلاة. ثم قل «بسم الله». وضع إناءك عن يمينك واستقبل القبلة إن تيسّر.',
      tipEn:
          'The intention is in the heart; saying it aloud is not required.',
      tipAr: 'النية محلها القلب؛ ولا يلزم التلفظ بها.',
    ),
    GuideStep(
      id: 'wudu-hands',
      titleEn: 'Wash Both Hands \u00d73',
      titleAr: 'غسل اليدين ثلاثًا',
      descriptionEn:
          'Wash both hands up to the wrists three times, rubbing the fingers and between them, before dipping them for the face. (Whoever wakes from sleep washes three times before anything else.)',
      descriptionAr:
          'اغسل يديك إلى الرسغين ثلاث مرات، مع تخليل الأصابع، قبل غمسهما لغسل الوجه. (ومن استيقظ من النوم غسلهما ثلاثًا قبل كل شيء.)',
      assetId: 'wash-face',
    ),
    GuideStep(
      id: 'wudu-mouth-nose',
      titleEn: 'Rinse the Mouth and Nose \u00d73',
      titleAr: 'المضمضة والاستنشاق ثلاثًا',
      descriptionEn:
          'Take water in the right hand, rinse the mouth thoroughly three times, and sniff water into the nose and blow it out with the left hand, three times. Use the siwak (tooth-stick) before this if available \u2014 the Prophet \ufdfa emphasized it at every wudu.',
      descriptionAr:
          'خذ الماء باليد اليمنى فتمضمض جيدًا ثلاث مرات، واستنشق الماء إلى الأنف واستنثره باليسرى ثلاث مرات. واستعمل السواك قبل ذلك إن توفّر \u2014 فقد أكّد عليه النبي ﷺ عند كل وضوء.',
      tipEn:
          'If fasting, be gentle with the nose so water does not reach the throat.',
      tipAr: 'وإن كنت صائمًا فبالغ في الاستنشاق برفق حتى لا يصل الماء إلى الحلق.',
    ),
    GuideStep(
      id: 'wudu-face',
      titleEn: 'Wash the Face \u00d73',
      titleAr: 'غسل الوجه ثلاثًا',
      descriptionEn:
          'Wash the whole face three times: from the hairline to the chin, and from ear to ear, letting water reach underneath the beard. This is an obligatory act of wudu.',
      descriptionAr:
          'اغسل وجهك كله ثلاث مرات: من منابت الشعر إلى الذقن، ومن الأذن إلى الأذن، مع إيصال الماء تحت اللحية. وهذا من فروض الوضوء.',
      assetId: 'wash-face',
      isObligatory: true,
    ),
    GuideStep(
      id: 'wudu-forearms',
      titleEn: 'Wash the Forearms to the Elbows \u00d73',
      titleAr: 'غسل اليدين إلى المرفقين ثلاثًا',
      descriptionEn:
          'Wash the right forearm up to and including the elbow three times, then the left the same. Rub the arm with the opposite hand so no spot is missed \u2014 this too is obligatory.',
      descriptionAr:
          'اغسل الذراع اليمنى إلى المرفقين شاملًا المرفق ثلاث مرات، ثم اليسرى كذلك. ومرّر اليد الأخرى على الذراع حتى لا يفوت موضع \u2014 وهذا أيضًا من الفروض.',
      isObligatory: true,
    ),
    GuideStep(
      id: 'wudu-head',
      titleEn: 'Wipe the Head and Ears Once',
      titleAr: 'مسح الرأس والأذنين مرة',
      descriptionEn:
          'With wet hands (no need for new water), wipe the whole head once from the hairline forward to the back and return, then wipe the ears inside and out with the thumbs and index fingers. Wiping the head is obligatory; the ears are part of it.',
      descriptionAr:
          'بيدين مبتلتين (دون الحاجة لماء جديد) امسح رأسك كله مرة واحدة من مقدمه إلى مؤخره وارجع، ثم امسح الأذنين ظاهرًا وباطنًا بالإبهامين والسبابتين. ومسح الرأس فرض، والأذنان منه.',
      tipEn:
          'For women with long hair, wiping over the hair to the ends of the head suffices \u2014 there is no need to remove a headscarf.',
      tipAr:
          'وللمرأة ذات الشعر الطويل يكفي مسح الشعر إلى مؤخر الرأس \u2014 ولا حاجة لنزع الحجاب.',
      isObligatory: true,
    ),
    GuideStep(
      id: 'wudu-feet',
      titleEn: 'Wash the Feet to the Ankles \u00d73',
      titleAr: 'غسل الرجلين إلى الكعبين ثلاثًا',
      descriptionEn:
          'Wash the right foot up to and including the ankle bones three times, rubbing between the toes with the small finger of the left hand, then wash the left foot the same. This is the final obligatory act.',
      descriptionAr:
          'اغسل الرجل اليمنى إلى الكعبين شاملًا العظمين ثلاث مرات، مخللًا بين الأصابع بخنصر اليد اليسرى، ثم اغسل اليسرى كذلك. وهذا آخر فروض الوضوء.',
      assetId: 'wudu',
      isObligatory: true,
    ),
    GuideStep(
      id: 'wudu-dua',
      titleEn: 'Du\u2019a After Wudu',
      titleAr: 'الدعاء بعد الوضوء',
      descriptionEn:
          'Whoever completes wudu carefully and then testifies as below is promised the eight gates of Paradise opened for him, to enter through whichever he wishes.',
      descriptionAr:
          'من توضأ فأحسن الوضوء ثم شهد بما يأتي، فُتحت له أبواب الجنة الثمانية يدخل من أيها شاء.',
      duaArabic:
          'أَشْهَدُ أَنْ لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، وَأَشْهَدُ أَنَّ مُحَمَّدًا عَبْدُهُ وَرَسُولُهُ',
      duaTransliteration:
          'Ashhadu an la ilaha illallah wahdahu la sharika lah, wa ashhadu anna Muhammadan \u2019abduhu wa rasuluh',
      duaTranslationEn:
          'I bear witness that there is no god but Allah alone, without partner, and I bear witness that Muhammad is His servant and Messenger.',
      duaTranslationAr:
          'أشهد أن لا إله إلا الله وحده لا شريك له، وأشهد أن محمدًا عبده ورسوله.',
      tipEn:
          'You may also add: "O Allah, make me among the repentant and among the purified."',
      tipAr: 'ويمكن أن تضيف: «اللهم اجعلني من التوابين واجعلني من المتطهرين».',
    ),
  ],
);

const kSalahGuide = Guide(
  id: 'salah',
  titleEn: 'Salah (Prayer)',
  titleAr: 'الصلاة',
  subtitleEn: 'One complete prayer \u2014 every position and what is recited in it',
  subtitleAr: 'صلاة كاملة \u2014 كل هيئة وما يُقال فيها',
  assetId: 'salah',
  steps: [
    GuideStep(
      id: 'salah-qiblah-intention',
      titleEn: 'Face the Qiblah and Intend',
      titleAr: 'استقبال القبلة والنية',
      descriptionEn:
          'Stand facing the Kaaba in Makkah (the Qiblah), feet comfortably apart, gaze lowered. Intend the specific prayer in your heart \u2014 e.g. "I intend to pray Dhuhr, four rak\u2019ahs, for Allah." Prayer is valid only with this intention. The five daily prayers are taught in full by following this one rak\u2019ah cycle.',
      descriptionAr:
          'قف مستقبلًا الكعبة في مكة (القبلة)، وقدماك على قدر مناسب، وغضّ بصرك. وانوِ في قلبك الصلاة بعينها \u2014 مثلًا: «أنوي أن أصلي الظهر أربع ركعات لله». ولا تصح الصلاة إلا بهذه النية. والصلوات الخمس تُؤدّى باتباع دورة الركعة هذه كاملة.',
      assetId: 'salah',
    ),
    GuideStep(
      id: 'salah-takbir',
      titleEn: 'Takbirat al-Ihram \u2014 "Allahu Akbar"',
      titleAr: 'تكبيرة الإحرام \u2014 «الله أكبر»',
      descriptionEn:
          'Raise your hands to shoulder (or ear) level, palms facing the Qiblah, and say: "Allahu Akbar" (Allah is the Greatest). From this moment you are in prayer: no talking, eating, or turning away. Then place the right hand over the left on your chest and recite the opening du\u2019a quietly.',
      descriptionAr:
          'ارفَع يديك إلى حذو المنكبين (أو الأذنين)، وراحتا الكفين نحو القبلة، وقل: «الله أكبر». ومنذ هذه اللحظة أنت في الصلاة: لا كلام ولا أكل ولا انصراف. ثم ضع اليمنى على اليسرى على صدرك واقرأ دعاء الاستفتاح سرًا.',
      duaArabic:
          'سُبْحَانَكَ اللَّهُمَّ وَبِحَمْدِكَ، وَتَبَارَكَ اسْمُكَ، وَتَعَالَى جَدُّكَ، وَلَا إِلَهَ غَيْرُكَ',
      duaTransliteration:
          'Subhanaka Allahumma wa bi-hamdik, wa tabarakasmuk, wa ta\u2019ala jadduk, wa la ilaha ghayruk',
      duaTranslationEn:
          'Glory and praise be to You, O Allah. Blessed is Your name, exalted is Your majesty, and there is no god but You.',
      duaTranslationAr:
          'سبحانك اللهم وبحمدك، وتبارك اسمك، وتعالى جدك، ولا إله غيرك.',
      assetId: 'hands-placement',
    ),
    GuideStep(
      id: 'salah-qiyam',
      titleEn: 'Standing Recitation \u2014 Al-Fatiha',
      titleAr: 'القراءة قائمًا \u2014 الفاتحة',
      descriptionEn:
          'Recite Surah Al-Fatiha in every rak\u2019ah, then a passage of Qur\u2019an (in the first two rak\u2019ahs of obligatory prayers). If praying alone or leading quietly, recite aloud in Fajr and in the first two rak\u2019ahs of Maghrib and \u2019Isha; silently at other times.',
      descriptionAr:
          'اقرأ سورة الفاتحة في كل ركعة، ثم ما تيسّر من القرآن (في الركعتين الأوليين من الفرائض). وإن صليت منفردًا أو إمامًا فاجهر في الفجر وأولى المغرب والعشاء، وأسرِر في غيرها.',
      tipEn:
          'Al-Fatiha is obligatory in every rak\u2019ah \u2014 "there is no prayer for whoever does not recite Al-Fatiha."',
      tipAr: 'الفاتحة فرض في كل ركعة \u2014 «لا صلاة لمن لم يقرأ بفاتحة الكتاب».',
    ),
    GuideStep(
      id: 'salah-ruku',
      titleEn: 'Ruku\u2019 \u2014 Bowing',
      titleAr: 'الركوع',
      descriptionEn:
          'Say "Allahu Akbar" and bow from the waist, hands gripping the knees, back level, head neither raised nor lowered. Glorify your Lord in this position three times, as the Prophet \ufdfa did.',
      descriptionAr:
          'قل «الله أكبر» واركع من الخصر، واضعًا كفيك على ركبتيك، وظهرك مستويًا، ورأسك لا مرفوعًا ولا مخفوضًا. وعظّم ربك في هذا الركن ثلاث مرات، كما كان يفعل النبي ﷺ.',
      duaArabic: 'سُبْحَانَ رَبِّيَ الْعَظِيمِ',
      duaTransliteration: 'Subhana Rabbiyal-\u2019Azim',
      duaTranslationEn: 'Glory be to my Lord, the Most Great.',
      duaTranslationAr: 'سبحان ربي العظيم.',
      assetId: 'ruku',
    ),
    GuideStep(
      id: 'salah-itidal',
      titleEn: 'Rising \u2014 I\u2019tidal',
      titleAr: 'الرفع من الركوع \u2014 الاعتدال',
      descriptionEn:
          'As you rise from bowing say: "Sami\u2019 Allahu liman hamidah" (Allah hears whoever praises Him). Stand fully straight and still for a moment, hands returning to your chest, then say: "Rabbana wa lakal-hamd" (Our Lord, to You belongs all praise).',
      descriptionAr:
          'وأنت ترفع من الركوع قل: «سمع الله لمن حمده». وقف معتدلًا ساكنًا لحظة، وأعد يديك إلى صدرك، ثم قل: «ربنا ولك الحمد».',
      duaArabic: 'سَمِعَ اللَّهُ لِمَنْ حَمِدَهُ \u2014 رَبَّنَا وَلَكَ الْحَمْدُ',
      duaTransliteration: 'Sami\u2019allahu liman hamidah \u2014 Rabbana wa lakal-hamd',
      duaTranslationEn:
          'Allah hears whoever praises Him. Our Lord, to You belongs all praise.',
      duaTranslationAr: 'سمع الله لمن حمده \u2014 ربنا ولك الحمد.',
    ),
    GuideStep(
      id: 'salah-sujud',
      titleEn: 'Sujud \u2014 Prostration (\u00d72)',
      titleAr: 'السجود \u2014 مرتان',
      descriptionEn:
          'Say "Allahu Akbar" and prostrate: forehead and nose on the ground, hands flat beside the ears, elbows off the ground and away from the body, feet upright. Glorify your Lord, the Most High, three times. Then sit briefly between the two prostrations (straightening fully), saying "Rabbi ighfir li" (My Lord, forgive me), then prostrate a second time. The two prostrations with the sitting between them complete one rak\u2019ah.',
      descriptionAr:
          'قل «الله أكبر» واسجد: جبهتك وأنفك على الأرض، وكفاك مبسوطتان حذو أذنيك، ومرفقاك بعيدان عن الأرض والجسد، وقدماك منصوبتان. وسبّح ربك الأعلى ثلاث مرات. ثم اجلس جلسة خفيفة بين السجدتين منتصبًا، قائلًا «رب اغفر لي»، ثم اسجد الثانية. والسجدتان والجلوس بينهما يُتمّان ركعة.',
      duaArabic: 'سُبْحَانَ رَبِّيَ الْأَعْلَى',
      duaTransliteration: 'Subhana Rabbiyal-A\u2019la',
      duaTranslationEn: 'Glory be to my Lord, the Most High.',
      duaTranslationAr: 'سبحان ربي الأعلى.',
      tipEn:
          'The Prophet \ufdfa said the closest a servant is to his Lord is while prostrating \u2014 so multiply du\u2019a in sujud.',
      tipAr:
          'قال النبي ﷺ: أقرب ما يكون العبد من ربه وهو ساجد \u2014 فأكثر من الدعاء في السجود.',
      assetId: 'salah',
    ),
    GuideStep(
      id: 'salah-second-rakah',
      titleEn: 'The Second Rak\u2019ah',
      titleAr: 'الركعة الثانية',
      descriptionEn:
          'Rise from sitting with "Allahu Akbar" and repeat the cycle: Al-Fatiha, then a short passage (in obligatory prayers), ruku\u2019, rising, two sujuds. Then sit for Tashahhud. In two-rak\u2019ah prayers (Fajr) this sitting is the final one; in longer prayers you rise again after the first Tashahhud.',
      descriptionAr:
          'انهض من الجلوس بقول «الله أكبر» وكرّر الدورة: الفاتحة، ثم ما تيسّر (في الفرائض)، والركوع، والرفع، والسجدتين. ثم اجلس للتشهد. وفي صلاة الفجر هذا هو الجلوس الأخير؛ وفي الأطول تقوم بعد التشهد الأول.',
    ),
    GuideStep(
      id: 'salah-tashahhud',
      titleEn: 'Tashahhud \u2014 Sitting Testimony',
      titleAr: 'التشهد \u2014 الجلوس الأخير',
      descriptionEn:
          'Sit with your left foot folded under and right foot upright (in the final sitting of a three/four-rak\u2019ah prayer, sit tawarruk: left foot out to the right side). Recite the Tashahhud, then the Ibrahimiyyah prayers on the Prophet \ufdfa, then make du\u2019a for yourself, your parents and the believers before ending the prayer.',
      descriptionAr:
          'اجلس مفترشًا قدمك اليسرى وناصبًا اليمنى (وفي الجلوس الأخير من الثلاثية والرباعية: التورك \u2014 إخراج اليسرى إلى جانبك الأيمن). واقرأ التشهد، ثم الصلاة الإبراهيمية على النبي ﷺ، ثم ادعُ لنفسك ووالديك وللمؤمنين قبل الختام.',
      duaArabic:
          'التَّحِيَّاتُ لِلَّهِ وَالصَّلَوَاتُ وَالطَّيِّبَاتُ، السَّلَامُ عَلَيْكَ أَيُّهَا النَّبِيُّ وَرَحْمَةُ اللَّهِ وَبَرَكَاتُهُ، السَّلَامُ عَلَيْنَا وَعَلَى عِبَادِ اللَّهِ الصَّالِحِينَ، أَشْهَدُ أَنْ لَا إِلَهَ إِلَّا اللَّهُ، وَأَشْهَدُ أَنَّ مُحَمَّدًا عَبْدُهُ وَرَسُولُهُ',
      duaTransliteration:
          'At-tahiyyatu lillahi was-salawatu wat-tayyibat. As-salamu \u2019alayka ayyuhan-nabiyyu wa rahmatullahi wa barakatuh. As-salamu \u2019alayna wa \u2019ala \u2019ibadillahis-salihin. Ashhadu an la ilaha illallah, wa ashhadu anna Muhammadan \u2019abduhu wa rasuluh',
      duaTranslationEn:
          'All greetings, prayers and pure words are for Allah. Peace be upon you, O Prophet, and the mercy of Allah and His blessings. Peace be upon us and upon Allah\u2019s righteous servants. I bear witness there is no god but Allah, and I bear witness that Muhammad is His servant and Messenger.',
      duaTranslationAr:
          'التحيات لله والصلوات والطيبات، السلام عليك أيها النبي ورحمة الله وبركاته، السلام علينا وعلى عباد الله الصالحين، أشهد أن لا إله إلا الله، وأشهد أن محمدًا عبده ورسوله.',
      tipEn:
          'Point the index finger of the right hand in Tashahhud, moving it slightly with the du\u2019a.',
      tipAr: 'أشر بسبابة يدك اليمنى في التشهد، حرّكها قليلًا مع الدعاء.',
    ),
    GuideStep(
      id: 'salah-ibrahimiyyah',
      titleEn: 'Salat al-Ibrahimiyyah',
      titleAr: 'الصلاة الإبراهيمية',
      descriptionEn:
          'In the final sitting, after the Tashahhud, send blessings on the Prophet \ufdfa with the Ibrahimiyyah formula taught by him \u2014 the same words recited in the Janaza prayer. Then ask Allah for the greatest blessings, for your parents, and for protection from trials, before the Taslim.',
      descriptionAr:
          'في الجلوس الأخير، بعد التشهد، صلِّ على النبي ﷺ بالصيغة الإبراهيمية التي علّمها \u2014 وهي نفسها التي تُقال في صلاة الجنازة. ثم اسأل الله خير ما سأله، ولوالديك بالرحمة، والنجاة من الفتن، قبل التسليم.',
      duaArabic:
          'اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ وَعَلَى آلِ مُحَمَّدٍ، كَمَا صَلَّيْتَ عَلَى إِبْرَاهِيمَ وَعَلَى آلِ إِبْرَاهِيمَ، إِنَّكَ حَمِيدٌ مَجِيدٌ، اللَّهُمَّ بَارِكْ عَلَى مُحَمَّدٍ وَعَلَى آلِ مُحَمَّدٍ، كَمَا بَارَكْتَ عَلَى إِبْرَاهِيمَ وَعَلَى آلِ إِبْرَاهِيمَ، إِنَّكَ حَمِيدٌ مَجِيدٌ',
      duaTransliteration:
          'Allahumma salli \u2019ala Muhammadin wa \u2019ala ali Muhammad, kama sallayta \u2019ala Ibrahim wa \u2019ala ali Ibrahim, innaka hamidum-majid. Allahumma barik \u2019ala Muhammadin wa \u2019ala ali Muhammad, kama barakta \u2019ala Ibrahim wa \u2019ala ali Ibrahim, innaka hamidum-majid',
      duaTranslationEn:
          'O Allah, bless Muhammad and the family of Muhammad, as You blessed Ibrahim and the family of Ibrahim; You are Praiseworthy, Glorious. O Allah, bless Muhammad and the family of Muhammad, as You blessed Ibrahim and the family of Ibrahim; You are Praiseworthy, Glorious.',
      duaTranslationAr:
          'اللهم صل على محمد وعلى آل محمد، كما صليت على إبراهيم وعلى آل إبراهيم، إنك حميد مجيد، اللهم بارك على محمد وعلى آل محمد، كما باركت على إبراهيم وعلى آل إبراهيم، إنك حميد مجيد.',
    ),
    GuideStep(
      id: 'salah-taslim',
      titleEn: 'Taslim \u2014 Ending the Prayer',
      titleAr: 'التسليم \u2014 إنهاء الصلاة',
      descriptionEn:
          'Conclude with "As-salamu \u2019alaykum" (peace be upon you) turning your head to the right, then to the left. In congregation, follow the imam\u2019s Taslim. Afterward, remain for the post-prayer adhkar a few minutes \u2014 SubhanAllah, Alhamdulillah, Allahu Akbar (33 times each) \u2014 and your du\u2019as are raised at a blessed moment.',
      descriptionAr:
          'اختم بقول «السلام عليكم» ملتفتًا يمينًا، ثم يسارًا. وفي الجماعة تابع تسليم الإمام. وبعدها ابقَ لأذكار ما بعد الصلاة دقائق \u2014 سبحان الله والحمد لله والله أكبر (ثلاثًا وثلاثين مرة) \u2014 وأدعيتك تُرفع في وقت مبارك.',
      duaArabic: 'السَّلَامُ عَلَيْكُمْ وَرَحْمَةُ اللَّهِ',
      duaTransliteration: 'As-salamu \u2019alaykum wa rahmatullah',
      duaTranslationEn: 'Peace be upon you, and the mercy of Allah.',
      duaTranslationAr: 'السلام عليكم ورحمة الله.',
      assetId: 'giving-salam',
    ),
  ],
);
