import 'package:flutter/material.dart';

import 'package:takwa/core/theme/app_theme.dart';
import 'package:takwa/core/widgets/custom_pattern_background.dart';
import 'package:takwa/l10n/app_localizations.dart';
import '../../services/education_content_service.dart';
import '../widgets/feature_header.dart';
import '../widgets/timeline_list.dart';

/// Seerah Timeline: the life of Prophet Muhammad ﷺ from birth to his
/// passing, filterable by era (early life / Makkah / Madinah).
class SeerahTimelineScreen extends StatefulWidget {
  const SeerahTimelineScreen({super.key});

  @override
  State<SeerahTimelineScreen> createState() => _SeerahTimelineScreenState();
}

class _SeerahTimelineScreenState extends State<SeerahTimelineScreen> {
  final _service = const EducationContentService();
  String? _eraId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return Scaffold(
      backgroundColor: context.colors.background,
      body: Stack(
        children: [
          const Positioned.fill(
            child: CustomPatternBackground(
              pattern: BackgroundPattern.adhkar,
            ),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                IslamicEducationHeader(
                  title: l10n.seerahTimelineTitle,
                  subtitle: l10n.seerahTimelineSubtitle,
                ),
                Expanded(
                  child: TimelineListView(
                    eras: _service.seerahEras(),
                    events: _service.seerahEvents(eraId: _eraId),
                    selectedEraId: _eraId,
                    onEraSelected: (id) => setState(() => _eraId = id),
                    isArabic: isArabic,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
