import 'package:flutter/material.dart';

/// One page of a children's story: a short bilingual text with a big
/// friendly icon to look at while reading aloud.
class StoryPage {
  const StoryPage({
    required this.textEn,
    required this.textAr,
    required this.icon,
  });

  final String textEn;
  final String textAr;
  final IconData icon;

  String text(bool isArabic) => isArabic ? textAr : textEn;
}

/// An interactive story for kids, told in a handful of short pages.
class KidsStory {
  const KidsStory({
    required this.id,
    required this.titleEn,
    required this.titleAr,
    required this.icon,
    required this.color,
    required this.pages,
  });

  final String id;
  final String titleEn;
  final String titleAr;
  final IconData icon;
  final Color color;
  final List<StoryPage> pages;

  String title(bool isArabic) => isArabic ? titleAr : titleEn;
}

/// Six short prophet stories retold for young children, one idea per
/// page so a grown-up can read along page by page.
const kKidsStories = <KidsStory>[
  KidsStory(
    id: 'yunus-fish',
    titleEn: 'Yunus and the Big Fish',
    titleAr: 'يونس والسمكة الكبيرة',
    icon: Icons.waves_rounded,
    color: Color(0xFF2E7D9B),
    pages: [
      StoryPage(
        textEn: 'Yunus was a prophet sent to a big city near the sea.',
        textAr: 'كان يونس نبيًّا أُرسل إلى مدينة كبيرة على البحر.',
        icon: Icons.waves_rounded,
      ),
      StoryPage(
        textEn:
            'He sailed away on a ship, but the ship stopped in the middle of the sea!',
        textAr: 'أبحر في سفينة، لكن السفينة توقفت في وسط البحر!',
        icon: Icons.directions_boat_rounded,
      ),
      StoryPage(
        textEn:
            'A huge fish swallowed Yunus, and inside its belly it was very dark.',
        textAr: 'ابتلع سمكٌ كبير يونس، وكان داخله مظلمًا جدًّا.',
        icon: Icons.dark_mode_rounded,
      ),
      StoryPage(
        textEn:
            'Inside the fish, Yunus prayed and asked Allah for help. Allah heard him!',
        textAr: 'داخل الحوت، دعا يونس الله طالبًا العون. فسمعه الله!',
        icon: Icons.favorite_rounded,
      ),
      StoryPage(
        textEn:
            'The fish put Yunus safely on the shore. He was free, and thanked Allah.',
        textAr: 'أخرج الحوت يونس بأمان إلى الشاطئ. فشكر يونسُ اللهَ.',
        icon: Icons.wb_sunny_outlined,
      ),
    ],
  ),
  KidsStory(
    id: 'musa-sea',
    titleEn: 'Musa and the Sea',
    titleAr: 'موسى والبحر',
    icon: Icons.waves_rounded,
    color: Color(0xFF3E7C59),
    pages: [
      StoryPage(
        textEn: 'Musa led his people away from Pharaoh, who was mean to them.',
        textAr: 'قاد موسى قومه بعيدًا عن فرعون الذي كان ظالمًا لهم.',
        icon: Icons.people_rounded,
      ),
      StoryPage(
        textEn:
            "Soon they reached the Red Sea. Behind them, Pharaoh's army was coming fast!",
        textAr: 'وصل القوم إلى البحر الأحمر. وخلفهم كان جيش فرعون قادمًا بسرعة!',
        icon: Icons.waves_rounded,
      ),
      StoryPage(
        textEn:
            'Musa raised his stick and trusted Allah. Splash! The sea split into two!',
        textAr: 'رفع موسى عصاه ووثق بالله. انشقّ البحر إلى طريقين!',
        icon: Icons.back_hand_rounded,
      ),
      StoryPage(
        textEn:
            'The people walked through the middle on dry ground, with water like mountains on both sides.',
        textAr: 'مشى القوم في الوسط على أرض جافة، والماء كالجبال على الجانبين.',
        icon: Icons.terrain_rounded,
      ),
      StoryPage(
        textEn:
            "Pharaoh's army followed — but the water closed over them. Musa's people were safe!",
        textAr: 'تبعهم جيش فرعون — لكن الماء عاد وغطّاهم. وكان قوم موسى في أمان!',
        icon: Icons.water_rounded,
      ),
    ],
  ),
  KidsStory(
    id: 'ibrahim-stars',
    titleEn: 'Ibrahim and the Stars',
    titleAr: 'إبراهيم والنجوم',
    icon: Icons.star_rounded,
    color: Color(0xFF5B5BD6),
    pages: [
      StoryPage(
        textEn: 'One night, Ibrahim looked at the sky and saw a bright star.',
        textAr: 'في إحدى الليالي، نظر إبراهيم إلى السماء فرأى نجمًا ساطعًا.',
        icon: Icons.star_rounded,
      ),
      StoryPage(
        textEn:
            'Then the moon rose. But Ibrahim knew Allah is greater than all of them.',
        textAr: 'ثم طلع القمر. لكن إبراهيم علم أن الله أعظم منهم جميعًا.',
        icon: Icons.dark_mode_rounded,
      ),
      StoryPage(
        textEn:
            "When the sun rose, Ibrahim smiled. 'Allah made the sun, the moon and the stars!'",
        textAr: 'عندما أشرقت الشمس، ابتسم إبراهيم. «الله خلق الشمس والقمر والنجوم!»',
        icon: Icons.wb_sunny_outlined,
      ),
      StoryPage(
        textEn: 'Ibrahim built the Kaaba in Makkah — a house of prayer for Allah.',
        textAr: 'بنى إبراهيم الكعبة في مكة — بيتًا للصلاة لله.',
        icon: Icons.mosque_rounded,
      ),
      StoryPage(
        textEn: "'Allah is my Lord, and I love Him most of all.' — Ibrahim, the friend of Allah.",
        textAr: '«الله ربي، وأحبه فوق كل شيء.» — إبراهيم خليل الله.',
        icon: Icons.favorite_rounded,
      ),
    ],
  ),
  KidsStory(
    id: 'nuh-ark',
    titleEn: 'Nuh and the Ark',
    titleAr: 'نوح والسفينة',
    icon: Icons.directions_boat_rounded,
    color: Color(0xFF7A5C2E),
    pages: [
      StoryPage(
        textEn: "Allah told Nuh: 'Build a big boat!' Rain was coming.",
        textAr: 'قال الله لنوح: «اصنع سفينة كبيرة!» فالمطر قادم.',
        icon: Icons.water_drop_rounded,
      ),
      StoryPage(
        textEn: 'Nuh hammered wood, plank by plank, even though people laughed.',
        textAr: 'طرق نوح الخشب لوحًا بعد لوح، رغم ضحك الناس.',
        icon: Icons.build_rounded,
      ),
      StoryPage(
        textEn:
            'Two by two, the animals climbed aboard — elephants, sheep, birds and more!',
        textAr: 'اثنين اثنين صعدت الحيوانات إلى السفينة — فيلةٌ وأغنامٌ وطيورٌ وغيرها!',
        icon: Icons.pets_rounded,
      ),
      StoryPage(
        textEn: 'Rain fell and rivers rose, higher and higher. The boat floated safely.',
        textAr: 'هطل المطر وارتفعت الأنهار أعلى فأعلى. وطفت السفينة بأمان.',
        icon: Icons.waves_rounded,
      ),
      StoryPage(
        textEn:
            "At last the water went down. Nuh's family stepped out and thanked Allah.",
        textAr: 'وأخيرًا انحسر الماء. فخرجت أسرة نوح وشكروا الله.',
        icon: Icons.wb_sunny_outlined,
      ),
    ],
  ),
  KidsStory(
    id: 'maryam-gift',
    titleEn: 'Maryam and Baby Isa',
    titleAr: 'مريم والطفل عيسى',
    icon: Icons.favorite_rounded,
    color: Color(0xFFB0528A),
    pages: [
      StoryPage(
        textEn: 'Maryam was a kind girl who loved praying in the mosque.',
        textAr: 'كانت مريم فتاة طيبة تحب الصلاة في المسجد.',
        icon: Icons.favorite_rounded,
      ),
      StoryPage(
        textEn:
            'An angel came to her with good news: she would have a baby named Isa.',
        textAr: 'جاءها ملك ببشرى سارة: سيكون لها طفل اسمه عيسى.',
        icon: Icons.star_rounded,
      ),
      StoryPage(
        textEn: 'Baby Isa was a gift from Allah, born to Maryam in a special way.',
        textAr: 'كان الطفل عيسى هدية من الله، وُلد لمريم بطريقة خاصة.',
        icon: Icons.favorite_border_rounded,
      ),
      StoryPage(
        textEn: "Isa grew up wise and kind, speaking to people about Allah's love.",
        textAr: 'كبر عيسى حكيمًا لطيفًا، يخاطب الناس بمحبة الله.',
        icon: Icons.menu_book_rounded,
      ),
      StoryPage(
        textEn: 'Maryam thanked Allah every day for His wonderful gifts.',
        textAr: 'شكرت مريم الله كل يوم على هداياه الرائعة.',
        icon: Icons.wb_sunny_outlined,
      ),
    ],
  ),
  KidsStory(
    id: 'prophet-kindness',
    titleEn: "The Prophet's Kindness",
    titleAr: 'لطف النبي ﷺ',
    icon: Icons.volunteer_activism_rounded,
    color: Color(0xFF2E8B72),
    pages: [
      StoryPage(
        textEn:
            'The Prophet Muhammad ﷺ loved sharing food with everyone, neighbors and guests alike.',
        textAr: 'كان النبي محمد ﷺ يحب مشاركة الطعام مع الجميع، الجيران والضيوف.',
        icon: Icons.eco,
      ),
      StoryPage(
        textEn: 'One day a poor man came with nothing. The Prophet shared his dates with him.',
        textAr: 'جاء رجل فقير يومًا بلا شيء. فشاركه النبي ﷺ تمره.',
        icon: Icons.restaurant_rounded,
      ),
      StoryPage(
        textEn: 'Everyone had enough, and the man left smiling with a happy heart.',
        textAr: 'كفى الجميع، وغادر الرجل مبتسمًا بقلب سعيد.',
        icon: Icons.people_rounded,
      ),
      StoryPage(
        textEn: 'Sharing makes food taste sweeter and hearts feel warmer.',
        textAr: 'المشاركة تجعل الطعم أحلى والقلوب أدفأ.',
        icon: Icons.volunteer_activism_rounded,
      ),
      StoryPage(
        textEn: "Let's be kind every day, just like our Prophet ﷺ!",
        textAr: 'لنكن لطفاء كل يوم، كما كان نبينا ﷺ!',
        icon: Icons.favorite_rounded,
      ),
    ],
  ),
];
