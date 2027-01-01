/// One ruling/point inside a fiqh topic.
class FiqhPoint {
  final String titleEn;
  final String titleAr;
  final String bodyEn;
  final String bodyAr;

  const FiqhPoint({
    required this.titleEn,
    required this.titleAr,
    required this.bodyEn,
    required this.bodyAr,
  });
}

/// A fiqh topic in the encyclopedia: an introduction, the key rulings
/// in simplified form, and one "good to know" note (often where the
/// madhhabs differ or a common mistake creeps in).
///
/// This is an educational summary, not a fatwa — every topic screen
/// carries the disclaimer, and Ask a Scholar exists for personal cases.
class FiqhTopic {
  final String id;
  final String titleEn;
  final String titleAr;
  final String introEn;
  final String introAr;
  final List<FiqhPoint> points;
  final String noteEn;
  final String noteAr;

  const FiqhTopic({
    required this.id,
    required this.titleEn,
    required this.titleAr,
    required this.introEn,
    required this.introAr,
    required this.points,
    required this.noteEn,
    required this.noteAr,
  });
}

const kFiqhTopics = <FiqhTopic>[
  FiqhTopic(
    id: 'purification',
    titleEn: 'Purification (Tahara)',
    titleAr: 'الطهارة',
    introEn:
        'Purity is the key to prayer: the Qur\'an links it to Allah\'s '
        'love and to forgiveness. Islamic law distinguishes ritual '
        'impurity (najasah on body, clothes or place) from the state '
        'of major/minor impurity lifted by wudu\' and ghusl.',
    introAr:
        'الطهارة مفتاح الصلاة؛ إذ يربطها القرآن بمحبة الله ومغفرته. '
        'وتميز الشريعة بين النجاسة (في البدن والثوب والمكان) وبين '
        'الحدث الأصغر والأكبر الذي يرفعه الوضوء والغسل.',
    points: [
      FiqhPoint(
        titleEn: 'The five prayers need wudu\'',
        titleAr: 'الوضوء شرط للصلاة',
        bodyEn:
          'Ablution is obligatory before prayer when in a state of '
          'minor impurity. What breaks it, in brief: toilet use, deep '
          'sleep, and loss of consciousness; touching one\'s private '
          'parts breaks it in the Shafi\'i school but not the Hanafi.',
        bodyAr:
          'الوضوء واجب للصلاة عند الحدث الأصغر. ونواقضه باختصار: قضاء '
          'الحاجة، والنوم المستغرق، وفقدان الوعي؛ ومس الفرج ينقضه عند '
          'الشافعية لا عند الحنفية.',
      ),
      FiqhPoint(
        titleEn: 'Ghusl is required after major impurity',
        titleAr: 'الغسل واجب من الحدث الأكبر',
        bodyEn:
          'Full-body washing (ghusl) is required after sexual '
          'emission or intercourse, after menstruation ends, and for '
          'the new Muslim. Intention plus water over the whole body '
          'fulfills it; order is recommended, not required.',
        bodyAr:
          'الغسل واجب بعد خروج المني أو الجماع، وبعد انتهاء الحيض، ولمن '
          'أسلم حديثًا. والنية مع تعميم الماء على البدن كافية؛ والترتيب '
          'مندوب لا واجب.',
      ),
      FiqhPoint(
        titleEn: 'Wiping over socks (khuffayn)',
        titleAr: 'المسح على الخفين',
        bodyEn:
          'Wearing leather socks (or thick socks per many contemporary '
          'scholars) over a complete wudu\', one may wipe over them '
          'instead of washing feet: one day and night for residents, '
          'three for travelers.',
        bodyAr:
          'من لبس الخفين (أو الجوارب السميكة عند كثير من المعاصرين) على '
          'طهارة كاملة، جاز له المسح عليهما بدل غسل القدمين: يومًا وليلة '
          'للمقيم، وثلاثة للمسافر.',
      ),
      FiqhPoint(
        titleEn: 'Dry ablution (tayammum)',
        titleAr: 'التيمم',
        bodyEn:
          'When water is unavailable or would cause harm, striking '
          'clean earth once and wiping face and hands replaces wudu\' '
          'for prayer — a mercy built into the law itself.',
        bodyAr:
          'عند فقدان الماء أو ضرره، يضرب المتيمم الأرض الطاهرة مرة '
          'ويمسح وجهه ويديه بدلًا من الوضوء للصلاة — رحمة مبنية في '
          'الشريعة نفسها.',
      ),
    ],
    noteEn:
        'Difference of opinion is normal here: madhhabs differ on '
        'details like touching women or bleeding breaking wudu\'. '
        'Follow one consistent school rather than mixing rulings '
        'conveniently (talfiq) without knowledge.',
    noteAr:
        'الاختلاف هنا طبيعي: تختلف المذاهب في تفاصيل كمسّ المرأة وخروج '
        'الدم ناقضًا للوضوء. فالتزم مذهبًا واحدًا باطراد بدل خلط الأحكام '
        'لراحة النفس دون علم (التلفيق).',
  ),
  FiqhTopic(
    id: 'prayer',
    titleEn: 'Prayer (Salah)',
    titleAr: 'الصلاة',
    introEn:
        'Five daily prayers are the pillar of Islam. Fiqh of salah '
        'covers conditions (purity, covering, entering time, facing '
        'qibla), the acts inside prayer, and what invalidates it.',
    introAr:
        'الصلوات الخمس عماد الإسلام. ويشمل فقه الصلاة شروطها (الطهارة '
        'والستر ودخول الوقت واستقبال القبلة) وأركانها داخلها وما '
        'يبطلها.',
    points: [
      FiqhPoint(
        titleEn: 'Prayers and their times',
        titleAr: 'الصلوات ومواقيتها',
        bodyEn:
          'Fajr (dawn), Dhuhr (midday), Asr (afternoon), Maghrib '
          '(sunset) and Isha (night) — each with a window from its '
          'start to the next prayer\'s time. Praying deliberately '
          'after the time without excuse is a major sin.',
        bodyAr:
          'الفجر والظهر والعصر والمغرب والعشاء — ولكل وقت من بدايته إلى '
          'دخول وقت الذي بعده. والصلاة متعمدًا بعد خروج الوقت بلا عذر '
          'كبيرة من الكبائر.',
      ),
      FiqhPoint(
        titleEn: 'The rak\'ah structure',
        titleAr: 'بنية الركعة',
        bodyEn:
          'Every rak\'ah includes standing recitation (at least '
          'al-Fatihah), bowing, and two prostrations. Fajr is 2 '
          'rak\'ahs, Dhuhr/Asr/Isha 4, Maghrib 3. The final sitting '
          'with tashahhud ends with tasleem (turning head right and '
          'left).',
        bodyAr:
          'كل ركعة تشمل قيامًا بالقراءة (الفاتحة على الأقل) وركوعًا '
          'وسجودتين. فالفجر ركعتان، والظهر والعصر والعشاء أربع، والمغرب '
          'ثلاث. والجلوس الأخير بالتشهد ينتهي بالتسليم يمينًا ويسارًا.',
      ),
      FiqhPoint(
        titleEn: 'Congregational prayer',
        titleAr: 'صلاة الجماعة',
        bodyEn:
          'Praying in congregation is obligatory for men in the '
          'Hanbali and many views, and a confirmed sunnah in the '
          'Hanafi and Shafi\'i schools; its reward is multiplied '
          '27 times over praying alone.',
        bodyAr:
          'صلاة الجماعة واجبة على الرجال عند الحنابلة وكثيرين، وسنة '
          'مؤكدة عند الحنفية والشافعية؛ وأجرها مضاعف 27 ضعفًا على صلاة '
          'المنفرد.',
      ),
      FiqhPoint(
        titleEn: 'Combining and shortening prayers',
        titleAr: 'الجمع والقصر',
        bodyEn:
          'Travelers shorten four-rak\'ah prayers to two (qasr). '
          'Joining two prayers (jam\') is permitted for travel, rain, '
          'illness and hardship per most schools — an ease the '
          'Prophet ﷺ practiced in Madinah without fear or rain.',
        bodyAr:
          'يقصر المسافر الرباعية ركعتين. والجمع بين الصلاتين جائز للسفر '
          'والمطر والمرض والمشقة عند الجمهور — رخصة فعلها النبي ﷺ في '
          'المدينة بلا خوف ولا مطر.',
      ),
    ],
    noteEn:
        'The famous difference: Malikis and Hanbalis permit combining '
        'for genuine need more broadly; Hanafis restrict jam\' to '
        'Arafat and Muzdalifah. Personal hardship cases are exactly '
        'what Ask a Scholar is for.',
    noteAr:
        'والخلاف المشهور: يوسّع المالكية والحنابلة الجمع عند الحاجة '
        'الحقيقية، ويحصره الحنفية في عرفة والمزدلفة. وحالات المشقة '
        'الشخصية هي بالضبط ما خُصص له «اسأل عالمًا».',
  ),
  FiqhTopic(
    id: 'zakat',
    titleEn: 'Zakat',
    titleAr: 'الزكاة',
    introEn:
        'Zakat is obligatory almsgiving: 2.5% of qualifying wealth '
        'held for a lunar year above the nisab threshold, paid to '
        'specific categories named in the Qur\'an (9:60).',
    introAr:
        'الزكاة صدقة واجبة: 2.5% من المال الزكوي الذي بلغ النصاب وحال '
        'عليه الحول القمري، وتُدفع للأصناف المذكورة في القرآن (التوبة: '
        '60).',
    points: [
      FiqhPoint(
        titleEn: 'Nisab thresholds',
        titleAr: 'أنصبة الزكاة',
        bodyEn:
          'Money and trade goods: nisab equals 85g of gold (or 595g '
          'silver). Crops: 5 awsuq (~653 kg). Livestock have their '
          'own table. Below nisab, no zakat is due — though voluntary '
          'charity is always welcome.',
        bodyAr:
          'المال وعروض التجارة: النصاب 85 غرامًا ذهبًا (أو 595 غرامًا '
          'فضة). والزروع: 5 أوسق (نحو 653 كغ). وللمواشي جدول خاص. ودون '
          'النصاب لا زكاة، والصدقة التطوعية مرغوبة دائمًا.',
      ),
      FiqhPoint(
        titleEn: 'What counts as zakatable wealth',
        titleAr: 'ما تجب فيه الزكاة',
        bodyEn:
          'Cash, bank balances, gold/silver, and trade inventory are '
          'the modern core. Personal items, a home you live in, and '
          'tools of trade are generally exempt. Salary is zakatable '
          'when saved above nisab for a year.',
        bodyAr:
          'النقود والأرصدة البنكية والذهب والفضة وعروض التجارة هي صُلب '
          'الزكاة المعاصرة. وتعفى الحاجيات الشخصية والمسكن وأدوات '
          'المهنة عمومًا. والراتب يزكَّى إذا بقي فوق النصاب حولًا كاملًا.',
      ),
      FiqhPoint(
        titleEn: 'Who receives zakat',
        titleAr: 'مصارف الزكاة',
        bodyEn:
          'The poor, the needy, those in debt, stranded travelers, and '
          'the other Qur\'anic categories of 9:60. Zakat may not be '
          'paid to one\'s spouse, direct ancestors or descendants '
          'when one is obliged to support them.',
        bodyAr:
          'الفقراء والمساكين والغارمون وابن السبيل وسائر أصناف آية '
          'التوبة 60. ولا تُدفع الزكاة للزوجة والأصول والفروع ممن تلزمك '
          'نفقتهم.',
      ),
      FiqhPoint(
        titleEn: 'Zakat al-Fitr',
        titleAr: 'زكاة الفطر',
        bodyEn:
          'One sa\' (~2.5–3 kg) of staple food per dependent, paid '
          'before the Eid prayer, purifies the fast of slips and feeds '
          'the poor on the feast day. Most scholars now permit paying '
          'its cash value.',
        bodyAr:
          'صاع (نحو 2.5–3 كغ) من قوت البلد عن كل مُعال، تُدفع قبل صلاة '
          'العيد، تطهر الصائم من اللغو وتُطعم الفقراء يوم العيد. ويجيز '
          'جمهور المعاصرين دفع قيمتها نقدًا.',
      ),
    ],
    noteEn:
        'The app\'s Zakat Calculator implements the nisab and 2.5% '
        'calculation. Gold-price fluctuation means the nisab in cash '
        'terms changes daily — check on the day you calculate.',
    noteAr:
        'تطبّق حاسبة الزكاة في التطبيق النصاب ونسبة 2.5%. وتقلّب سعر '
        'الذهب يعني أن النصاب النقدي يتغير يوميًا — فتأكد منه يوم '
        'الحساب.',
  ),
  FiqhTopic(
    id: 'fasting',
    titleEn: 'Fasting (Sawm)',
    titleAr: 'الصوم',
    introEn:
        'Fasting Ramadan — abstaining from food, drink and marital '
        'relations from dawn to sunset — is the fourth pillar. Fiqh '
        'covers who must fast, exemptions, and what breaks the fast.',
    introAr:
        'صوم رمضان — الإمساك عن الطعام والشراب والجماع من الفجر إلى '
        'الغروب — هو الركن الرابع. ويشمل فقهه من يجب عليه، وأصحاب '
        'الأعذار، وما يفسد الصوم.',
    points: [
      FiqhPoint(
        titleEn: 'Who must fast',
        titleAr: 'من يجب عليه الصوم',
        bodyEn:
          'Every adult, sane Muslim must fast Ramadan. Exempt are: '
          'the ill (who make up days when cured), travelers, the '
          'elderly unable to fast, and pregnant/nursing women who '
          'fear harm — each with make-up days or feeding the poor per '
          'school.',
        bodyAr:
          'كل مسلم بالغ عاقل يجب عليه صوم رمضان. ويُعفى: المريض (فيقضي '
          'متى شُفي)، والمسافر، والكبير العاجز، والحامل والمرضع خوفًا '
          'على أنفسهما أو أولادهما — بين القضاء والإطعام حسب المذهب.',
      ),
      FiqhPoint(
        titleEn: 'What breaks the fast',
        titleAr: 'ما يفسد الصوم',
        bodyEn:
          'Deliberate eating or drinking, intercourse, and inducing '
          'vomiting break the fast. Rinsing the mouth, kissing, '
          'injections, blood tests and most medical drops do not, per '
          'the majority of contemporary councils.',
        bodyAr:
          'الأكل والشرب عمدًا والجماع وتعمد القيء تفسد الصوم. ولا يفسده '
          'المضمضة والقبلة والإبر والتحاليل وأغلب القطرات الطبية عند '
          'جمهور المجامع المعاصرة.',
      ),
      FiqhPoint(
        titleEn: 'Make-up days and fidya',
        titleAr: 'القضاء والفدية',
        bodyEn:
          'Days missed for illness, travel or menstruation are made '
          'up before the next Ramadan. The permanently unable feed '
          'one poor person per day (fidya) instead of fasting.',
        bodyAr:
          'الأيام الفائتة لمرض أو سفر أو حيض تُقضى قبل رمضان التالي. '
          'والعاجز دائمًا يُطعم مسكينًا عن كل يوم (فدية) بدل الصوم.',
      ),
      FiqhPoint(
        titleEn: 'Voluntary fasts',
        titleAr: 'صوم التطوع',
        bodyEn:
          'Mondays and Thursdays, the white days (13th–15th of each '
          'Hijri month), Ashura (10th Muharram, with the 9th), and '
          'six days of Shawwal carry multiplied reward — Shawwal\'s '
          'six equal a full year with Ramadan.',
        bodyAr:
          'الاثنين والخميس، والأيام البيض (13–15 من كل شهر هجري)، وعاشوراء '
          '(10 محرم مع 9)، وستة من شوال لها أجر مضاعف — وستة شوال مع '
          'رمضان تعدل سنة كاملة.',
      ),
    ],
    noteEn:
        'Intent to fast is required in most schools (before dawn for '
        'Ramadan; in the Shafi\'i school even for voluntary fasts). '
        'Menstruation is the one excuse where fasting is forbidden, '
        'not merely allowed to skip.',
    noteAr:
        'النية شرط عند الجمهور (قبل الفجر في رمضان؛ وعند الشافعية حتى '
        'في صوم التطوع). والحيض هو العذر الوحيد الذي يُحرَّم فيه الصوم '
        'لا يُباح تركه فقط.',
  ),
  FiqhTopic(
    id: 'hajj',
    titleEn: 'Hajj & Umrah',
    titleAr: 'الحج والعمرة',
    introEn:
        'Hajj to Makkah once in a lifetime — for those able — reenacts '
        'the journey of Ibrahim, Hajar and Ismail. Its rites are '
        'fixed to appointed days and places in Dhu al-Hijjah.',
    introAr:
        'الحج إلى مكة مرة في العمر — لمن استطاع — يعيد رحلة إبراهيم '
        'وهاجر وإسماعيل. ومراسمه ثابتة في أيام وأماكن معلومة من ذي '
        'الحجة.',
    points: [
      FiqhPoint(
        titleEn: 'The pillars of Hajj',
        titleAr: 'أركان الحج',
        bodyEn:
          'Ihram with intention, standing at Arafat (the essence of '
          'Hajj), tawaf al-ifadah around the Ka\'bah, and sa\'i '
          'between Safa and Marwah. Omitting a pillar invalidates the '
          'Hajj; omitting a duty can be compensated by blood-sacrifice.',
        bodyAr:
          'الإحرام بالنية، والوقوف بعرفة (الحج عرفة)، وطواف الإفاضة حول '
          'الكعبة، والسعي بين الصفا والمروة. وترك الركن يبطل الحج، وترك '
          'الواجب يجبر به دم.',
      ),
      FiqhPoint(
        titleEn: 'Ihram restrictions',
        titleAr: 'محظورات الإحرام',
        bodyEn:
          'While in ihram: no perfume, no sewn garments for men, no '
          'cutting hair or nails, no hunting, no marital relations. '
          'Violations carry compensations scaled to the offense.',
        bodyAr:
          'في الإحرام: لا طيب، ولا مخيط للرجال، ولا حلق شعر ولا تقليم '
          'أظافر، ولا صيد، ولا جماع. والمخالفات عليها كفارات تناسب '
          'الجريمة.',
      ),
      FiqhPoint(
        titleEn: 'Umrah',
        titleAr: 'العمرة',
        bodyEn:
          'Umrah is tawaf, two rak\'ahs, and sa\'i — performable '
          'year-round. It is obligatory once per the Shafi\'i and '
          'Hanbali schools, and a confirmed sunnah for the other two.',
        bodyAr:
          'العمرة طواف وركعتان وسعي — وتؤدى في كل السنة. وهي واجبة مرة '
          'عند الشافعية والحنابلة، وسنة مؤكدة عند الجمهور الآخر.',
      ),
      FiqhPoint(
        titleEn: 'Who may delay Hajj',
        titleAr: 'من يجوز له تأخير الحج',
        bodyEn:
          'Istita\'ah (ability) covers health, safety and provision '
          'for dependents. One who can go but delays without excuse '
          'risks dying with a duty unmet; postponement for genuine '
          'hardship is excused.',
        bodyAr:
          'الاستطاعة تشمل الصحة والأمن والنفقة على العيال. ومن قدر على '
          'الحج وأخّره بلا عذر خاطر أن يموت وعليه فرض لم يؤدِّه؛ والتأخير '
          'للمشقة الحقيقية معذور.',
      ),
    ],
    noteEn:
        'Many details — rites order, stoning, farewell tawaf — differ '
        'in organization between schools. Follow the guidebook of '
        'your school or group rather than mixing sequences.',
    noteAr:
        'كثير من التفاصيل — ترتيب المناسك والرجم وطواف الوداع — تختلف '
        'بين المذاهب. فاتبع دليل مذهبك أو مجموعتك بدل خلط التتابعات.',
  ),
  FiqhTopic(
    id: 'marriage',
    titleEn: 'Marriage & Family (Nikah)',
    titleAr: 'النكاح والعائلة',
    introEn:
        'Marriage in Islam is a solemn covenant (mithaqan ghalizhan) '
        '— at once a contract with legal terms and an act of worship '
        'when entered with right intention.',
    introAr:
        'النكاح في الإسلام ميثاق غليظ — عقد بشروط شرعية وعبادة في الوقت '
        'نفسه متى قُصد به وجه الله.',
    points: [
      FiqhPoint(
        titleEn: 'Essentials of the contract',
        titleAr: 'أركان عقد النكاح',
        bodyEn:
          'Offer and acceptance in one sitting, a guardian (wali) per '
          'the majority, two witnesses, no permanent impediment '
          '(blood, milk or marital relation), and a specified mahr '
          '(dower) belonging to the wife.',
        bodyAr:
          'إيجاب وقبول في مجلس واحد، وولي عند الجمهور، وشاهدان، وانتفاء '
          'موانع التأبيد (النسب والرضاع والمصاهرة)، ومهر معلوم يعود للزوجة.',
      ),
      FiqhPoint(
        titleEn: 'Mahr and maintenance',
        titleAr: 'المهر والنفقة',
        bodyEn:
          'Mahr is the wife\'s right, prompt or deferred as agreed. '
          'The husband owes maintenance (nafaqah) — housing, food and '
          'clothing — according to his capacity, per Qur\'an 65:7.',
        bodyAr:
          'المهر حق للزوجة، معجّله ومؤجله حسب الاتفاق. وعلى الزوج نفقة '
          '(سكن وطعام وكسوة) بقدر طاقته، وفق آية الطلاق 65:7.',
      ),
      FiqhPoint(
        titleEn: 'Rights between spouses',
        titleAr: 'الحقوق المتبادلة',
        bodyEn:
          'Kind companionship (ma\'ruf), fidelity, and mutual mercy '
          'are the frame of Surah an-Nisa 19. Disputes go first to '
          'advisers from both families (4:35) before escalation.',
        bodyAr:
          'العشرة بالمعروف والوفاء والرحمة المتبادلة هي إطار آية النساء '
          '19. والخلاف يُرفع أولًا لحكمين من الأهلين (النساء 35) قبل '
          'التصعيد.',
      ),
      FiqhPoint(
        titleEn: 'Divorce (talaq) basics',
        titleAr: 'أصل الطلاق',
        bodyEn:
          'Talaq is lawful but the most disliked of permitted things. '
          'It must occur in a state of purity without intercourse '
          'that cycle (talaq al-sunnah), counts as one revocable '
          'divorce during \'iddah, and becomes final after the third.',
        bodyAr:
          'الطلاق حلال لكنه أبغض الحلال. ويقع في طهر لم يُجامع فيه '
          '(طلاق السنة)، ويُحسب طلقة رجعية واحدة في العدة، ويصير بائنًا '
          'بعد الثالثة.',
      ),
    ],
    noteEn:
        'Family law procedure (registration, custody, courts) is set '
        'by your country and varies widely. The religious ruling and '
        'the civil procedure must both be honored.',
    noteAr:
        'إجراءات قانون الأسرة (التسجيل والحضانة والمحاكم) يحددها بلدك '
        'وتختلف واسعًا. والحكم الشرعي والإجراء المدني كلاهما واجب '
        'المراعاة.',
  ),
  FiqhTopic(
    id: 'finance',
    titleEn: 'Business, Money & Riba',
    titleAr: 'المعاملات المالية والربا',
    introEn:
        'Islamic finance law aims at justice in exchange: no riba '
        '(usury/interest), no gambling (maysir), no excessive '
        'uncertainty (gharar), and wealth must be earned lawfully.',
    introAr:
        'يهدف فقه المعاملات إلى العدل في التبادل: لا ربا، ولا ميسر '
        '(قمار/يُسر)، ولا غرر فاحش، والمال يجب أن يكون كسبه حلالًا.',
    points: [
      FiqhPoint(
        titleEn: 'Riba is prohibited',
        titleAr: 'الربا محرم',
        bodyEn:
          'Allah has permitted trade and forbidden riba (2:275). '
          'Interest on loans, and unequal spot exchange of gold, '
          'silver and staple currencies, fall under riba rules in '
          'the majority view — hence Islamic banking\'s profit-share '
          'and asset-backed structures.',
        bodyAr:
          'أحل الله البيع وحرم الربا (البقرة 275). فالفوائد على القروض '
          'ومبادلة الذهب والفضة والعملات النقدية عند الجمهور تدخل في '
          'أحكام الربا — ومن هنا هياكل الصيرفة الإسلامية بالمشاركة '
          'والأصول الحقيقية.',
      ),
      FiqhPoint(
        titleEn: 'Lawful contracts',
        titleAr: 'العقود الجائزة',
        bodyEn:
          'Sale, hire (ijarah), partnership (mudarabah/musharakah) '
          'and commission (wakalah) are the backbone of lawful '
          'commerce. Conditions: clear object, known price, mutual '
          'consent, no stipulated benefit to a lender.',
        bodyAr:
          'البيع والإجارة والمضاربة والمشاركة والوكالة هي عماد التجارة '
          'الحلال. وشروطها: عين معلومة وثمن معلوم وتراضٍ، وانتفاء نفع '
          'مشروط للمُقرِض.',
      ),
      FiqhPoint(
        titleEn: 'Honesty in trade',
        titleAr: 'الأمانة في التجارة',
        bodyEn:
          'The truthful merchant is with the prophets and martyrs. '
          'Concealing defects, false advertising and weighing '
          'lightly are Qur\'anic crimes (Surah al-Mutaffifin) — not '
          'mere bad style.',
        bodyAr:
          'التاجر الصدوق مع النبيين والشهداء. وكتمان العيب والغش '
          'والإعلان الكاذب وتطفيف الكيل جرائم قرآنية (المطففين) — لا '
          'مجرد أسلوب سيء.',
      ),
      FiqhPoint(
        titleEn: 'Debts and zakat on wealth',
        titleAr: 'الديون وزكاة المال',
        bodyEn:
          'Debts are recorded in writing (the longest verse of the '
          'Qur\'an, 2:282, is about documenting loans). Repayment is '
          'a trust; delay by the able is injustice, and forgiving a '
          'debtor in hardship is charity upon charity.',
        bodyAr:
          'الديون تُكتَب موثقة (أطول آية في القرآن، البقرة 282، في توثيق '
          'الدَّين). والسداد أمانة؛ ومماطلة القادر ظلم، والإنظار للمعسر '
          'إحسان فوق إحسان.',
      ),
    ],
    noteEn:
        'Modern instruments — credit cards, mortgages, stock options, '
        'crypto — are debated among scholars. For personal products, '
        'ask a scholar with your actual contract in front of you.',
    noteAr:
        'الأدوات المعاصرة — بطاقات الائتمان والرهون وخيارات الأسهم '
        'والعملات المشفرة — محل خلاف بين العلماء. وللمنتجات الشخصية '
        'اسأل عالمًا وعقدك الفعلي بين يديك.',
  ),
  FiqhTopic(
    id: 'inheritance',
    titleEn: 'Inheritance (Miraath)',
    titleAr: 'الميراث',
    introEn:
        'Qur\'anic inheritance law (Surah an-Nisa 11–12, 176) assigns '
        'fixed shares to heirs and was among the first matters the '
        'Prophet ﷺ taught to be known and taught.',
    introAr:
        'شريعة الميراث القرآنية (النساء 11–12، 176) تقسّم للورثة '
        'أنصباء مقدّرة، وهي من أوائل ما علّم النبي ﷺ أن يُتعلَّم '
        'ويُعلَّم.',
    points: [
      FiqhPoint(
        titleEn: 'Fixed-share heirs',
        titleAr: 'أصحاب الفروض',
        bodyEn:
          'Sons and daughters, parents, spouses and half-siblings '
          'receive named fractions (1/2, 1/4, 1/8, 2/3, 1/3, 1/6). '
          'Example: with children, a husband gets 1/4, a wife 1/8, '
          'each parent 1/6 — the residue returns to sons and '
          'daughters, sons taking the share of two daughters.',
        bodyAr:
          'الأبناء والبنات والوالدان والزوجان والإخوة لغير أم لهم '
          'أنصباء مسماة (1/2، 1/4، 1/8، 2/3، 1/3، 1/6). فمع الأولاد: '
          'للزوج 1/4، وللزوجة 1/8، ولكل والد 1/6 — والباقي للذكور '
          'والإناث للذكر مثل حظ الأنثيين.',
      ),
      FiqhPoint(
        titleEn: 'Order of estate duties',
        titleAr: 'ترتيب الحقوق في التركة',
        bodyEn:
          'Before shares are divided: funeral expenses, then debts, '
          'then a valid bequest (wasiyya) up to one-third — never to '
          'an heir in the majority view — and only then distribution '
          'to heirs.',
        bodyAr:
          'قبل قسمة الأنصباء: مؤنة التجهيز، ثم الديون، ثم الوصية '
          'الصحيحة في حدود الثلث — ولا لوارث عند الجمهور — ثم التوزيع '
          'على الورثة.',
      ),
      FiqhPoint(
        titleEn: 'What blocks inheritance',
        titleAr: 'موانع الميراث',
        bodyEn:
          'Killing the deceased, slavery (historical), and difference '
          'of religion bar inheritance in the classical rules. A '
          'missing heir (e.g. an unborn child) has his share reserved '
          'until his situation is known.',
        bodyAr:
          'قتل المورِّث والرق (تاريخيًا) واختلاف الدين تمنع الإرث في '
          'الأحكام الكلاسيكية. وحصة الحمل تُحفظ حتى يعلم حاله.',
      ),
      FiqhPoint(
        titleEn: 'Family provision outside shares',
        titleAr: 'نفقة الأسرة خارج الأنصباء',
        bodyEn:
          'Inheritance law sits inside a wider system: parents and '
          'children owe each other maintenance in life, and a parent '
          'may make gifts and endowments (waqf) during health — with '
          'the waj\'h (registry) rules of each country.',
        bodyAr:
          'قانون الميراث جزء من منظومة أوسع: الوالدان والأولاد تلزمهم '
          'النفقة المتبادلة في الحياة، ويجوز للوالد الهبة والوقف في '
          'الصحة — وفق قواعد التسجيل في كل بلد.',
      ),
    ],
    noteEn:
        'Inheritance arithmetic (\'ilm al-fara\'id) is the most '
        'mathematical chapter of fiqh — estates with unusual '
        'combinations routinely need a specialist.',
    noteAr:
        'حساب الفرائض (\'علم الفرائض\') هو الباب الأكثر رياضية في '
        'الفقه — والتركات ذات التركيبات غير المعتادة تحتاج مختصًا '
        'بصورة روتينية.',
  ),
  FiqhTopic(
    id: 'food-dress',
    titleEn: 'Food, Drink & Dress',
    titleAr: 'الطعام والشراب واللباس',
    introEn:
        'Islam regulates what enters the body and how the body is '
        'presented: lawful (halal) and pure (tayyib) food, no alcohol '
        'or pork, modest dress for men and women.',
    introAr:
        'ينظم الإسلام ما يدخل البدن وكيف يظهر البدن: طعام حلال طيب، لا '
        'خمر ولا خنزير، ولباس محتشم للرجال والنساء.',
    points: [
      FiqhPoint(
        titleEn: 'Halal and haram foods',
        titleAr: 'الحلال والحرام من الأطعمة',
        bodyEn:
          'Prohibited: carrion, blood, pork, animals slaughtered in '
          'other than Allah\'s name, and intoxicants (5:3, 6:145). '
          'Lawful slaughter (dhabihah) requires Allah\'s name, a '
          'sharp blade and severing the throat vessels.',
        bodyAr:
          'المحرم: الميتة والدم ولحم الخنزير وما أُهلّ لغير الله '
          'والخمر (المائدة 3، الأنعام 145). والذبح الحلال يشترط اسم '
          'الله وآلة حادة وقطع الحلقوم والمريء.',
      ),
      FiqhPoint(
        titleEn: 'Alcohol and intoxicants',
        titleAr: 'الخمر والمخدرات',
        bodyEn:
          'Every intoxicant is prohibited, little or much, by the '
          'Prophet ﷺ saying "whatever intoxicates in large amount, its '
          'small amount is haram". This extends classically to '
          'hashish and modern narcotics.',
        bodyAr:
          'كل مسكر حرام قليله وكثيره، لقول النبي ﷺ: «ما أسكر كثيره '
          'فقليله حرام». ويشمل ذلك كلاسيكيًا الحشيش والمخدرات الحديثة.',
      ),
      FiqhPoint(
        titleEn: 'Modest dress',
        titleAr: 'الستر والحشمة',
        bodyEn:
          'Women cover all but face and hands per the majority (some '
          'schools include the niqab for face-covering as obligatory; '
          'others count it recommended). Men cover from navel to knee '
          'as a minimum, with silk and gold prohibited for them.',
        bodyAr:
          'تستر المرأة ما عدا الوجه والكفين عند الجمهور (وبعض المذاهب '
          'توجب النقاب)، والرجل ما بين السرة والركبة حدًا أدنى، ويحرم '
          'عليه الحرير والذهب.',
      ),
      FiqhPoint(
        titleEn: 'Eating etiquette',
        titleAr: 'آداب الطعام',
        bodyEn:
          'Say bismillah, eat with the right hand, from the nearer '
          'side, do not waste (7:31), and share food — "food for two '
          'suffices three" is a Prophetic teaching on barakah in '
          'sharing.',
        bodyAr:
          'يبدأ بالتسمية، ويأكل باليمين ومن الذي يليه، ولا يُسرف (الأعراف '
          '31)، ويشارك الطعام — «طعام الاثنين يكفي الثلاثة» تعليم نبوي '
          'في بركة المشاركة.',
      ),
    ],
    noteEn:
        'Certification standards for halal meat differ by country and '
        'certifier (hand slaughter, stunning, machine slaughter). '
        'Learn what your local market actually certifies.',
    noteAr:
        'معايير اعتماد اللحوم الحلال تختلف حسب البلد والجهة (الذبح اليدوي '
        'والصعق والذبح الآلي). فاعرف ما يعتمده سوقك المحلي فعلًا.',
  ),
];
