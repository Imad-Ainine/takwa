// Route names for the application.
//
// Single source of truth for all navigation routes.

abstract class AppRouteNames {
  // Main navigation
  static const home = '/';
  static const checklist = '/checklist';
  static const prayer = '/prayer';
  static const statistics = '/statistics';
  static const duas = '/duas';
  static const adhkar = '/adhkar';
  static const quran = '/quran';
  static const mosques = '/mosques';
  static const qibla = '/qibla';
  static const misbaha = '/misbaha';
  static const asma = '/asma';
  static const khatma = '/khatma';
  static const qiyam = '/qiyam';
  static const reminders = '/reminders';
  static const settings = '/settings';
  static const profile = '/profile';

  // Settings sub-routes
  static const adhanSettings = '/settings/adhan';
  static const notificationsSettings = '/settings/notifications';
  static const notificationsStatus = '/settings/notifications/status';
  static const smartNotifications = '/settings/smart-notifications';
  static const adhanSoundSettings = '/settings/adhan-sound';
  static const silentModeSettings = '/settings/silent-mode';
  static const appearanceSettings = '/settings/appearance';
  static const accountSettings = '/settings/account';
  static const subscriptionScreen = '/subscription';
  static const aboutScreen = '/about';
  static const termsPrivacyScreen = '/terms-privacy';

  // Onboarding
  static const onboarding = '/onboarding';
  static const onboardingLocation = '/onboarding/location';
  static const onboardingNotifications = '/onboarding/notifications';
  static const onboardingPermissions = '/onboarding/permissions';

  // Auth
  static const signIn = '/sign-in';
  static const signUp = '/sign-up';
  static const forgotPassword = '/forgot-password';
  static const resetPassword = '/reset-password';
  static const emailConfirmation = '/email-confirmation';

  // Quran reader
  static const quranReader = '/quran/reader';
  static const quranReaderPage = '/quran/reader/page';
  static const quranBookmark = '/quran/bookmark';

  // Advanced Quran (hub + tools)
  static const advancedQuran = '/advanced-quran';

  // Islamic Education (hub)
  static const islamicEducation = '/islamic-education';

  // Quran memorization
  static const quranMemorization = '/quran/memorization';
  static const hifzTracker = '/quran/hifz';
  static const audioComparison = '/quran/audio-comparison';
  static const tajweedLearning = '/quran/tajweed';
  static const verseByVerse = '/quran/verse-by-verse';

  // Mosque Community
  static const mosqueCommunity = '/mosque-community';
  static const mosqueFinderPlus = '/mosque-community/finder';
  static const mosqueDetail = '/mosque-community/detail';
  static const communityEvents = '/mosque-community/events';
  static const volunteerOpportunities = '/mosque-community/volunteer';

  // Family & Accountability
  static const familyAccountability = '/family-accountability';
  static const groupChallenges = '/family-accountability/challenges';
  static const challengeDetail = '/family-accountability/challenge';
  static const circleChat = '/family-accountability/chat';

  // Parenting & Children
  static const kidsMode = '/kids';
  static const kidsStories = '/kids/stories';
  static const storyReader = '/kids/story';
  static const familyPrayer = '/kids/family-prayer';
  static const islamicGame = '/kids/game';
  static const namazTeaching = '/kids/namaz';

  // Ritual Guides
  static const ritualGuides = '/ritual-guides';
  static const guideWalkthrough = '/ritual-guides/guide';
  static const wordByWord = '/ritual-guides/word-by-word';
  static const wordByWordDetail = '/ritual-guides/word-by-word/detail';

  // Zakat
  static const zakatCalculator = '/zakat-calculator';

  // Circles
  static const circles = '/circles';
  static const circleDetail = '/circles/detail';
  static const circleCreate = '/circles/create';
  static const circleJoin = '/circles/join';

  // Qada
  static const qadaTracker = '/qada-tracker';

  // Sadaqah
  static const sadaqahTracker = '/sadaqah-tracker';
  static const sadaqahLog = '/sadaqah/log';

  // Occasions
  static const occasions = '/occasions';

  // Payments
  static const paymentMethods = '/payment-methods';
  static const paymentCheckout = '/payment/checkout';
  static const paymentSuccess = '/payment/success';
  static const paymentFailed = '/payment/failed';

  // Book reader
  static const bookReader = '/book/reader';
  static const bookPdf = '/book/pdf';

  // PDF
  static const pdfViewer = '/pdf/viewer';

  // Search
  static const search = '/search';
}
