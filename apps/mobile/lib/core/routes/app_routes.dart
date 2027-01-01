import 'package:flutter/material.dart';

import 'package:takwa/core/theme/app_theme.dart';
import 'package:takwa/core/widgets/primary_button.dart';
import 'package:takwa/l10n/app_localizations.dart';
import 'package:takwa/features/books/presentation/screens/books_library_screen.dart';
import 'package:takwa/features/books/presentation/screens/books_chapter_screen.dart';
import 'package:takwa/features/books/presentation/screens/book_pdf_reader_screen.dart';
import 'package:takwa/features/books/data/books_data.dart';
import 'package:takwa/features/adhkar/presentation/screens/favorite_adhkar_screen.dart';
import 'package:takwa/features/prayer/presentation/screens/mosques_screen.dart';
import 'package:takwa/features/adhkar/presentation/screens/misbaha_screen.dart';

import 'package:takwa/features/asma/presentation/screens/asma_screen.dart';
import 'package:takwa/features/duas/presentation/screens/favorite_duas_screen.dart';
import 'package:takwa/features/splash/splash_screen.dart';
import 'package:takwa/app/main_shell.dart';
import 'package:takwa/features/onboarding/onboarding_screen.dart';
import 'package:takwa/features/auth/presentation/pages/auth_choice_screen.dart';
import 'package:takwa/features/prayer/presentation/screens/prayer_screen.dart';
import 'package:takwa/features/adhkar/presentation/screens/adhkar_screen.dart';
import 'package:takwa/features/settings/presentation/screens/about_me_screen.dart';
import 'package:takwa/features/qibla/presentation/screens/qibla_screen.dart';
import 'package:takwa/features/duas/presentation/screens/duas_screen.dart';
import 'package:takwa/features/auth/presentation/screens/auth_screen.dart';
import 'package:takwa/features/achievements/presentation/screens/achievements_screen.dart';
import 'package:takwa/features/profile/presentation/screens/profile_screen.dart';
import 'package:takwa/features/profile/presentation/screens/account_settings_screen.dart';
import 'package:takwa/features/quran/presentation/screens/quran_screen.dart';
import 'package:takwa/features/quran/presentation/screens/quran_reader_screen.dart';
import 'package:takwa/features/quran/presentation/screens/ai_memorize_screen.dart';
import 'package:takwa/features/quran/presentation/screens/create_khatma_screen.dart';
import 'package:takwa/features/quran/presentation/screens/free_reading_screen.dart';
import 'package:takwa/features/quran/presentation/screens/khatma_history_screen.dart';
import 'package:takwa/features/quran/presentation/screens/khatma_progress_screen.dart';
import 'package:takwa/features/quran/presentation/screens/khatma_progress_settings_screen.dart';
import 'package:takwa/features/quran/presentation/screens/khatma_settings_screen.dart';
import 'package:takwa/core/notifications/overlays/adhan_overlay_screen.dart';
import 'package:takwa/core/notifications/overlays/wake_up_overlay_screen.dart';
import 'package:takwa/features/settings/presentation/screens/terms_privacy_screen.dart';
import 'package:takwa/features/reminders/presentation/screens/reminders_list_screen.dart';
import 'package:takwa/features/checklist/screens/manage_custom_ibadah_screen.dart';
import 'package:takwa/features/settings/presentation/screens/subscription_screen.dart';
import 'package:takwa/features/settings/presentation/screens/payment_methods_screen.dart';
import 'package:takwa/features/qiyam/presentation/screens/qiyam_dashboard_screen.dart';
import 'package:takwa/features/qiyam/presentation/screens/qiyam_calculator_screen.dart';
import 'package:takwa/features/qiyam/presentation/screens/qiyam_stories_screen.dart';
import 'package:takwa/features/qiyam/presentation/screens/qiyam_wird_screen.dart';
import 'package:takwa/features/qiyam/presentation/screens/qiyam_virtues_screen.dart';
import 'package:takwa/features/qiyam/presentation/screens/qiyam_sleep_calculator_screen.dart';
import 'package:takwa/features/qiyam/presentation/screens/qiyam_beginner_guide_screen.dart';
import 'package:takwa/features/qiyam/presentation/screens/qiyam_sunnah_guide_screen.dart';
import 'package:takwa/features/auth/presentation/screens/email_confirmation_screen.dart';
import 'package:takwa/features/auth/presentation/screens/update_password_screen.dart';
import 'package:takwa/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:takwa/features/ramadan/presentation/screens/ramadan_tracker_screen.dart';
import 'package:takwa/features/zakat/presentation/screens/zakat_calculator_screen.dart';
import 'package:takwa/features/circles/presentation/screens/circles_list_screen.dart';
import 'package:takwa/features/qada/presentation/screens/qada_tracker_screen.dart';
import 'package:takwa/features/sadaqah/presentation/screens/sadaqah_tracker_screen.dart';
import 'package:takwa/features/occasions/presentation/screens/islamic_occasions_screen.dart';
import 'package:takwa/features/advanced_quran/presentation/screens/advanced_quran_hub_screen.dart';
import 'package:takwa/features/advanced_quran/presentation/screens/quran_search_screen.dart';
import 'package:takwa/features/advanced_quran/presentation/screens/quran_themes_screen.dart';
import 'package:takwa/features/advanced_quran/presentation/screens/quran_reflections_screen.dart';
import 'package:takwa/features/advanced_quran/presentation/screens/numerical_facts_screen.dart';
import 'package:takwa/features/islamic_education/presentation/screens/islamic_education_hub_screen.dart';
import 'package:takwa/features/islamic_education/presentation/screens/seerah_timeline_screen.dart';
import 'package:takwa/features/islamic_education/presentation/screens/islamic_history_screen.dart';
import 'package:takwa/features/islamic_education/presentation/screens/fiqh_encyclopedia_screen.dart';
import 'package:takwa/features/islamic_education/presentation/screens/ask_scholar_screen.dart';
import 'package:takwa/features/quran_memorization/presentation/screens/hifz_tracker_screen.dart';
import 'package:takwa/features/quran_memorization/presentation/screens/audio_comparison_screen.dart';
import 'package:takwa/features/quran_memorization/presentation/screens/tajweed_learning_screen.dart';
import 'package:takwa/features/quran_memorization/presentation/screens/verse_by_verse_screen.dart';
import 'package:takwa/features/mosque_community/presentation/screens/mosque_community_hub_screen.dart';
import 'package:takwa/features/mosque_community/presentation/screens/mosque_finder_plus_screen.dart';
import 'package:takwa/features/mosque_community/presentation/screens/mosque_detail_screen.dart';
import 'package:takwa/features/mosque_community/presentation/screens/community_events_screen.dart';
import 'package:takwa/features/mosque_community/presentation/screens/volunteer_opportunities_screen.dart';
import 'package:takwa/features/family_accountability/presentation/screens/family_accountability_hub_screen.dart';
import 'package:takwa/features/family_accountability/presentation/screens/group_challenges_screen.dart';
import 'package:takwa/features/family_accountability/presentation/screens/challenge_detail_screen.dart';
import 'package:takwa/features/family_accountability/presentation/screens/circle_chat_screen.dart';
import 'package:takwa/features/parenting_children/presentation/screens/kids_mode_hub_screen.dart';
import 'package:takwa/features/ritual_guides/presentation/screens/guide_walkthrough_screen.dart';
import 'package:takwa/features/ritual_guides/presentation/screens/ritual_guides_hub_screen.dart';
import 'package:takwa/features/ritual_guides/presentation/screens/word_by_word_detail_screen.dart';
import 'package:takwa/features/ritual_guides/presentation/screens/word_by_word_screen.dart';
import 'package:takwa/features/parenting_children/presentation/screens/kids_stories_screen.dart';
import 'package:takwa/features/parenting_children/presentation/screens/story_reader_screen.dart';
import 'package:takwa/features/parenting_children/presentation/screens/islamic_game_screen.dart';
import 'package:takwa/features/parenting_children/presentation/screens/namaz_teaching_screen.dart';
import 'package:takwa/features/parenting_children/presentation/screens/family_prayer_screen.dart';
import 'package:takwa/features/quran_memorization/presentation/screens/quran_memorization_hub_screen.dart';

