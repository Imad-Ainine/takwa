import 'package:flutter/material.dart';

/// Which part of the lesson a step belongs to.
enum NamazPhase { wudu, salah }

class NamazStep {
  const NamazStep({
    required this.id,
    required this.phase,
    required this.titleEn,
    required this.titleAr,
    required this.descriptionEn,
    required this.descriptionAr,
    required this.icon,
  });

  final String id;
  final NamazPhase phase;
  final String titleEn;
  final String titleAr;
  final String descriptionEn;
  final String descriptionAr;
  final IconData icon;

  String title(bool isArabic) => isArabic ? titleAr : titleEn;
  String description(bool isArabic) =>
      isArabic ? descriptionAr : descriptionEn;
}

/// Step-by-step Wudu then Salah, written for children learning to
/// pray — one action per step, in the order it is performed.
const kNamazSteps = <NamazStep>[
  // ── Wudu ──
  NamazStep(
    id: 'wudu-hands',
    phase: NamazPhase.wudu,
    titleEn: 'Wash your hands',
    titleAr: 'اغسل يديك',
    descriptionEn: 'Start with Bismillah and wash both hands three times.',
    descriptionAr: 'ابدأ ببسم الله واغسل يديك ثلاث مرات.',
    icon: Icons.water_drop_rounded,
  ),
  NamazStep(
    id: 'wudu-mouth',
    phase: NamazPhase.wudu,
    titleEn: 'Rinse your mouth',
    titleAr: 'تمضمض',
    descriptionEn: 'Take water in your mouth and rinse well, three times.',
    descriptionAr: 'خذ الماء في فمك وتمضمض جيدًا ثلاث مرات.',
    icon: Icons.sentiment_satisfied_rounded,
  ),
  NamazStep(
    id: 'wudu-nose',
    phase: NamazPhase.wudu,
    titleEn: 'Sniff water into your nose',
    titleAr: 'استنشق الماء',
    descriptionEn: 'Sniff a little water gently into your nose and blow it out, three times.',
    descriptionAr: 'استنشق قليلًا من الماء بلطف في أنفك وانثره، ثلاث مرات.',
    icon: Icons.air_rounded,
  ),
  NamazStep(
    id: 'wudu-face',
    phase: NamazPhase.wudu,
    titleEn: 'Wash your face',
    titleAr: 'اغسل وجهك',
    descriptionEn: 'Wash your whole face three times, from forehead to chin.',
    descriptionAr: 'اغسل وجهك كاملًا ثلاث مرات من الجبهة إلى الذقن.',
    icon: Icons.face_rounded,
  ),
  NamazStep(
    id: 'wudu-arms',
    phase: NamazPhase.wudu,
    titleEn: 'Wash your arms',
    titleAr: 'اغسل ذراعيك',
    descriptionEn: 'Wash your right arm then left arm up to the elbows, three times.',
    descriptionAr: 'اغسل ذراعك الأيمن ثم الأيسر حتى المرفقين، ثلاث مرات.',
    icon: Icons.back_hand_rounded,
  ),
  NamazStep(
    id: 'wudu-head',
    phase: NamazPhase.wudu,
    titleEn: 'Wipe your head and ears',
    titleAr: 'امسح رأسك وأذنيك',
    descriptionEn: 'With wet hands, wipe your head once and your ears with your fingers.',
    descriptionAr: 'بأيدٍ مبللة امسح رأسك مرة واحدة وأذنيك بأصابعك.',
    icon: Icons.person_rounded,
  ),
  NamazStep(
    id: 'wudu-feet',
    phase: NamazPhase.wudu,
    titleEn: 'Wash your feet',
    titleAr: 'اغسل قدميك',
    descriptionEn: 'Wash your right foot then left foot up to the ankles, three times.',
    descriptionAr: 'اغسل قدمك اليمنى ثم اليسرى حتى الكعبين، ثلاث مرات.',
    icon: Icons.water_rounded,
  ),
  // ── Salah ──
  NamazStep(
    id: 'prayer-qibla',
    phase: NamazPhase.salah,
    titleEn: 'Face the Qibla',
    titleAr: 'استقبل القبلة',
    descriptionEn:
        'Stand facing Makkah, feet shoulder-width apart, looking down humbly.',
    descriptionAr: 'قف باتجاه مكة، قدماك بعرض الكتفين، وناظراك للأسفل بتواضع.',
    icon: Icons.mosque_rounded,
  ),
  NamazStep(
    id: 'prayer-takbir',
    phase: NamazPhase.salah,
    titleEn: 'Say Takbir',
    titleAr: 'قل التكبير',
    descriptionEn:
        'Raise your hands by your ears and say: Allahu Akbar — Allah is the Greatest!',
    descriptionAr: 'ارفع يديك بمحاذاة أذنيك وقل: الله أكبر!',
    icon: Icons.back_hand_rounded,
  ),
  NamazStep(
    id: 'prayer-fatiha',
    phase: NamazPhase.salah,
    titleEn: 'Recite Al-Fatiha',
    titleAr: 'اقرأ الفاتحة',
    descriptionEn:
        'Place your right hand over your left and recite Al-Fatiha quietly.',
    descriptionAr: 'ضع يدك اليمنى على اليسرى واقرأ الفاتحة بهدوء.',
    icon: Icons.menu_book_rounded,
  ),
  NamazStep(
    id: 'prayer-ruku',
    phase: NamazPhase.salah,
    titleEn: "Bow (Ruku')",
    titleAr: 'اركع',
    descriptionEn:
        "Bow from the waist, hands on your knees, and say: Subhana Rabbiyal-Azim — Glory to my Lord the Great.",
    descriptionAr: 'اركع من الخصر، يداك على ركبتيك، وقل: سبحان ربي العظيم.',
    icon: Icons.self_improvement_rounded,
  ),
  NamazStep(
    id: 'prayer-sujood',
    phase: NamazPhase.salah,
    titleEn: "Prostrate (Sujood)",
    titleAr: 'اسجد',
    descriptionEn:
        "Go down on your knees with your forehead on the ground, and say: Subhana Rabbiyal-A'la — Glory to my Lord the Most High.",
    descriptionAr: 'انزل على ركبتيك جاعلًا جبهتك على الأرض، وقل: سبحان ربي الأعلى.',
    icon: Icons.arrow_downward_rounded,
  ),
  NamazStep(
    id: 'prayer-sit',
    phase: NamazPhase.salah,
    titleEn: 'Sit and recite Tashahhud',
    titleAr: 'اجلس واقرأ التشهد',
    descriptionEn: 'Sit for a moment and recite the Tashahhud quietly.',
    descriptionAr: 'اجلس لحظة واقرأ التشهد بهدوء.',
    icon: Icons.self_improvement_rounded,
  ),
  NamazStep(
    id: 'prayer-salam',
    phase: NamazPhase.salah,
    titleEn: 'End with Tasleem',
    titleAr: 'اختتم بالتسليم',
    descriptionEn:
        'Turn your head to the right, then left, saying: Assalamu alaikum — peace be upon you!',
    descriptionAr: 'أدر رأسك يمينًا ثم يسارًا قائلًا: السلام عليكم!',
    icon: Icons.waving_hand_rounded,
  ),
];
