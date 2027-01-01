import 'mosque_models.dart';

/// Curated featured mosques for the Finder Plus layer. Coordinates are
/// city-level approximations used only to build a maps search link.
const kMosqueProfiles = <MosqueProfile>[
  MosqueProfile(
    id: 'al-noor',
    nameEn: 'Al-Noor Mosque',
    nameAr: 'مسجد النور',
    cityEn: 'London',
    cityAr: 'لندن',
    addressEn: '124 Whitechapel Road, London',
    addressAr: '124 طريق وايت تشابل، لندن',
    lat: 51.5154,
    lon: -0.0614,
    phone: '+44 20 7946 0958',
    aboutEn:
        'A welcoming mosque in the heart of the East End, serving the local Muslim community since 1982 with daily prayers, classes and family programs.',
    aboutAr:
        'مسجد ترحيبي في قلب شرق لندن يخدم المجتمع المسلم المحلي منذ عام 1982 بالصلوات اليومية والدروس وبرامج الأسرة.',
    donationEn:
        "Support mosque running costs and community projects through the collection box after Jumu'ah, or by bank transfer using the reference 'ALNOOR'.",
    donationAr:
        "ادعم نفقات المسجد ومشاريع المجتمع عبر صندوق التبرعات بعد صلاة الجمعة، أو بالتحويل البنكي باستخدام مرجع 'ALNOOR'.",
  ),
  MosqueProfile(
    id: 'al-ihsan',
    nameEn: 'Masjid Al-Ihsan',
    nameAr: 'مسجد الإحسان',
    cityEn: 'Birmingham',
    cityAr: 'برمنغهام',
    addressEn: '58 Alum Rock Road, Birmingham',
    addressAr: '58 طريق ألوم روك، برمنغهام',
    lat: 52.4862,
    lon: -1.8904,
    phone: '+44 121 496 0012',
    aboutEn:
        "Al-Ihsan is known for its Saturday Quran school for children and its weekly soup kitchen open to everyone in the neighborhood.",
    aboutAr:
        'يشتهر مسجد الإحسان بمدرسته القرآنية يوم السبت للأطفال وبمطبخه الأسبوعي المفتوح لجميع أبناء الحي.',
    donationEn:
        'Donations fund the weekend school and food bank. Give at the office after prayers or set up a monthly standing order.',
    donationAr:
        'تدعم تبرعاتكم المدرسة الأسبوعية وبنك الطعام. تبرعوا في المكتب بعد الصلوات أو فعّلوا أمرًا دائمًا شهريًا.',
  ),
  MosqueProfile(
    id: 'al-huda',
    nameEn: 'Al-Huda Islamic Centre',
    nameAr: 'مركز الهدى الإسلامي',
    cityEn: 'Toronto',
    cityAr: 'تورونتو',
    addressEn: '2450 Lawrence Ave E, Toronto',
    addressAr: '2450 جادة لورانس الشرقية، تورونتو',
    lat: 43.6532,
    lon: -79.3832,
    phone: '+1 416 555 0142',
    aboutEn:
        'A diverse community centre offering newcomer support, youth mentoring and professional development circles for adults.',
    aboutAr:
        'مركز مجتمعي متنوع يقدم دعم القادمين الجدد وإرشاد الشباب وحلقات تطوير مهني للبالغين.',
    donationEn:
        'Your zakat-eligible donations support settlement services and emergency relief for local families. Receipts issued on request.',
    donationAr:
        'تصل تبرعاتكم، ومنها الزكاة، إلى خدمات استقبال الوافدين والإغاثة العاجلة للأسر المحلية. تصدر إيصالات عند الطلب.',
  ),
  MosqueProfile(
    id: 'an-nur',
    nameEn: 'An-Nur Mosque',
    nameAr: 'مسجد الأنوار',
    cityEn: 'Kuala Lumpur',
    cityAr: 'كوالالمبور',
    addressEn: 'Jalan Ampang, Kuala Lumpur',
    addressAr: 'جالان أمبانغ، كوالالمبور',
    lat: 3.1595,
    lon: 101.7116,
    phone: '+60 3 2715 0019',
    aboutEn:
        'Famous for its sunrise dhikr gathering and its library of translated works open to the public every evening.',
    aboutAr:
        'يشتهر بجلسة أذكار الشروق وبمكتبته من الكتب المترجمة المفتوحة للعموم كل مساء.',
    donationEn:
        'Donations maintain the library and fund free translation classes. The donation desk is open daily after Asr.',
    donationAr:
        'تدعم التبرعات المكتبة وتموّل دروس الترجمة المجانية. مكتب التبرعات مفتوح يوميًا بعد العصر.',
  ),
  MosqueProfile(
    id: 'al-furqan',
    nameEn: 'Al-Furqan Mosque',
    nameAr: 'مسجد الفرقان',
    cityEn: 'Paris',
    cityAr: 'باريس',
    addressEn: '18 Rue du Faubourg, Paris',
    addressAr: '18 شارع فوبورغ، باريس',
    lat: 48.8566,
    lon: 2.3522,
    phone: '+33 1 40 20 0019',
    aboutEn:
        'Al-Furqan hosts a weekly Arabic school, interfaith open evenings and a homework club for schoolchildren.',
    aboutAr:
        'يستضيف مسجد الفرقان مدرسة عربية أسبوعية وأمسيات حوار مفتوحة وناديًا للواجبات المدرسية.',
    donationEn:
        'Give towards the school fund and building maintenance at the welcome desk, or by cheque made payable to the mosque association.',
    donationAr:
        'ساهموا في صندوق المدرسة وصيانة المبنى لدى مكتب الاستقبال، أو بشيك لصالح جمعية المسجد.',
  ),
  MosqueProfile(
    id: 'quba',
    nameEn: 'Quba Community Centre',
    nameAr: 'مركز قباء المجتمعي',
    cityEn: 'Melbourne',
    cityAr: 'ملبورن',
    addressEn: '72 Sydney Road, Melbourne',
    addressAr: '72 طريق سيدني، ملبورن',
    lat: -37.8136,
    lon: 144.9631,
    phone: '+61 3 7000 0019',
    aboutEn:
        "Home to a youth futsal league, a mums-and-bubs coffee morning and one of the city's busiest food hamper drives.",
    aboutAr:
        'يضم دوري كرة قدم للشباب ولقاءً صباحيًا للأمهات والأطفال وحملات سلال غذائية من الأكبر في المدينة.',
    donationEn:
        'Food hamper donations can be dropped at the side entrance any day. Financial gifts support fuel vouchers for delivery drivers.',
    donationAr:
        'يمكن تسليم تبرعات السلال الغذائية عند المدخل الجانبي كل يوم. تدعم التبرعات المالية قسائم الوقود للمتطوعين.',
  ),
  MosqueProfile(
    id: 'salahuddin',
    nameEn: 'Salahuddin Mosque',
    nameAr: 'مسجد صلاح الدين',
    cityEn: 'Dubai',
    cityAr: 'دبي',
    addressEn: 'Al Wasl Road, Dubai',
    addressAr: 'طريق الوصل، دبي',
    lat: 25.2048,
    lon: 55.2708,
    phone: '+971 4 555 0019',
    aboutEn:
        'Known for its large iftar tent in Ramadan and year-round classes in Quran memorization for all ages.',
    aboutAr:
        'يشتهر بخيمة إفطاره الكبيرة في رمضان وبحلقات تحفيظ القرآن على مدار العام لجميع الأعمار.',
    donationEn:
        'Sponsor an iftar tray for a fasting person, or contribute to the memorization school fund at the main office.',
    donationAr:
        'كفِل صينية إفطار لصائم، أو ساهم في صندوق مدرسة التحفيظ لدى المكتب الرئيسي.',
  ),
  MosqueProfile(
    id: 'maryam',
    nameEn: 'Maryam Islamic Centre',
    nameAr: 'مركز مريم الإسلامي',
    cityEn: 'Chicago',
    cityAr: 'شيكاغو',
    addressEn: '630 W Chicago Ave, Chicago',
    addressAr: '630 جادة شيكاغو الغربية، شيكاغو',
    lat: 41.8781,
    lon: -87.6298,
    phone: '+1 312 555 0176',
    aboutEn:
        "A sister-led centre running a women's study circle, a free clinic day each month and a charity thrift store.",
    aboutAr:
        'مركز تديره الأخوات ويقدم حلقة دراسية للنساء ويوم عيادة مجانيًا شهريًا ومتجرًا خيريًا.',
    donationEn:
        'Donations keep the clinic free and stock the thrift store. Monthly givers receive a community impact report.',
    donationAr:
        'تبقي التبرعات العيادة مجانية وتموّن المتجر الخيري. يحصل المتبرعون الشهريون على تقرير أثر مجتمعي.',
  ),
];
