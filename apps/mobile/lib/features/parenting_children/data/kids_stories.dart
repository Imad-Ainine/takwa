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
  final String icon;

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
  final String icon;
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
    icon: 'water-conservation',
    color: Color(0xFF2E7D9B),
    pages: [
      StoryPage(
        textEn: 'Yunus was a prophet sent to a big city near the sea.',
        textAr: 'كان يونس نبيًّا أُرسل إلى مدينة كبيرة على البحر.',
        icon: 'water-conservation',
      ),
      StoryPage(
        textEn:
            'He sailed away on a ship, but the ship stopped in the middle of the sea!',
        textAr: 'أبحر في سفينة، لكن السفينة توقفت في وسط البحر!',
        icon: 'travel-dua',
      ),
      StoryPage(
        textEn:
            'A huge fish swallowed Yunus, and inside its belly it was very dark.',
        textAr: 'ابتلع سمكٌ كبير يونس، وكان داخله مظلمًا جدًّا.',
        icon: 'tahajjud',
      ),
      StoryPage(
        textEn:
            'Inside the fish, Yunus prayed and asked Allah for help. Allah heard him!',
        textAr: 'داخل الحوت، دعا يونس الله طالبًا العون. فسمعه الله!',
        icon: 'caring-for-parents',
      ),
      StoryPage(
        textEn:
            'The fish put Yunus safely on the shore. He was free, and thanked Allah.',
        textAr: 'أخرج الحوت يونس بأمان إلى الشاطئ. فشكر يونسُ اللهَ.',
        icon: 'sunrise',
      ),
    ],
  ),
  KidsStory(
    id: 'musa-sea',
    titleEn: 'Musa and the Sea',
    titleAr: 'موسى والبحر',
    icon: 'water-conservation',
    color: Color(0xFF3E7C59),
    pages: [
      StoryPage(
        textEn: 'Musa led his people away from Pharaoh, who was mean to them.',
        textAr: 'قاد موسى قومه بعيدًا عن فرعون الذي كان ظالمًا لهم.',
        icon: 'jamaah',
      ),
      StoryPage(
        textEn:
            "Soon they reached the Red Sea. Behind them, Pharaoh's army was coming fast!",
        textAr: 'وصل القوم إلى البحر الأحمر. وخلفهم كان جيش فرعون قادمًا بسرعة!',
        icon: 'water-conservation',
      ),
      StoryPage(
        textEn:
            'Musa raised his stick and trusted Allah. Splash! The sea split into two!',
        textAr: 'رفع موسى عصاه ووثق بالله. انشقّ البحر إلى طريقين!',
        icon: 'hands-placement',
      ),
      StoryPage(
        textEn:
            'The people walked through the middle on dry ground, with water like mountains on both sides.',
        textAr: 'مشى القوم في الوسط على أرض جافة، والماء كالجبال على الجانبين.',
        icon: 'arafat',
      ),
      StoryPage(
        textEn:
            "Pharaoh's army followed — but the water closed over them. Musa's people were safe!",
        textAr: 'تبعهم جيش فرعون — لكن الماء عاد وغطّاهم. وكان قوم موسى في أمان!',
        icon: 'water-glass',
      ),
    ],
  ),
  KidsStory(
    id: 'ibrahim-stars',
    titleEn: 'Ibrahim and the Stars',
    titleAr: 'إبراهيم والنجوم',
    icon: 'geometric-star',
    color: Color(0xFF5B5BD6),
    pages: [
      StoryPage(
        textEn: 'One night, Ibrahim looked at the sky and saw a bright star.',
        textAr: 'في إحدى الليالي، نظر إبراهيم إلى السماء فرأى نجمًا ساطعًا.',
        icon: 'geometric-star',
      ),
      StoryPage(
        textEn:
            'Then the moon rose. But Ibrahim knew Allah is greater than all of them.',
        textAr: 'ثم طلع القمر. لكن إبراهيم علم أن الله أعظم منهم جميعًا.',
        icon: 'tahajjud',
      ),
      StoryPage(
        textEn:
            "When the sun rose, Ibrahim smiled. 'Allah made the sun, the moon and the stars!'",
        textAr: 'عندما أشرقت الشمس، ابتسم إبراهيم. «الله خلق الشمس والقمر والنجوم!»',
        icon: 'sunrise',
      ),
      StoryPage(
        textEn: 'Ibrahim built the Kaaba in Makkah — a house of prayer for Allah.',
        textAr: 'بنى إبراهيم الكعبة في مكة — بيتًا للصلاة لله.',
        icon: 'mosque',
      ),
      StoryPage(
        textEn: "'Allah is my Lord, and I love Him most of all.' — Ibrahim, the friend of Allah.",
        textAr: '«الله ربي، وأحبه فوق كل شيء.» — إبراهيم خليل الله.',
        icon: 'caring-for-parents',
      ),
    ],
  ),
  KidsStory(
    id: 'nuh-ark',
    titleEn: 'Nuh and the Ark',
    titleAr: 'نوح والسفينة',
    icon: 'travel-dua',
    color: Color(0xFF7A5C2E),
    pages: [
      StoryPage(
        textEn: "Allah told Nuh: 'Build a big boat!' Rain was coming.",
        textAr: 'قال الله لنوح: «اصنع سفينة كبيرة!» فالمطر قادم.',
        icon: 'wudu',
      ),
      StoryPage(
        textEn: 'Nuh hammered wood, plank by plank, even though people laughed.',
        textAr: 'طرق نوح الخشب لوحًا بعد لوح، رغم ضحك الناس.',
        icon: 'calligraphy-pen',
      ),
      StoryPage(
        textEn:
            'Two by two, the animals climbed aboard — elephants, sheep, birds and more!',
        textAr: 'اثنين اثنين صعدت الحيوانات إلى السفينة — فيلةٌ وأغنامٌ وطيورٌ وغيرها!',
        icon: 'neighbour-kindness',
      ),
      StoryPage(
        textEn: 'Rain fell and rivers rose, higher and higher. The boat floated safely.',
        textAr: 'هطل المطر وارتفعت الأنهار أعلى فأعلى. وطفت السفينة بأمان.',
        icon: 'water-conservation',
      ),
      StoryPage(
        textEn:
            "At last the water went down. Nuh's family stepped out and thanked Allah.",
        textAr: 'وأخيرًا انحسر الماء. فخرجت أسرة نوح وشكروا الله.',
        icon: 'sunrise',
      ),
    ],
  ),
  KidsStory(
    id: 'maryam-gift',
    titleEn: 'Maryam and Baby Isa',
    titleAr: 'مريم والطفل عيسى',
    icon: 'caring-for-parents',
    color: Color(0xFFB0528A),
    pages: [
      StoryPage(
        textEn: 'Maryam was a kind girl who loved praying in the mosque.',
        textAr: 'كانت مريم فتاة طيبة تحب الصلاة في المسجد.',
        icon: 'caring-for-parents',
      ),
      StoryPage(
        textEn:
            'An angel came to her with good news: she would have a baby named Isa.',
        textAr: 'جاءها ملك ببشرى سارة: سيكون لها طفل اسمه عيسى.',
        icon: 'geometric-star',
      ),
      StoryPage(
        textEn: 'Baby Isa was a gift from Allah, born to Maryam in a special way.',
        textAr: 'كان الطفل عيسى هدية من الله، وُلد لمريم بطريقة خاصة.',
        icon: 'caring-for-parents',
      ),
      StoryPage(
        textEn: "Isa grew up wise and kind, speaking to people about Allah's love.",
        textAr: 'كبر عيسى حكيمًا لطيفًا، يخاطب الناس بمحبة الله.',
        icon: 'quran-shelf',
      ),
      StoryPage(
        textEn: 'Maryam thanked Allah every day for His wonderful gifts.',
        textAr: 'شكرت مريم الله كل يوم على هداياه الرائعة.',
        icon: 'sunrise',
      ),
    ],
  ),
  KidsStory(
    id: 'prophet-kindness',
    titleEn: "The Prophet's Kindness",
    titleAr: 'لطف النبي ﷺ',
    icon: 'sadaqah',
    color: Color(0xFF2E8B72),
    pages: [
      StoryPage(
        textEn:
            'The Prophet Muhammad ﷺ loved sharing food with everyone, neighbors and guests alike.',
        textAr: 'كان النبي محمد ﷺ يحب مشاركة الطعام مع الجميع، الجيران والضيوف.',
        icon: 'sunnah-tracker',
      ),
      StoryPage(
        textEn: 'One day a poor man came with nothing. The Prophet shared his dates with him.',
        textAr: 'جاء رجل فقير يومًا بلا شيء. فشاركه النبي ﷺ تمره.',
        icon: 'community-meal',
      ),
      StoryPage(
        textEn: 'Everyone had enough, and the man left smiling with a happy heart.',
        textAr: 'كفى الجميع، وغادر الرجل مبتسمًا بقلب سعيد.',
        icon: 'jamaah',
      ),
      StoryPage(
        textEn: 'Sharing makes food taste sweeter and hearts feel warmer.',
        textAr: 'المشاركة تجعل الطعم أحلى والقلوب أدفأ.',
        icon: 'sadaqah',
      ),
      StoryPage(
        textEn: "Let's be kind every day, just like our Prophet ﷺ!",
        textAr: 'لنكن لطفاء كل يوم، كما كان نبينا ﷺ!',
        icon: 'caring-for-parents',
      ),
    ],
  ),
];
