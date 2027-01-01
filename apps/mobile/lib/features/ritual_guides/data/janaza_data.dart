import 'guide_models.dart';

/// Janaza (funeral) guide: what to do from the approach of death
/// through washing and shrouding, the funeral prayer with its four
/// Takbirs and du'as, burial, and condolences. Presented as a calm,
/// respectful checklist for the family member who must arrange
/// things quickly in a hard moment.
const kJanazaGuide = Guide(
  id: 'janaza',
  titleEn: 'Janaza (Funeral Guide)',
  titleAr: 'الجنازة',
  subtitleEn: 'Washing, shrouding, the funeral prayer and burial \u2014 with dignity',
  subtitleAr: 'الغسل والكفن وصلاة الجنازة والدفن \u2014 بوقار وطمأنينة',
  assetId: 'family-visit',
  steps: [
    GuideStep(
      id: 'janaza-approach',
      titleEn: 'When Death Approaches',
      titleAr: 'عند اقتراب الموت',
      descriptionEn:
          'Be present, calm and gentle. Prompt the dying person softly to say "La ilaha illallah" (there is no god but Allah) \u2014 not nagging, just reminding, for "whoever\u2019s last words are La ilaha illallah will enter Paradise." When death occurs: gently close the eyes, bind the jaw closed, cover the body, and supplicate for the deceased \u2014 the angels say Ameen to the family\u2019s du\u2019a. Notify close family promptly and begin arrangements without delay; hastening the funeral is from the Sunnah.',
      descriptionAr:
          'كُن حاضرًا بهدوء ولطف. ولقّن المحتضر بلطف قول «لا إله إلا الله» \u2014 دون إلحاح، لمجرد التذكير، فـ«من كان آخر كلامه لا إله إلا الله دخل الجنة». وعند وقوع الوفاة: أغمض العينين برفق، واربط الفك، وغطِّ الجسد، وادعُ للميت \u2014 فالملائكة تؤمّن على دعاء الأهل. وأخبر الأقارب بسرعة وابدأ الترتيبات دون تأخير؛ فتعجيل الجنازة من السنة.',
      tipEn:
          'Only the closest family need be present at this moment; protect the deceased\u2019s privacy and the family\u2019s composure.',
      tipAr: 'يكفي حضور الأقربين في هذه اللحظة؛ وحافِظ على خصوصية الميت وسكينة الأهل.',
    ),
    GuideStep(
      id: 'janaza-ghusl',
      titleEn: 'Washing the Deceased (Ghusl)',
      titleAr: 'غسل الميت',
      descriptionEn:
          'The dead are washed by a trusted person of the same gender (spouse may wash the other), ideally a close relative who knows the rulings, in a private place. With gloves and covering the private parts: wash an odd number of times (3, 5 or 7) with water and sidr (lotus leaves) or soap, wiping each side, and put camphor in the final wash. Be gentle and conceal faults \u2014 dealing with the dead is an amanah (trust).',
      descriptionAr:
          'يُغسّل الميت على يد شخص موثوق من جنسه (ويجوز للزوج غسل زوجته والعكس)، ويُفضّل قريب يعرف الأحكام، في مكان خاص. وبقفازين مع ستر العورة: يُغسل عددًا وتريًا (٣ أو ٥ أو ٧) بالماء والسدر أو الصابون، مع مسح كل جانب، ويُوضع الكافور في الغسلة الأخيرة. وارفق وتجاوز عن العيوب \u2014 فالتعامل مع الميت أمانة.',
      tipEn:
          'If a person died in Ihram for Hajj/Umrah, do not perfume him or cover his head/face \u2014 he will be resurrected in his Ihram reciting the Talbiyah.',
      tipAr:
          'ومن مات محرمًا بحج أو عمرة فلا تُطيّبه ولا تُغطِّ رأسه ووجهه \u2014 فإنه يُبعث يوم القيامة ملبيًا.',
    ),
    GuideStep(
      id: 'janaza-kafan',
      titleEn: 'Shrouding (Kafan)',
      titleAr: 'تكفين الميت',
      descriptionEn:
          'Shroud promptly in clean, modest cloth: for a man, three pieces (wrap, shirt and loincloth) or one full covering; for a woman, five pieces including a head covering and chest cloth. Perfume the body and shroud lightly with oud or musk, comb the hair gently (women\u2019s hair is braided into three plaits placed behind her). Cover the face of a man and the whole body of a woman as prescribed, then tie the shroud gently.',
      descriptionAr:
          'كفّنه سريعًا في ثياب نظيفة محتشمة: للرجل ثلاث قطع (لفافة وقميص وإزار) أو ثوب كامل، وللمرأة خمس قطع منها خمار ولفافة للصدر. وطيّب الجسد والكفن بخفة بالعود أو المسك، ومشّط الشعر برفق (ويُضفَر شعر المرأة ثلاث ضفائر خلفها). وغطِّ وجه الرجل وجسد المرأة كله كما شُرع، ثم اربط الكفن برفق.',
      tipEn:
          'The shroud is simple, unstitched cloth \u2014 the point is dignity and cleanliness, not expense. The deceased\u2019s debts, however, must be settled (see the farewell step).',
      tipAr: 'الكفن قماش بسيط غير مخيّط \u2014 والمقصود الستر والنظافة لا المغالاة. أما ديون الميت فلا بد من قضائها.',
    ),
    GuideStep(
      id: 'janaza-prayer',
      titleEn: 'The Funeral Prayer \u2014 Four Takbirs',
      titleAr: 'صلاة الجنازة \u2014 أربع تكبيرات',
      descriptionEn:
          'The Janaza prayer is prayed standing, in rows, without bowing or prostration. Intend the prayer, raise hands with the first Takbir ("Allahu Akbar") and quietly recite Al-Fatiha. Second Takbir: send the Ibrahimiyyah blessings on the Prophet \ufdfa (as in the Salah guide). Third Takbir: make du\u2019a for the deceased with the words below (adjusting "him/he" for a woman). Fourth Takbir: a short du\u2019a, then end with Taslim to the right (and, in many mosques, the left). No adhan, no iqamah, no rak\u2019ahs \u2014 it is a pure du\u2019a prayer for the dead.',
      descriptionAr:
          'تُصلّى صلاة الجنازة قيامًا في صفوف، دون ركوع ولا سجود. انوِ الصلاة، وارفع يديك مع التكبيرة الأولى («الله أكبر») واقرأ الفاتحة سرًا. التكبيرة الثانية: الصلاة الإبراهيمية على النبي ﷺ (كما في دليل الصلاة). الثالثة: ادعُ للميت بما يأتي (بتغيير الضمير للمرأة). الرابعة: دعاء قصير، ثم التسليم يمينًا (ويسارًا عند كثير من المساجد). لا أذان ولا إقامة ولا ركعات \u2014 بل هي دعاء خالص للميت.',
      duaArabic:
          'اللَّهُمَّ اغْفِرْ لَهُ وَارْحَمْهُ، وَعَافِهِ وَاعْفُ عَنْهُ، وَأَكْرِمْ نُزُلَهُ، وَوَسِّعْ مُدْخَلَهُ، وَاغْسِلْهُ بِالْمَاءِ وَالثَّلْجِ وَالْبَرَدِ، وَنَقِّهِ مِنَ الْخَطَايَا كَمَا يُنَقَّى الثَّوْبُ الْأَبْيَضُ مِنَ الدَّنَسِ، وَأَبْدِلْهُ دَارًا خَيْرًا مِنْ دَارِهِ، وَأَهْلًا خَيْرًا مِنْ أَهْلِهِ، وَقِهِ فِتْنَةَ الْقَبْرِ وَعَذَابَ النَّارِ',
      duaTransliteration:
          'Allahummaghfir lahu warhamhu, wa \u2019afihi wa\u2019fu \u2019anhu, wa akrim nuzulahu, wa wassi\u2019 mudkhalah, waghsilhu bil-ma\u2019i wath-thalji wal-barad, wa naqqihi minal-khataya kama yunaqqath-thawbul-abyadu minad-danas, wa abdilhu daran khayran min darih, wa ahlan khayran min ahlih, wa qihi fitnatal-qabri wa \u2019adhab an-nar',
      duaTranslationEn:
          'O Allah, forgive him and have mercy on him, pardon him and be pleased with him. Honor his reception, widen his entry, wash him with water, snow and hail, cleanse him of sins as a white garment is cleansed of dirt. Exchange for him a home better than his home and a family better than his family, and shield him from the trial of the grave and the punishment of the Fire.',
      duaTranslationAr:
          'اللهم اغفر له وارحمه، وعافه واعف عنه، وأكرم نزله، ووسع مدخله، واغسله بالماء والثلج والبرد، ونقه من الخطايا كما ينقى الثوب الأبيض من الدنس، وأبدله دارًا خيرًا من داره، وأهلًا خيرًا من أهله، وقه فتنة القبر وعذاب النار.',
      tipEn:
          'For a woman say "ighfir laha... irhamha... abdilha..." (feminine endings). The prayer is fard kifayah \u2014 if any group of Muslims prays it, the duty is lifted from the rest; attending still earns great reward.',
      tipAr:
          'وللمرأة قل «اغفر لها، ارحمها، أبدلها» بصيغة التأنيث. والصلاة فرض كفاية \u2014 إن صلّاها جماعة من المسلمين سقطت عن الباقين؛ وحضورها فيه أجر عظيم.',
      assetId: 'jamaah',
    ),
    GuideStep(
      id: 'janaza-burial',
      titleEn: 'Carrying and Burial',
      titleAr: 'حمل الجنازة والدفن',
      descriptionEn:
          'Hasten with the bier, walking (carrying is Sunnah; riding is permitted for need). At the grave: lower the body gently, lying on the right side facing the Qiblah, loosen the shroud ties, and fill the grave \u2014 each person may cast three handfuls of soil. Level the grave modestly (a hand\u2019s height mound is fine), sprinkle water, and place stones if needed. Avoid building over graves, decorating them, or sitting/walking on them disrespectfully.',
      descriptionAr:
          'أسرع بالجنازة ماشيًا (وحملها سنة؛ والركوب جائز عند الحاجة). وعند القبر: أنزل الجسد برفق، مستلقيًا على جنبه الأيمن مستقبل القبلة، وحُلّ عقد الكفن، واهل التراب \u2014 ويجوز لكل حاضر حفنة ثلاث مرات. وسوِّ القبر باعتدال (نحو شبر)، وانضح ماءً، وضع حصى عند الحاجة. وتجنّب البناء على القبور وتزويقها والجلوس عليها والمشي فوقها بلا احترام.',
      tipEn:
          'Standing a little after burial to pray for the deceased\u2019s steadfastness is from the Sunnah \u2014 the deceased is being questioned in the grave at that moment.',
      tipAr:
          'الوقوف قليلًا بعد الدفن للدعاء للميت بالتثبيت من السنة \u2014 فالميت يُسأل في قبره في تلك اللحظة.',
    ),
    GuideStep(
      id: 'janaza-after',
      titleEn: 'Condolences, Debts and Charity',
      titleAr: 'العزاء والديون والصدقة',
      descriptionEn:
          'Offer condolences simply and sincerely \u2014 "May Allah reward you and grant patience" \u2014 without burdening the family with hosting or wailing; neighbors may prepare food for them, as the Prophet \ufdfa instructed. Settle the deceased\u2019s debts and unpaid obligations (vows, expiations, missed fasts by feeding the poor per scholarly guidance) before distributing any inheritance. Give charity on their behalf and keep making du\u2019a for them \u2014 a righteous deed a person leaves behind continues to benefit them.',
      descriptionAr:
          'قدّم العزاء ببساطة وإخلاص \u2014 «أعظم الله أجركم وأحسن عزاءكم» \u2014 دون إثقال الأهل بضيافة أو نياحة؛ ويُسنّ للجيران إعداد الطعام لهم كما أمر النبي ﷺ. واقضِ ديون الميت والتزاماته (النذور والكفارات وقضاء الصوم بإطعام المساكين حسب توجيه أهل العلم) قبل قسمة التركة. وتصدّق عنه وأكثر الدعاء له \u2014 فالعمل الصالح الذي يتركه الإنسان يستمر نفعه له.',
      tipEn:
          'Grief is natural and permitted; wailing, tearing garments and loud lamentation are not. Patience and du\u2019a are the family\u2019s greatest support.',
      tipAr: 'الحزن طبيعي وجائز؛ أما النياحة وتمزيق الثياب ورفع الصوت فغير جائزة. والصبر والدعاء أعظم عون للأهل.',
      assetId: 'family-visit',
    ),
  ],
);