/// Defines all the route names used in the application.
class Routes {
  static const String splash = '/';
  static const String home = '/home';
  static const String checklist = '/checklist';
  static const String statistics = '/statistics';
  static const String settings = '/settings';
  static const String accountSettings = '/account-settings';
  static const String aboutMe = '/about-me';
  static const String designSystem = '/design-system';
  static const String onboarding = '/onboarding';
  static const String prayer = '/prayer';
  static const String adhkar = '/adhkar';
  static const String qibla = '/qibla';
  static const String duas = '/duas';
  static const String asma = '/asma';
  static const String auth = '/auth';
  static const String achievements = '/achievements';
  static const String authChoice = '/auth-choice';
  static const String profile = '/profile';
  static const String quran = '/quran';
  static const String quranReader = '/quran-reader';
  static const String aiMemorize = '/quran/ai-memorize';
  static const String createKhatma = '/quran/create-khatma';
  static const String freeReading = '/quran/free-reading';
  static const String khatmaHistory = '/quran/khatma-history';
  static const String khatmaProgress = '/quran/khatma-progress';
  static const String khatmaProgressSettings =
      '/quran/khatma-progress-settings';
  static const String khatmaSettings = '/quran/khatma-settings';
  static const String adhan = '/adhan';
  static const String wakeUpOverlay = '/wake-up-overlay';
  static const String terms = '/terms';
  static const String reminders = '/reminders';
  static const String favoriteAdhkar = '/favorite-adhkar';
  static const String favoriteDuas = '/favorite-duas';
  static const String mosques = '/mosques';
  static const String misbaha = '/misbaha';
  static const String manageCustomIbadah = '/manage-custom-ibadah';
  static const String subscription = '/subscription';
  static const String paymentMethods = '/payment-methods';
  static const String qiyam = '/qiyam';
  static const String qiyamCalculator = '/qiyam-calculator';
  static const String qiyamStories = '/qiyam-stories';
  static const String qiyamWird = '/qiyam-wird';
  static const String qiyamVirtues = '/qiyam-virtues';
  static const String qiyamSleepCalculator = '/qiyam-sleep-calculator';
  static const String qiyamBeginnerGuide = '/qiyam-beginner-guide';
  static const String qiyamSunnahGuide = '/qiyam-sunnah-guide';
  static const String emailConfirmation = '/email-confirmation';
  static const String forgotPassword = '/forgot-password';
  static const String updatePassword = '/update-password';
  static const String books = '/books';
  static const String booksChapter = '/books/chapter';
  static const String booksPdf = '/books/pdf';
  static const String ramadanTracker = '/ramadan-tracker';
  static const String zakatCalculator = '/zakat-calculator';
  static const String circles = '/circles';
  static const String qadaTracker = '/qada-tracker';
  static const String sadaqahTracker = '/sadaqah-tracker';
  static const String islamicOccasions = '/islamic-occasions';

