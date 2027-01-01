import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:takwa/core/supabase/supabase_config.dart';
import 'package:takwa/core/supabase/supabase_service.dart';
import 'package:takwa/core/theme/app_theme.dart';
import 'package:takwa/core/widgets/custom_pattern_background.dart';
import 'package:takwa/core/widgets/primary_button.dart';
import 'package:takwa/core/widgets/takwa_loading_indicator.dart';
import 'package:takwa/l10n/app_localizations.dart';
import '../../data/ask_scholar_models.dart';
import '../../data/scholars.dart';
import '../../services/ask_scholar_service.dart';
import '../widgets/feature_header.dart';
import 'package:takwa/core/widgets/salah3d_icon.dart';

/// Ask a Scholar: verified panel, a validated ask form, the user's own
/// questions with their status/answers, and a pre-answered FAQ.
///
/// Local-first with server sync (AskScholarService): submissions are
/// stored on-device first and pushed to `scholar_questions`
/// best-effort; on open, server questions (with scholar answers) and
/// the server scholar panel are merged in, falling back to the
/// bundled panel and local copies whenever the backend is offline.
class AskScholarScreen extends ConsumerStatefulWidget {
  const AskScholarScreen({super.key});

  @override
  ConsumerState<AskScholarScreen> createState() => _AskScholarScreenState();
}

class _AskScholarScreenState extends ConsumerState<AskScholarScreen> {
  AskScholarService? _service;
  List<ScholarQuestion> _mine = const [];
  List<Scholar> _scholars = kScholars;
  int _tab = 0; // 0 ask · 1 mine · 2 faq
  String _categoryId = 'prayer';
  bool _submitting = false;

  final _questionController = TextEditingController();
  final _nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _questionController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  /// The Supabase service when the backend is initialized (it may
  /// not be in guest/offline shells); null keeps the screen purely
  /// local, exactly as it behaved before sync existed.
  SupabaseService? _trySupabaseService() {
    try {
      return ref.read(supabaseServiceProvider);
    } catch (_) {
      return null;
    }
  }

  Future<void> _load() async {
    final service = await AskScholarService.create(
      supabase: _trySupabaseService(),
    );
    if (!mounted) return;
    setState(() {
      _service = service;
      _mine = service.loadQuestions();
    });
    // Best-effort refresh: scholar answers + the live panel. Both
    // calls fall back to local/bundled data on any failure.
    final synced = await service.syncQuestions();
    final scholars = await service.fetchScholars();
    if (!mounted) return;
    setState(() {
      _mine = synced;
      _scholars = scholars;
    });
  }

  void _reload() {
    final service = _service;
    if (service == null) return;
    setState(() => _mine = service.loadQuestions());
  }

  Future<void> _submit() async {
    final service = _service;
    if (service == null || _submitting) return;
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);

