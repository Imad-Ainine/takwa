import 'dart:async';

import 'package:flutter/material.dart';

import 'package:takwa/core/theme/app_theme.dart';
import 'package:takwa/core/widgets/custom_pattern_background.dart';
import 'package:takwa/l10n/app_localizations.dart';
import '../../data/quiz_questions.dart';
import '../../services/kids_game_service.dart';
import '../../services/kids_rewards_service.dart';
import '../widgets/feature_header.dart';

enum _GamePhase { select, playing, finished }

/// Islamic Quiz Game: pick a category, answer five questions with
/// instant feedback, and earn a star for every correct answer.
class IslamicGameScreen extends StatefulWidget {
  const IslamicGameScreen({super.key});

  @override
  State<IslamicGameScreen> createState() => _IslamicGameScreenState();
}

class _IslamicGameScreenState extends State<IslamicGameScreen> {
  final _game = const KidsGameService();

  _GamePhase _phase = _GamePhase.select;
  QuizCategory? _category;
  List<QuizQuestion> _round = const [];
  int _index = 0;
  int? _selected;
  int _starsGranted = 0;
  bool _recording = false;

  static const _categoryColors = <QuizCategory, Color>{
    QuizCategory.prophets: Color(0xFF2E8B72),
    QuizCategory.quran: Color(0xFF5B5BD6),
    QuizCategory.seerah: Color(0xFFB0528A),
    QuizCategory.salah: Color(0xFF3E7C59),
  };

  static const _categoryIcons = <QuizCategory, IconData>{
    QuizCategory.prophets: Icons.person_rounded,
    QuizCategory.quran: Icons.menu_book_rounded,
    QuizCategory.seerah: Icons.mosque_rounded,
    QuizCategory.salah: Icons.schedule_rounded,
  };

  int get _scoreSoFar {
    var score = 0;
    for (var i = 0; i < _answers.length; i++) {
      if (i < _round.length && _answers[i] == _round[i].correctIndex) {
        score++;
      }
    }
    return score;
  }

  final List<int> _answers = [];

  void _startRound(QuizCategory category) {
    setState(() {
      _category = category;
      _round = _game.buildRound(category);
      _index = 0;
      _selected = null;
      _answers.clear();
      _starsGranted = 0;
      _phase = _GamePhase.playing;
    });
  }

  void _pick(int optionIndex) {
    if (_selected != null) return;
    setState(() {
      _selected = optionIndex;
      _answers.add(optionIndex);
    });
  }

  Future<void> _next() async {
    if (_index < _round.length - 1) {
      setState(() {
        _index++;
        _selected = null;
      });
      return;
    }
    // Finished the round: record stars/badges once.
    setState(() => _recording = true);
    final service = await KidsRewardsService.create();
    final grant = await service.recordGameResult(
      correct: _scoreSoFar,
      total: _round.length,
    );
    if (!mounted) return;
    setState(() {
      _starsGranted = grant.starsGranted;
      _recording = false;
      _phase = _GamePhase.finished;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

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
                KidsFeatureHeader(
                  title: l10n.islamicGameTitle,
                  subtitle: l10n.islamicGameSubtitle,
                ),
                Expanded(
                  child: switch (_phase) {
                    _GamePhase.select => _buildSelect(context, l10n),
                    _GamePhase.playing => _buildPlaying(context, l10n),
                    _GamePhase.finished => _buildFinished(context, l10n),
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelect(BuildContext context, AppLocalizations l10n) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        for (final category in QuizCategory.values) ...[
          Material(
            color: _categoryColors[category],
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: InkWell(
              onTap: () => _startRound(category),
              borderRadius: BorderRadius.circular(AppRadius.lg),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Row(
                  children: [
                    Icon(
                      _categoryIcons[category],
                      size: 40,
                      color: Colors.white,
                    ),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(
                      child: Text(
                        quizCategoryLabel(category, l10n),
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ),
                    const Icon(
                      Icons.play_arrow_rounded,
                      size: 36,
                      color: Colors.white,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
      ],
    );
  }

  Widget _buildPlaying(BuildContext context, AppLocalizations l10n) {
    if (_round.isEmpty) return const SizedBox.shrink();
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final question = _round[_index];
    final color = _categoryColors[_category] ?? context.colors.goldText;
    final answeredCorrectly =
        _selected != null && _selected == question.correctIndex;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Row(
            children: [
              Text(
                '${l10n.storyPageOfLabel} ${_index + 1}/${_round.length}',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: context.colors.goldText,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: context.colors.goldDim,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.star_rounded,
                      size: 20,
                      color: context.colors.goldText,
                    ),
                    const SizedBox(width: AppSpacing.xxs),
                    Text(
                      '${l10n.gameScoreLabel}: $_scoreSoFar',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: context.colors.goldText,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.xl),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
                child: Text(
                  question.question(isArabic),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              for (var i = 0; i < question.options(isArabic).length; i++) ...[
                _OptionButton(
                  label: question.options(isArabic)[i],
                  state: _selected == null
                      ? _OptionState.idle
                      : i == question.correctIndex
                      ? _OptionState.correct
                      : i == _selected
                      ? _OptionState.wrong
                      : _OptionState.idle,
                  onTap: () => _pick(i),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              if (_selected != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  answeredCorrectly
                      ? l10n.gameCorrectLabel
                      : l10n.gameWrongLabel,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: answeredCorrectly
                        ? const Color(0xFF2E9E5B)
                        : const Color(0xFFD64545),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                FilledButton(
                  onPressed: _recording ? null : () => unawaited(_next()),
                  style: FilledButton.styleFrom(
                    backgroundColor: color,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.md,
                    ),
                  ),
                  child: Text(l10n.storyNextButton),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFinished(BuildContext context, AppLocalizations l10n) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.emoji_events_rounded,
              size: 90,
              color: context.colors.goldText,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              l10n.gameFinishedTitle,
              style: Theme.of(
                context,
              ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              '${l10n.gameScoreLabel}: $_scoreSoFar/${_round.length}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (_starsGranted > 0) ...[
              const SizedBox(height: AppSpacing.sm),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.star_rounded,
                    color: context.colors.goldText,
                    size: 28,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    '$_starsGranted ${l10n.gameStarsEarnedLabel}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: context.colors.goldText,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: AppSpacing.xl),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _category == null
                    ? null
                    : () => _startRound(_category!),
                style: FilledButton.styleFrom(
                  backgroundColor: context.colors.goldDim,
                  foregroundColor: context.colors.goldText,
                  padding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.md,
                  ),
                ),
                child: Text(l10n.gamePlayAgainButton),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => setState(() => _phase = _GamePhase.select),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.md,
                  ),
                ),
                child: Text(l10n.gameExitButton),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _OptionState { idle, correct, wrong }

class _OptionButton extends StatelessWidget {
  const _OptionButton({
    required this.label,
    required this.state,
    required this.onTap,
  });

  final String label;
  final _OptionState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color fg;
    switch (state) {
      case _OptionState.correct:
        bg = const Color(0xFF2E9E5B);
        fg = Colors.white;
      case _OptionState.wrong:
        bg = const Color(0xFFD64545);
        fg = Colors.white;
      case _OptionState.idle:
        bg = Theme.of(context).colorScheme.surface;
        fg = Theme.of(context).textTheme.bodyLarge?.color ?? Colors.black;
    }
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: context.colors.gold.withValues(alpha: 0.35),
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(color: fg),
          ),
        ),
      ),
    );
  }
}
