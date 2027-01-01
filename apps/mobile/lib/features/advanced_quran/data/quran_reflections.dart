import 'verse_models.dart';

/// One day's tafsir/reflection: a verse, a short explanation of its
/// meaning, and one small concrete action the reader can actually do
/// today. The daily pick rotates deterministically by day of year (see
/// ReflectionsService), so the whole set cycles through the year.
class QuranReflection {
  final String id;
  final VerseRef ref;
  final String titleEn;
  final String titleAr;
  final String bodyEn;
  final String bodyAr;
  final String actionEn;
  final String actionAr;

  const QuranReflection({
    required this.id,
    required this.ref,
    required this.titleEn,
    required this.titleAr,
    required this.bodyEn,
    required this.bodyAr,
    required this.actionEn,
    required this.actionAr,
  });
}

const kQuranReflections = <QuranReflection>[
  QuranReflection(
    id: 'seek-help-patience-prayer',
    ref: VerseRef(surah: 2, ayah: 153),
    titleEn: 'Help Through Patience and Prayer',
    titleAr: 'الاستعانة بالصبر والصلاة',
    bodyEn:
        'Allah does not leave the believer alone with hardship: He '
        'commands us to seek help through patience and prayer, and '
        'reminds us that He is with the patient. Prayer is not an escape '
        'from the trial — it is where strength for it is given.',
    bodyAr:
        'لا يترك الله المؤمن وحده مع الشدة؛ بل يأمرنا أن نستعين بالصبر '
        'والصلاة، ويذكرنا أنه مع الصابرين. الصلاة ليست هروبًا من البلاء، '
        'بل هي موضع أخذ القوة له.',
    actionEn: 'When something weighs on you today, pray two rak\'ahs and ask Allah by name for help with it.',
    actionAr: 'إذا أثقلتك مشكلة اليوم، صلِّ ركعتين وادعُ الله باسمها أن يعينك عليها.',
  ),
  QuranReflection(
    id: 'hearts-rest',
    ref: VerseRef(surah: 13, ayah: 28),
    titleEn: 'Where Hearts Find Rest',
    titleAr: 'طمأنينة القلوب',
    bodyEn:
        'An anxious age looks everywhere for calm, but the Qur\'an '
        'locates it in one place: the remembrance of Allah. Rest here '
        'is not numbness — it is a heart settled because it is connected '
        'to its Lord.',
    bodyAr:
        'تبحث الدنيا القلقة عن الطمأنينة في كل مكان، لكن القرآن يحدد موضعها: '
        'ذكر الله. والطمأنينة هنا ليست خدرًا، بل قلبًا مستقرًا لاتصاله بربه.',
    actionEn: 'Take five quiet minutes today and repeat SubhanAllah, Alhamdulillah, Allahu Akbar slowly, counting on your fingers.',
    actionAr: 'خذ خمس دقائق هادئة اليوم وردّد: سبحان الله، الحمد لله، الله أكبر ببطء على أصابعك.',
  ),
  QuranReflection(
    id: 'gratitude-increase',
    ref: VerseRef(surah: 14, ayah: 7),
    titleEn: 'Gratitude Brings Increase',
    titleAr: 'الشكر يزيد النعم',
    bodyEn:
        'Allah announces His own promise: if you are grateful, He will '
        'surely increase you. Gratitude is not mere politeness toward '
        'the Giver — it is the mechanism by which a blessing grows '
        'rather than spoils.',
    bodyAr:
        'يعلن الله وعده: لئن شكرتم لأزيدنكم. الشكر ليس مجرد أدب مع المنعم، '
        'بل هو آلية نمو النعمة بدل فسادها.',
    actionEn: 'Before sleep, write down three specific blessings from today and say Alhamdulillah for each.',
    actionAr: 'قبل النوم، اكتب ثلاث نعم محددة من يومك وقُل الحمد لله على كل واحدة.',
  ),
  QuranReflection(
    id: 'no-despair-mercy',
    ref: VerseRef(surah: 39, ayah: 53),
    titleEn: 'Never Despair of His Mercy',
    titleAr: 'لا تقنط من رحمة الله',
    bodyEn:
        'This verse is called the most hopeful in the Qur\'an: addressed '
        'to those who have wronged themselves, it forbids despair itself. '
        'However far someone has wandered, the distance back is one '
        'sincere turning.',
    bodyAr:
        'تُسمى هذه الآية أرجى آية في القرآن: خُوطب بها المسيئون لأنفسهم، '
        'فنهت عن اليأس نفسه. مهما ابتعد الإنسان، فإن المسافة للعودة هي '
        'توبة صادقة واحدة.',
    actionEn: 'If you have delayed repentance over some sin, make tawbah for it today — quietly and sincerely.',
    actionAr: 'إذا كنت تؤجل التوبة من ذنب ما، تُب منه اليوم بهدوء وصدق.',
  ),
  QuranReflection(
    id: 'trust-sufficiency',
    ref: VerseRef(surah: 65, ayah: 3),
    titleEn: 'Allah Is Sufficient',
    titleAr: 'الله حسبنا',
    bodyEn:
        'For the one who is conscious of Allah, He promises a way out '
        'and provision from where he does not expect. Sufficiency is not '
        'the absence of problems — it is the presence of Allah in them.',
    bodyAr:
        'يعد الله المتقيَ بمخرج ورزق من حيث لا يحتسب. الكفاية ليست غياب '
        'المشاكل، بل حضور الله فيها.',
    actionEn: 'Name one worry aloud today, then say: Hasbiyallahu wa ni\'mal-wakeel — and leave it with Allah.',
    actionAr: 'سمِّ همًّا واحدًا بصوت مسموع اليوم، ثم قُل: حسبي الله ونعم الوكيل — واتركه لله.',
  ),
  QuranReflection(
    id: 'read-in-name',
    ref: VerseRef(surah: 96, ayah: 1),
    titleEn: 'Read, in the Name of Your Lord',
    titleAr: 'اقرأ باسم ربك',
    bodyEn:
        'The first word revealed to humanity through Muhammad ﷺ was a '
        'command to read — and to read in the name of the Lord who '
        'created. Knowledge in Islam begins as worship, not as vanity.',
    bodyAr:
        'أول كلمة نزلت على البشرية عبر محمد ﷺ كانت أمرًا بالقراءة — '
        'والقراءة باسم الرب الذي خلق. العلم في الإسلام يبدأ عبادة لا '
        'رياءً.',
    actionEn: 'Read one page of the Qur\'an today with its meaning, even slowly.',
    actionAr: 'اقرأ صفحة واحدة من القرآن اليوم مع معناها، ولو ببطء.',
  ),
  QuranReflection(
    id: 'parents-mercy',
    ref: VerseRef(surah: 17, ayah: 23),
    titleEn: 'Say Not Even "Uff"',
    titleAr: 'لا تقل لهما أف',
    bodyEn:
        'Kindness to parents is placed right after the command to '
        'worship Allah alone, and it descends to the smallest unit of '
        'annoyance: not even a sigh of impatience. Great duties are '
        'measured in small moments.',
    bodyAr:
        'يأتي الإحسان إلى الوالدين مباشرة بعد الأمر بعبادة الله وحده، '
        'وينزل إلى أصغر صور الضجر: لا تقل لهما أف. فالواجبات العظام '
        'تُقاس باللحظات الصغيرة.',
    actionEn: 'Do one small kindness for a parent or elder today before they have to ask.',
    actionAr: 'اصنع معروفًا صغيرًا لوالد أو كبير في السن اليوم قبل أن يطلبه.',
  ),
  QuranReflection(
    id: 'justice-self',
    ref: VerseRef(surah: 4, ayah: 135),
    titleEn: 'Just Even Against Yourselves',
    titleAr: 'العدل ولو على أنفسكم',
    bodyEn:
        'Standing firm for justice is commanded even against oneself, '
        'parents and relatives — and wealth is no excuse. The hard test '
        'of fairness is when truth costs you something.',
    bodyAr:
        'يُؤمر بالقيام بالعدل ولو على النفس والوالدين والأقربين، والغنى '
        'ليس عذرًا. والاختبار الصعب للعدل حين تكون الحقيقة مكلفة.',
    actionEn: 'If you owe someone an apology or a right today, settle it before the day ends.',
    actionAr: 'إذا كان عليك اعتذار أو حق لأحد اليوم، فأدِّه قبل نهاية اليوم.',
  ),
  QuranReflection(
    id: 'charity-multiplied',
    ref: VerseRef(surah: 2, ayah: 261),
    titleEn: 'A Grain Becomes Seven Hundred',
    titleAr: 'حبّة تُضاعف سبعمائة ضعف',
    bodyEn:
        'One seed in good soil becomes seven ears, each with a hundred '
        'grains. Allah does not merely reward charity — He grows it, in '
        'ways and at times we cannot engineer.',
    bodyAr:
        'حبّة واحدة في أرض طيبة تصير سبع سنابل في كل سنبلة مئة حبة. الله '
        'لا يجازي على الصدقة فقط، بل ينميها بطرق وأوقات لا نملك هندستها.',
    actionEn: 'Give a small sincere sadaqah today — even a small amount given in secret.',
    actionAr: 'تصدق صدقة صغيرة صادقة اليوم — ولو مبلغًا يسيرًا في السر.',
  ),
  QuranReflection(
    id: 'world-play',
    ref: VerseRef(surah: 57, ayah: 20),
    titleEn: 'Know That This Life Is Play',
    titleAr: 'اعلموا أن الحياة الدنيا لعب',
    bodyEn:
        'Rain makes plants flourish, then they wither and scatter. The '
        'verse does not call the world evil — it calls it brief, so '
        'that we invest in what remains.',
    bodyAr:
        'المطر يُنبت الزرع فيزدهر ثم ييبس ويتفرق. لا تصف الآية الدنيا '
        'بالشر، بل بالزوال — لنستثمر فيما يبقى.',
    actionEn: 'Before a purchase or plan today, ask: will this still matter in a year? Act accordingly.',
    actionAr: 'قبل أي شراء أو خطة اليوم اسأل: هل سيهم هذا بعد سنة؟ ثم تصرف على هذا الأساس.',
  ),
  QuranReflection(
    id: 'prayer-forgetfulness',
    ref: VerseRef(surah: 29, ayah: 45),
    titleEn: 'Prayer Restrains from Wrongdoing',
    titleAr: 'الصلاة تنهى عن الفحشاء',
    bodyEn:
        'True prayer is not a ritual that ends at the tasleem — it '
        'leaves a guard inside the worshipper. And remembrance of Allah '
        'is greater still: the remembrance reaches where habit does not.',
    bodyAr:
        'الصلاة الحقيقية ليست طقسًا ينتهي بالسلام؛ بل تترك حارسًا داخل '
        'المصلي. وذكر الله أكبر — يصل حيث لا تصل العادة.',
    actionEn: 'Pray one prayer today with full presence, then note which temptation it helped you avoid.',
    actionAr: 'صلِّ صلاة واحدة اليوم بحضور كامل، ثم لاحظ أي إغراء ساعدتك على تجنبه.',
  ),
  QuranReflection(
    id: 'hardship-with-ease',
    ref: VerseRef(surah: 94, ayah: 6),
    titleEn: 'With Hardship Comes Ease',
    titleAr: 'إن مع العسر يسرا',
    bodyEn:
        'Allah repeats the promise twice in two verses: with hardship '
        'comes ease — "with", not merely "after". The ease is woven '
        'into the difficulty itself, growing alongside it.',
    bodyAr:
        'يكرر الله الوعد في آيتين: إن مع العسر يسرا — «مع» لا «بعد» فقط. '
        'اليسر منسوج داخل الصعوبة نفسها، ينمو معها.',
    actionEn: 'Look at one current difficulty and write down one ease already sitting inside it.',
    actionAr: 'انظر إلى صعوبة تواجهك الآن واكتب يسرًا واحدًا موجودًا داخلها بالفعل.',
  ),
  QuranReflection(
    id: 'knowledge-degrees',
    ref: VerseRef(surah: 58, ayah: 11),
    titleEn: 'Allah Raises Those Who Know',
    titleAr: 'يرفع الله الذين آمنوا وأوتوا العلم',
    bodyEn:
        'Faith and knowledge together are the qualifications for being '
        'raised in degrees. The believers who truly "make room" for '
        'others are promised room from Allah — generosity of space is '
        'answered with elevation.',
    bodyAr:
        'الإيمان والعلم معًا هما مؤهل الرفعة في الدرجات. ومن فسح لإخوانه '
        'فسح الله له — فسخاء المكان يُجازى بالرفعة.',
    actionEn: 'Make space for someone today — a seat, time, or attention — without being asked.',
    actionAr: 'افسح لشخص اليوم مكانًا أو وقتًا أو انتباهًا دون أن يُطلب منك.',
  ),
  QuranReflection(
    id: 'good-deeds-erase',
    ref: VerseRef(surah: 11, ayah: 114),
    titleEn: 'Good Deeds Erase Bad Ones',
    titleAr: 'الحسنات يذهبن السيئات',
    bodyEn:
        'Establish prayer at the two ends of the day and in the '
        'approaches of the night. Allah\'s remedy for slips is not '
        'despair but rhythm: regular good deeds that sweep the bad away.',
    bodyAr:
        'أقم الصلاة طرفي النهار وزلفًا من الليل. علاج الله للزلل ليس '
        'اليأس بل الإيقاع: حسنات منتظمة تكنس السيئات.',
    actionEn: 'After a mistake today, follow it quickly with a good deed — even a kind word.',
    actionAr: 'بعد أي خطأ اليوم، أتبعه سريعًا بحسنة — ولو كلمة طيبة.',
  ),
  QuranReflection(
    id: 'surety-of-death',
    ref: VerseRef(surah: 3, ayah: 185),
    titleEn: 'Every Soul Shall Taste Death',
    titleAr: 'كل نفس ذائقة الموت',
    bodyEn:
        'The worldly life is called nothing but the enjoyment of '
        'delusion — beautiful and brief. True success is not avoiding '
        'the end, but being saved from the Fire and admitted to '
        'Paradise.',
    bodyAr:
        'تُسمى الحياة الدنيا متاع الغرور — جميلة وقصيرة. والفوز الحقيقي '
        'ليس تجنب النهاية، بل النجاة من النار والدخول إلى الجنة.',
    actionEn: 'Remember death once today and do one deed you would want as your last.',
    actionAr: 'تذكر الموت مرة اليوم واعمل عملًا تريد أن يكون آخر أعمالك.',
  ),
  QuranReflection(
    id: 'excellent-companionship',
    ref: VerseRef(surah: 4, ayah: 36),
    titleEn: 'Worship Allah, Wrong No One',
    titleAr: 'اعبدوا الله ولا تشركوا به شيئا',
    bodyEn:
        'The rights begin with Allah and radiate outward: parents, '
        'relatives, orphans, the poor, the neighbor near and far, the '
        'companion, the traveler. Piety is measured by how the circle '
        'widens.',
    bodyAr:
        'تبدأ الحقوق بالله وتمتد: بالوالدين والأقربين واليتامى والمساكين '
        'والجار القريب والبعيد والصاحب وابن السبيل. والتقوى تُقاس باتساع '
        'الدائرة.',
    actionEn: 'Check on one neighbor or relative today with a brief kind message.',
    actionAr: 'اطمئن على جار أو قريب اليوم برسالة لطيفة قصيرة.',
  ),
  QuranReflection(
    id: 'tongue-guard',
    ref: VerseRef(surah: 49, ayah: 12),
    titleEn: 'Guard the Tongue',
    titleAr: 'احفظ لسانك',
    bodyEn:
        'Avoid much suspicion, do not spy, and do not backbite — would '
        'anyone love eating his dead brother\'s flesh? The image makes '
        'the point unforgettable: the tongue can consume a person who '
        'is not even there to defend himself.',
    bodyAr:
        'اجتنبوا كثيرًا من الظن ولا تجسسوا ولا يغتب بعضكم بعضًا — أيحب أحدكم '
        'أن يأكل لحم أخيه ميتًا؟ الصورة لا تُنسى: اللسان قد يأكل إنسانًا '
        'ليس حاضرًا ليدافع عن نفسه.',
    actionEn: 'Today, before speaking about an absent person, assume they are listening.',
    actionAr: 'اليوم، قبل أن تتكلم عن شخص غائب، افترض أنه يسمعك.',
  ),
  QuranReflection(
    id: 'steadfast-feet',
    ref: VerseRef(surah: 8, ayah: 45),
    titleEn: 'Be Firm When You Meet',
    titleAr: 'إذا لقيتم فئة فاثبتوا',
    bodyEn:
        'Written for an army, this verse speaks to every believer '
        'facing a crowd of problems: stand firm, remember Allah much, '
        'and you will succeed. Firmness is remembrance under pressure.',
    bodyAr:
        'كُتبت هذه الآية لجيش، لكنها تخاطب كل مؤمن يواجه زحام المشاكل: '
        'اثبتوا واذكروا الله كثيرًا تفلحوا. الثبات هو الذكر تحت الضغط.',
    actionEn: 'When pressure rises today, stop for ten seconds and remember Allah before responding.',
    actionAr: 'عندما يشتد الضغط اليوم، توقف عشر ثوانٍ واذكر الله قبل أن ترد.',
  ),
  QuranReflection(
    id: 'spend-beloved',
    ref: VerseRef(surah: 3, ayah: 92),
    titleEn: 'You Will Not Attain Righteousness Until You Spend',
    titleAr: 'لن تنالوا البر حتى تنفقوا',
    bodyEn:
        'Righteousness (birr) is not reached by giving from surplus, '
        'but from what we love. Allah knows what we spend — and what '
        'we hold back — better than we do.',
    bodyAr:
        'البر لا يُنال بالعطاء من الفائض، بل مما نحب. والله أعلم بما '
        'ننفق وبما نمسك، أكثر منا.',
    actionEn: 'Give away something you actually like owning today, not just your loose change.',
    actionAr: 'تصدق بشيء تحب امتلاكه فعلًا اليوم، لا ببقايا نقودك فقط.',
  ),
  QuranReflection(
    id: 'own-soul',
    ref: VerseRef(surah: 91, ayah: 9),
    titleEn: 'The One Who Purifies It Succeeds',
    titleAr: 'قد أفلح من زكّاها',
    bodyEn:
        'By the soul and the One who shaped it, Allah inspires it with '
        'its wickedness and its righteousness — then the verdict: '
        'purify it and you succeed; corrupt it and you fail. The '
        'battlefield is inside.',
    bodyAr:
        'والنفس وما سوّاها فألهمها فجورها وتقواها، ثم الحكم: قد أفلح من '
        'زكّاها وقد خاب من دسّاها. ميدان المعركة في الداخل.',
    actionEn: 'Pick one bad habit today and starve it: replace it with a good one at the same moment.',
    actionAr: 'اختر عادة سيئة اليوم وأجِعها: استبدلها بعادة حسنة في اللحظة نفسها.',
  ),
  QuranReflection(
    id: 'remind-benefits',
    ref: VerseRef(surah: 51, ayah: 55),
    titleEn: 'Reminding Benefits the Believers',
    titleAr: 'وذكّر فإن الذكرى تنفع المؤمنين',
    bodyEn:
        'After commands to flee to Allah, the verse adds a gentler '
        'duty: remind. Advice given with love is not preaching from '
        'above — it is a believer pulling another toward safety.',
    bodyAr:
        'بعد الأمر بالفرار إلى الله، تضيف الآية واجبًا ألطف: وذكّر. '
        'النصيحة بمحبة ليست وعظًا من فوق، بل مؤمن يسحب أخاه نحو النجاة.',
    actionEn: 'Send one sincere reminder or encouragement to a friend today.',
    actionAr: 'أرسل تذكيرًا أو تشجيعًا صادقًا لصديق اليوم.',
  ),
  QuranReflection(
    id: 'most-merciful-servants',
    ref: VerseRef(surah: 25, ayah: 63),
    titleEn: 'The Servants of the Most Merciful',
    titleAr: 'عباد الرحمن',
    bodyEn:
        'The portrait of Allah\'s servants opens with humility: they '
        'walk on earth gently, and when the ignorant address them, '
        'they say peace. Strength in this surah looks like softness.',
    bodyAr:
        'تبدأ صورة عباد الرحمن بالتواضع: يمشون على الأرض هونًا، وإذا '
        'خاطبهم الجاهلون قالوا سلامًا. القوة في هذه السورة تبدو كاللين.',
    actionEn: 'Answer one provoking comment today with a calm "peace" instead of escalation.',
    actionAr: 'رُد على تعليق مستفز واحد اليوم بهدوء: سلام — بدل التصعيد.',
  ),
  QuranReflection(
    id: 'invitation',
    ref: VerseRef(surah: 2, ayah: 186),
    titleEn: 'I Am Near',
    titleAr: 'فإني قريب',
    bodyEn:
        'When His servants ask about Him: "I am near." Allah answers '
        'questions about prayer, fasting and pilgrimage directly, but '
        'here He answers in the first person — closeness before '
        'conditions.',
    bodyAr:
        'وإذا سألك عبادي عني فإني قريب. يجيب الله عن أسئلة الصلاة '
        'والصيام والحج مباشرة، لكنه هنا يجيب بصيغة المتكلم — القرب قبل '
        'الشروط.',
    actionEn: 'Make one du\'a today in your own words, as if speaking to Someone near.',
    actionAr: 'ادعُ دعاءً واحدًا اليوم بكلماتك الخاصة، كأنك تتكلم مع من هو قريب.',
  ),
  QuranReflection(
    id: 'trials-souls',
    ref: VerseRef(surah: 2, ayah: 155),
    titleEn: 'We Will Test You',
    titleAr: 'لنبلونكم',
    bodyEn:
        'Fear, hunger, loss of wealth, lives and fruits — the list is '
        'honest about what life contains. The verse ends with a '
        'command of hope: give glad tidings to the patient.',
    bodyAr:
        'الخوف والجوع ونقص الأموال والأنفس والثمرات — القائمة صادقة فيما '
        'تحمله الحياة. وتنتهي الآية بأمر بالبشارة: وبشّر الصابرين.',
    actionEn: 'When a small loss hits today, say Alhamdulillah for what remains in the same breath.',
    actionAr: 'عندما يصيبك فقد صغير اليوم، قُل الحمد لله على ما بقي في النفس نفسه.',
  ),
  QuranReflection(
    id: 'best-generation-duty',
    ref: VerseRef(surah: 3, ayah: 110),
    titleEn: 'You Are the Best Community',
    titleAr: 'كنتم خير أمة',
    bodyEn:
        'The title "best community" is not an inheritance but a job '
        'description: enjoining good, forbidding evil, and believing '
        'in Allah. Rank follows function.',
    bodyAr:
        'لقب «خير أمة» ليس ميراثًا بل وصف وظيفي: تأمرون بالمعروف وتنهون '
        'عن المنكر وتؤمنون بالله. المنزلة تتبع الوظيفة.',
    actionEn: 'Encourage one good deed in someone today, and gently discourage one bad habit.',
    actionAr: 'شجّع على معروف اليوم عند شخص، وانهَ بلطف عن عادة سيئة.',
  ),
  QuranReflection(
    id: 'provision-trust',
    ref: VerseRef(surah: 11, ayah: 6),
    titleEn: 'No Creature on Earth Without Provision',
    titleAr: 'ما من دابة في الأرض إلا على الله رزقها',
    bodyEn:
        'Every creature\'s provision is "upon Allah" — written with '
        'its term and its dwelling. Anxiety about rizq treats the '
        'promise as poetry; the verse treats it as fact.',
    bodyAr:
        'رزق كل دابة «على الله» — مكتوب مع أجلها ومستقرها. القلق على الرزق '
        'يُعامل الوعد كشعر، والآية تعامله كحقيقة.',
    actionEn: 'Thank Allah for today\'s food by name before eating, and waste none of it.',
    actionAr: 'اشكر الله على طعام اليوم باسمه قبل أكله، ولا تهدر منه شيئًا.',
  ),
  QuranReflection(
    id: 'speak-good',
    ref: VerseRef(surah: 2, ayah: 83),
    titleEn: 'Speak Good to People',
    titleAr: 'وقولوا للناس حسنًا',
    bodyEn:
        'In the middle of the covenant — worship Allah, honor parents, '
        'orphans and the poor — sits a small phrase: speak good talk '
        'to people. Manners are part of the contract, not decoration.',
    bodyAr:
        'في قلب الميثاق — اعبدوا الله، وأحسنوا للوالدين واليتامى '
        'والمساكين — تجلس عبارة صغيرة: وقولوا للناس حسنًا. الأخلاق جزء من '
        'العقد لا زخرفة له.',
    actionEn: 'Say one genuinely kind word to a stranger or service worker today.',
    actionAr: 'قُل كلمة طيبة صادقة لغريب أو عامل خدمة اليوم.',
  ),
  QuranReflection(
    id: 'remembrance-greater',
    ref: VerseRef(surah: 29, ayah: 45),
    titleEn: 'The Remembrance of Allah Is Greater',
    titleAr: 'ولذكر الله أكبر',
    bodyEn:
        'Recite what is revealed of the Book and establish prayer — '
        'then the reason deepens: the remembrance of Allah is '
        'greater. Dhikr outranks even the act it accompanies, because '
        'it keeps the heart awake between prayers.',
    bodyAr:
        'اتل ما أوحي إليك من الكتاب وأقم الصلاة — ثم يعمُق السبب: ولذكر '
        'الله أكبر. الذكر يتقدم حتى على العمل المصاحب له، لأنه يبقي القلب '
        'يقظًا بين الصلوات.',
    actionEn: 'Set five phone-free minutes after Isha tonight solely for dhikr.',
    actionAr: 'خصص خمس دقائق بلا هاتف بعد العشاء الليلة للذكر فقط.',
  ),
  QuranReflection(
    id: 'what-gardens',
    ref: VerseRef(surah: 3, ayah: 15),
    titleEn: 'Shall I Tell You of Better Than That?',
    titleAr: 'أأنبئكم بخير من ذلكم؟',
    bodyEn:
        'After describing the delights of this world — women, children, '
        'heaped gold — Allah pivots: better than that are gardens with '
        'the approval of Allah. Comparison is the beginning of '
        'contentment.',
    bodyAr:
        'بعد وصف ملذات الدنيا — النساء والبنين والقناطير المقنطرة — '
        'ينعطف الله: أأنبئكم بخير من ذلكم، جنات ورضوان من الله. المقارنة '
        'هي بداية القناعة.',
    actionEn: 'When you crave something today, compare it once with akhirah before chasing it.',
    actionAr: 'عندما تشتهي شيئًا اليوم، قارنه مرة واحدة بالآخرة قبل السعي خلفه.',
  ),
  QuranReflection(
    id: 'tie-camel',
    ref: VerseRef(surah: 3, ayah: 159),
    titleEn: 'Consult Them, Then Resolve',
    titleAr: 'وشاورهم في الأمر',
    bodyEn:
        'The Prophet ﷺ himself is commanded to consult his companions, '
        'then decide and trust Allah. Gentleness, pardon, seeking '
        'forgiveness for them, consultation, resolve, reliance — a '
        'complete leadership sequence in one verse.',
    bodyAr:
        'يُؤمر النبي ﷺ نفسه أن يشاور أصحابه ثم يعزم ويتوكل. اللين والعفو '
        'والاستغفار لهم والمشورة والعزم والتوكل — سلسلة قيادة كاملة في '
        'آية واحدة.',
    actionEn: 'Before an important decision today, consult one sincere person — then decide.',
    actionAr: 'قبل قرار مهم اليوم، شاوِر شخصًا صادقًا واحدًا — ثم اعزم.',
  ),
  QuranReflection(
    id: 'light-upon-light',
    ref: VerseRef(surah: 24, ayah: 35),
    titleEn: 'Light upon Light',
    titleAr: 'نور على نور',
    bodyEn:
        'Allah is the Light of the heavens and the earth. The famous '
        'parable of the niche, lamp, glass and star ends with light '
        'upon light — guidance layered upon guidance for the heart '
        'that looks.',
    bodyAr:
        'الله نور السماوات والأرض. وينتهي مثل المشكاة والمصباح '
        'والزجاجة والكوكب الشهير بنور على نور — هداية فوق هداية للقلب '
        'الذي ينظر.',
    actionEn: 'Read Ayat an-Noor (24:35) slowly today and sit with its parable for a minute.',
    actionAr: 'اقرأ آية النور (24:35) ببطء اليوم واجلس مع مثلها دقيقة.',
  ),
];