    if (_questionController.text.trim().length <
        AskScholarService.minQuestionLength) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.askScholarTooShort)),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      await service.submit(
        question: _questionController.text,
        name: _nameController.text,
        categoryId: _categoryId,
      );
    } on ArgumentError {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.askScholarTooShort)),
      );
      return;
    } finally {
      if (mounted) setState(() => _submitting = false);
    }

    if (!mounted) return;
    _questionController.clear();
    _nameController.clear();
    messenger.showSnackBar(SnackBar(content: Text(l10n.askScholarSent)));
    _reload();
    setState(() => _tab = 1);
  }

  Future<void> _delete(String id) async {
    final service = _service;
    if (service == null) return;
    await service.deleteQuestion(id);
    if (!mounted) return;
    _reload();
  }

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
                  title: l10n.askScholarTitle,
                  subtitle: l10n.askScholarSubtitle,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  child: Wrap(
                    spacing: AppSpacing.sm,
                    children: [
                      ChoiceChip(
                        label: Text(l10n.askScholarTabAsk),
                        selected: _tab == 0,
                        onSelected: (_) => setState(() => _tab = 0),
                      ),
                      ChoiceChip(
                        label: Text(l10n.askScholarTabMine),
                        selected: _tab == 1,
                        onSelected: (_) => setState(() => _tab = 1),
                      ),
                      ChoiceChip(
                        label: Text(l10n.askScholarTabFaq),
                        selected: _tab == 2,
                        onSelected: (_) => setState(() => _tab = 2),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Expanded(
                  child: _service == null
                      ? const Center(child: TakwaLoadingIndicator())
                      : switch (_tab) {
                          1 => _buildMine(context, l10n, isArabic),
                          2 => _buildFaq(context, isArabic),
                          _ => _buildAsk(context, l10n, isArabic),
                        },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAsk(
    BuildContext context,
    AppLocalizations l10n,
    bool isArabic,
  ) {
    final service = _service!;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        Text(
          l10n.askScholarPanelTitle,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            color: context.colors.goldText,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          height: 158,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _scholars.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
            itemBuilder: (context, i) {
              final scholar = _scholars[i];
              final name = isArabic ? scholar.nameAr : scholar.nameEn;
              final initials = name
                  .split(' ')
                  .where((w) => w.isNotEmpty)
                  .take(2)
                  .map((w) => w[0])
                  .join();
              return Container(
                width: 196,
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(
                    color: context.colors.gold.withValues(alpha: 0.3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: context.colors.goldDim,
                          child: Text(
                            initials,
                            style: TextStyle(
                              color: context.colors.goldText,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            name,
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.bold),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (scholar.verified)
                          Icon(
                            Icons.verified_rounded,
                            size: 18,
                            color: context.colors.goldText,
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      isArabic
                          ? scholar.specializationAr
                          : scholar.specializationEn,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: context.colors.goldText,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      isArabic
                          ? scholar.affiliationAr
                          : scholar.affiliationEn,
                      style: Theme.of(context).textTheme.bodySmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        DropdownButtonFormField<String>(
          initialValue: _categoryId,
          decoration: InputDecoration(
            labelText: l10n.askScholarCategoryLabel,
            filled: true,
            fillColor: Theme.of(context).colorScheme.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
          ),
          items: [
            for (final c in kScholarQuestionCategories)
              DropdownMenuItem(
                value: c.id,
                child: Text(isArabic ? c.titleAr : c.titleEn),
              ),
          ],
          onChanged: _submitting
              ? null
              : (value) {
                  if (value != null) setState(() => _categoryId = value);
                },
        ),
        const SizedBox(height: AppSpacing.md),
        TextField(
          controller: _questionController,
          minLines: 4,
          maxLines: 7,
          enabled: !_submitting,
          decoration: InputDecoration(
            labelText: l10n.askScholarQuestionLabel,
            hintText: l10n.askScholarQuestionHint,
            filled: true,
            fillColor: Theme.of(context).colorScheme.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        TextField(
          controller: _nameController,
          enabled: !_submitting,
          decoration: InputDecoration(
            labelText: l10n.askScholarNameLabel,
            filled: true,
            fillColor: Theme.of(context).colorScheme.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        PrimaryButton(
          label: l10n.askScholarSubmit,
          isLoading: _submitting,
          onTap: _submitting ? null : _submit,
        ),
      ],
    );
  }

  Widget _buildMine(
    BuildContext context,
    AppLocalizations l10n,
    bool isArabic,
  ) {
    if (_mine.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Salah3DIcon('tajweed',
                size: 48,
                color: context.colors.goldText,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                l10n.askScholarEmptyMine,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      );
    }
    // Newest first for display (storage keeps insertion order).
    final questions = _mine.reversed.toList();
    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.lg),
      itemCount: questions.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, i) {
        final q = questions[i];
        final answered = q.status == ScholarQuestionStatus.answered;
        return Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: context.colors.gold.withValues(alpha: 0.25),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      q.question,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline_rounded, size: 20),
                    tooltip: l10n.askScholarDelete,
                    onPressed: () => unawaited(_delete(q.id)),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _StatusChip(
                    icon: answered
                        ? Icons.check_circle_rounded
                        : Icons.hourglass_top_rounded,
                    label: answered
                        ? l10n.askScholarAnswered
                        : l10n.askScholarPending,
                  ),
                  Text(
                    scholarCategoryTitle(q.categoryId, isArabic),
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  Text(
                    '${q.createdAt.day}/${q.createdAt.month}/${q.createdAt.year}',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                ],
              ),
              if (answered && q.answer != null) ...[
                const Divider(height: AppSpacing.lg),
                Text(
                  q.answer!,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(height: 1.55),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildFaq(BuildContext context, bool isArabic) {
    final service = _service!;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        for (final item in service.faqItems())
          Container(
            margin: const EdgeInsets.only(bottom: AppSpacing.md),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(
                color: context.colors.gold.withValues(alpha: 0.25),
              ),
            ),
            child: ExpansionTile(
              title: Text(
                isArabic ? item.questionAr : item.questionEn,
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                scholarCategoryTitle(item.categoryId, isArabic),
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: context.colors.goldText,
                ),
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    0,
                    AppSpacing.lg,
                    AppSpacing.lg,
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      isArabic ? item.answerAr : item.answerEn,
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(height: 1.55),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: context.colors.goldDim,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: context.colors.goldText),
          const SizedBox(width: AppSpacing.xxs),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: context.colors.goldText,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