  // Advanced Quran
  static const String advancedQuran = '/advanced-quran';
  static const String quranSearch = '/advanced-quran/search';
  static const String quranThemes = '/advanced-quran/themes';
  static const String quranReflections = '/advanced-quran/reflections';
  static const String numericalFacts = '/advanced-quran/numerical-facts';

  // Islamic Education
  static const String islamicEducation = '/islamic-education';
  static const String seerahTimeline = '/islamic-education/seerah';
  static const String islamicHistory = '/islamic-education/history';
  static const String fiqhEncyclopedia = '/islamic-education/fiqh';
  static const String askScholar = '/islamic-education/ask-scholar';

  // Quran memorization (values mirror AppRouteNames)
  static const String quranMemorization = '/quran/memorization';
  static const String hifzTracker = '/quran/hifz';
  static const String audioComparison = '/quran/audio-comparison';
  static const String tajweedLearning = '/quran/tajweed';
  static const String verseByVerse = '/quran/verse-by-verse';

  // Mosque Community
  static const String mosqueCommunity = '/mosque-community';
  static const String mosqueFinderPlus = '/mosque-community/finder';
  static const String mosqueDetail = '/mosque-community/detail';
  static const String communityEvents = '/mosque-community/events';
  static const String volunteerOpportunities = '/mosque-community/volunteer';

