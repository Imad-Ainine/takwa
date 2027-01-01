import 'package:flutter/material.dart';

import 'package:takwa/core/theme/app_theme.dart';
import 'package:takwa/core/widgets/custom_pattern_background.dart';
import 'package:takwa/l10n/app_localizations.dart';
import '../../services/education_content_service.dart';
import '../widgets/feature_header.dart';
import '../widgets/timeline_list.dart';

/// Islamic History: milestones of Islamic civilization from the
/// Rashidun caliphate to the modern era, filterable by era.
class IslamicHistoryScreen extends StatefulWidget {
  const IslamicHistoryScreen({super.key});

  @override
  State<IslamicHistoryScreen> createState() => _IslamicHistoryScreenState();
}

class _IslamicHistoryScreenState extends State<IslamicHistoryScreen> {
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
                  title: l10n.islamicHistoryTitle,
                  subtitle: l10n.islamicHistorySubtitle,
                ),
                Expanded(
                  child: TimelineListView(
                    eras: _service.historyEras(),
                    events: _service.historyEvents(eraId: _eraId),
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