  // Family & Accountability
  static const String familyAccountability = '/family-accountability';
  static const String groupChallenges = '/family-accountability/challenges';
  static const String challengeDetail = '/family-accountability/challenge';
  static const String circleChat = '/family-accountability/chat';

  // Parenting & Children
  static const String kidsMode = '/kids';
  static const String kidsStories = '/kids/stories';
  static const String storyReader = '/kids/story';
  static const String familyPrayer = '/kids/family-prayer';
  static const String islamicGame = '/kids/game';
  static const String namazTeaching = '/kids/namaz';

  // Ritual Guides
  static const String ritualGuides = '/ritual-guides';
  static const String guideWalkthrough = '/ritual-guides/guide';
  static const String wordByWord = '/ritual-guides/word-by-word';
  static const String wordByWordDetail = '/ritual-guides/word-by-word/detail';
}

/// Centralized route generation and management.
class AppRoutes {
  /// Handles routing mapping for all named routes in the app.
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case Routes.splash:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const SplashScreen(),
        );
      case Routes.home:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const MainShell(),
        );
      case Routes.checklist:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const MainShell(initialIndex: 2),
        );
      case Routes.statistics:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const MainShell(initialIndex: 3),
        );
      case Routes.settings:
        return MaterialPageRoute(
          settings: settings,
          // Was 5 — Names of Allah (the old index-4 shell tab) moved to the
          // drawer, shifting Settings down one slot.
          builder: (_) => const MainShell(initialIndex: 4),
        );
      case Routes.accountSettings:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const AccountSettingsScreen(),
        );
      case Routes.aboutMe:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const AboutMeScreen(),
        );
      case Routes.designSystem:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const DesignSystemShowcase(),
        );
      case Routes.onboarding:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const OnboardingScreen(),
        );
      case Routes.prayer:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const PrayerScreen(),
        );
      case Routes.adhkar:
        final args = settings.arguments;
        final index = args is int ? args : 0;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => AdhkarScreen(initialCategoryIndex: index),
        );
      case Routes.qibla:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const QiblaScreen(),
        );
      case Routes.duas:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const DuasScreen(),
        );
      case Routes.asma:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const AsmaScreen(),
        );
      case Routes.auth:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const AuthScreen(),
        );
      case Routes.achievements:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const AchievementsScreen(),
        );
      case Routes.authChoice:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const AuthChoiceScreen(),
        );
      case Routes.profile:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const ProfileScreen(),
        );
      case Routes.quran:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const QuranScreen(),
        );
      case Routes.quranReader:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => QuranReaderScreen(
            startFromKhatma: args?['startFromKhatma'] ?? false,
            initialSurah: args?['initialSurah'],
            initialPage: args?['initialPage'],
            initialAyahUQNumber: args?['initialAyahUQNumber'],
          ),
        );
      case Routes.aiMemorize:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const AiMemorizeScreen(),
        );
      case Routes.createKhatma:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const CreateKhatmaScreen(),
        );
      case Routes.freeReading:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const FreeReadingScreen(),
        );
      case Routes.khatmaHistory:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const KhatmaHistoryScreen(),
        );
      case Routes.khatmaProgress:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const KhatmaProgressScreen(),
        );
      case Routes.khatmaProgressSettings:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const KhatmaProgressSettingsScreen(),
        );
      case Routes.khatmaSettings:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const KhatmaSettingsScreen(),
        );
      case Routes.adhan:
        // No BuildContext here, so no localizations: pass null and let the
        // screen fall back to a localized generic label.
        final prayerName = settings.arguments as String?;
        return MaterialPageRoute(
          settings: settings,
          fullscreenDialog: true,
          builder: (_) => AdhanOverlayScreen(prayerName: prayerName),
        );
      case Routes.wakeUpOverlay:
        return MaterialPageRoute(
          settings: settings,
          fullscreenDialog: true,
          builder: (_) => const WakeUpOverlayScreen(),
        );
      case Routes.terms:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const TermsPrivacyScreen(),
        );
      case Routes.reminders:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const RemindersListScreen(),
        );
      case Routes.favoriteAdhkar:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const FavoriteAdhkarScreen(),
        );
      case Routes.favoriteDuas:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const FavoriteDuasScreen(),
        );
      case Routes.mosques:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const MosquesScreen(),
        );
      case Routes.misbaha:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const MisbahaScreen(),
        );
      case Routes.manageCustomIbadah:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const ManageCustomIbadahScreen(),
        );
      case Routes.subscription:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const SubscriptionScreen(),
        );
      case Routes.paymentMethods:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const PaymentMethodsScreen(),
        );
      case Routes.qiyam:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const QiyamDashboardScreen(),
        );
      case Routes.qiyamCalculator:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const QiyamCalculatorScreen(),
        );
      case Routes.qiyamStories:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const QiyamStoriesScreen(),
        );
      case Routes.qiyamWird:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const QiyamWirdScreen(),
        );
      case Routes.qiyamVirtues:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const QiyamVirtuesScreen(),
        );
      case Routes.qiyamSleepCalculator:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const QiyamSleepCalculatorScreen(),
        );
      case Routes.qiyamBeginnerGuide:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const QiyamBeginnerGuideScreen(),
        );
      case Routes.qiyamSunnahGuide:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const QiyamSunnahGuideScreen(),
        );
      case Routes.emailConfirmation:
        final email = settings.arguments as String? ?? '';
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => EmailConfirmationScreen(email: email),
        );
      case Routes.forgotPassword:
        final email = settings.arguments as String?;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => ForgotPasswordScreen(initialEmail: email),
        );
      case Routes.updatePassword:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const UpdatePasswordScreen(),
        );
      case Routes.books:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const BooksLibraryScreen(),
        );
      case Routes.booksChapter:
        // Was an unchecked `as IslamicBook` (audit §M2) — any call site that
        // ever pushes this route without the argument (or the wrong type)
        // crashed the whole app with an uncaught TypeError instead of
        // falling back to the same not-found screen every other bad route
        // already gets.
        final chapterArgs = settings.arguments;
        if (chapterArgs is! IslamicBook) {
          return MaterialPageRoute(
            settings: settings,
            builder: (_) => _RouteNotFoundScreen(routeName: settings.name),
          );
        }
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => BooksChapterScreen(book: chapterArgs),
        );
      case Routes.booksPdf:
        final pdfArgs = settings.arguments;
        if (pdfArgs is! IslamicBook) {
          return MaterialPageRoute(
            settings: settings,
            builder: (_) => _RouteNotFoundScreen(routeName: settings.name),
          );
        }
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => BookPdfReaderScreen(book: pdfArgs),
        );
      case Routes.ramadanTracker:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const RamadanTrackerScreen(),
        );
      case Routes.zakatCalculator:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const ZakatCalculatorScreen(),
        );
      case Routes.circles:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const CirclesListScreen(),
        );
      case Routes.qadaTracker:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const QadaTrackerScreen(),
        );
      case Routes.sadaqahTracker:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const SadaqahTrackerScreen(),
        );
      case Routes.islamicOccasions:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const IslamicOccasionsScreen(),
        );
      case Routes.advancedQuran:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const AdvancedQuranHubScreen(),
        );
      case Routes.quranSearch:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const QuranSearchScreen(),
        );
      case Routes.quranThemes:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const QuranThemesScreen(),
        );
      case Routes.quranReflections:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const QuranReflectionsScreen(),
        );
      case Routes.numericalFacts:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const NumericalFactsScreen(),
        );
      case Routes.islamicEducation:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const IslamicEducationHubScreen(),
        );
      case Routes.seerahTimeline:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const SeerahTimelineScreen(),
        );
      case Routes.islamicHistory:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const IslamicHistoryScreen(),
        );
      case Routes.fiqhEncyclopedia:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const FiqhEncyclopediaScreen(),
        );
      case Routes.askScholar:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const AskScholarScreen(),
        );
      case Routes.quranMemorization:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const QuranMemorizationHubScreen(),
        );
      case Routes.hifzTracker:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const HifzTrackerScreen(),
        );
      case Routes.audioComparison:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const AudioComparisonScreen(),
        );
      case Routes.tajweedLearning:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const TajweedLearningScreen(),
        );
      case Routes.verseByVerse:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const VerseByVerseScreen(),
        );
      case Routes.mosqueCommunity:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const MosqueCommunityHubScreen(),
        );
      case Routes.mosqueFinderPlus:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const MosqueFinderPlusScreen(),
        );
      case Routes.mosqueDetail:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => MosqueDetailScreen(
            mosqueId: settings.arguments as String? ?? '',
          ),
        );
      case Routes.communityEvents:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const CommunityEventsScreen(),
        );
      case Routes.volunteerOpportunities:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const VolunteerOpportunitiesScreen(),
        );
      case Routes.familyAccountability:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const FamilyAccountabilityHubScreen(),
        );
      case Routes.groupChallenges:
        final challengesArgs = settings.arguments as Map<String, String>?;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => GroupChallengesScreen(
            circleId: challengesArgs?['circleId'],
            circleName: challengesArgs?['circleName'],
          ),
        );
      case Routes.challengeDetail:
        final detailArgs = settings.arguments;
        final String detailChallengeId;
        String? detailCircleId;
        String? detailCircleName;
        if (detailArgs is Map<String, String>) {
          detailChallengeId = detailArgs['challengeId'] ?? '';
          detailCircleId = detailArgs['circleId'];
          detailCircleName = detailArgs['circleName'];
        } else {
          detailChallengeId = detailArgs as String? ?? '';
        }
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => ChallengeDetailScreen(
            challengeId: detailChallengeId,
            circleId: detailCircleId,
            circleName: detailCircleName,
          ),
        );
      case Routes.circleChat:
        final chatArgs =
            settings.arguments as Map<String, String>? ?? const {};
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => CircleChatScreen(
            circleId: chatArgs['circleId'] ?? '',
            circleName: chatArgs['circleName'] ?? '',
          ),
        );
      case Routes.kidsMode:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const KidsModeHubScreen(),
        );
      case Routes.kidsStories:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const KidsStoriesScreen(),
        );
      case Routes.storyReader:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => StoryReaderScreen(
            storyId: settings.arguments as String? ?? '',
          ),
        );
      case Routes.familyPrayer:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const FamilyPrayerScreen(),
        );
      case Routes.islamicGame:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const IslamicGameScreen(),
        );
      case Routes.namazTeaching:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const NamazTeachingScreen(),
        );
      case Routes.ritualGuides:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const RitualGuidesHubScreen(),
        );
      case Routes.guideWalkthrough:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => GuideWalkthroughScreen(
            guideId: settings.arguments as String? ?? '',
          ),
        );
      case Routes.wordByWord:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const WordByWordScreen(),
        );
      case Routes.wordByWordDetail:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => WordByWordDetailScreen(
            surahNumber: settings.arguments as int? ?? 0,
          ),
        );
      default:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => _RouteNotFoundScreen(routeName: settings.name),
        );
    }
  }
}

/// Shown when [AppRoutes.onGenerateRoute] is handed a name it doesn't know.
/// Replaces a bare, unthemed, unlocalized `Text('Route not found')` that also
/// left the user with no way back.
class _RouteNotFoundScreen extends StatelessWidget {
  const _RouteNotFoundScreen({this.routeName});

  final String? routeName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final canPop = Navigator.of(context).canPop();

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.explore_off_rounded,
                  size: 48,
                  color: colors.textDim,
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  l10n.routeNotFoundTitle,
                  textAlign: TextAlign.center,
                  style: context.typography.headingMedium,
                ),
                if (routeName != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    l10n.routeNotFoundMessage(routeName!),
                    textAlign: TextAlign.center,
                    style: context.typography.bodySmall,
                  ),
                ],
                const SizedBox(height: AppSpacing.xxl),
                PrimaryButton(
                  label: canPop
                      ? l10n.routeNotFoundGoBack
                      : l10n.routeNotFoundGoHome,
                  icon: Icons.home_rounded,
                  onTap: () {
                    if (canPop) {
                      Navigator.of(context).pop();
                    } else {
                      Navigator.of(
                        context,
                      ).pushNamedAndRemoveUntil(Routes.home, (r) => false);
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
