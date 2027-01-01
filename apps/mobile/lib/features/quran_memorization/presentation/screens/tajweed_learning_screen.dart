// Tajweed Learning Screen
//
// Interactive Tajweed learning with rules, examples, and quizzes.

import 'package:flutter/material.dart';
import 'package:takwa/l10n/app_localizations.dart';
import 'package:takwa/features/quran_memorization/services/tajweed_learning_service.dart';
import 'package:takwa/core/theme/app_theme.dart';
import 'package:takwa/core/widgets/takwa_loading_indicator.dart';

/// Screen for learning Tajweed interactively.
class TajweedLearningScreen extends StatefulWidget {
  const TajweedLearningScreen({super.key});

  @override
  State<TajweedLearningScreen> createState() => _TajweedLearningScreenState();
}

class _TajweedLearningScreenState extends State<TajweedLearningScreen> {
  String? _selectedCategory;
  TajweedRule? _selectedRule;

  @override
  void initState() {
    super.initState();
    TajweedLearningService.initialize();
    // Select first category by default
    if (TajweedLearningService.categories.isNotEmpty) {
      _selectedCategory = TajweedLearningService.categories.first;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        title: Text(l10n.tajweedLearningTitle),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        actions: [
          IconButton(
            icon: const Icon(Icons.quiz),
            onPressed: () => _showQuiz(context, l10n),
            tooltip: 'Take Quiz',
          ),
        ],
      ),
      body: _isLoading(context)
          ? const TakwaLoadingIndicator()
          : Row(
              children: [
                // Category sidebar
                _CategorySidebar(
                  categories: TajweedLearningService.categories,
                  categoryDescriptions: TajweedLearningService.categoryDescriptions,
                  selectedCategory: _selectedCategory,
                  onCategorySelected: (category) {
                    setState(() {
                      _selectedCategory = category;
                      _selectedRule = null;
                    });
                  },
                ),
                // Content area
                Expanded(
                  child: _selectedCategory == null
                      ? const Center(child: Text('Select a category'))
                      : _buildCategoryContent(context, l10n),
                ),
              ],
            ),
    );
  }

  bool get _isLoading {
    // Would check if service is loaded
    return TajweedLearningService.categories.isEmpty;
  }

  Widget _buildCategoryContent(BuildContext context, AppLocalizations l10n) {
    final rules = TajweedLearningService.getRulesByCategory(_selectedCategory!);

    if (rules == null || rules.isEmpty) {
      return const Center(child: Text('No rules in this category'));
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Category description
        if (TajweedLearningService.categoryDescriptions[_selectedCategory] != null)
          _CategoryDescription(
            title: _selectedCategory!,
            description: TajweedLearningService.categoryDescriptions[_selectedCategory]!,
          ),
        const SizedBox(height: 16),

        // Rules list
        ...rules.map((rule) => _TajweedRuleCard(
              rule: rule,
              onTap: () => _showRuleDetail(context, rule, l10n),
              onPlayAudio: () {
                // Would play audio
              },
            )),
      ],
    );
  }

  void _showRuleDetail(BuildContext context, TajweedRule rule, AppLocalizations l10n) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => _RuleDetailSheet(
        rule: rule,
        onClose: () => Navigator.pop(context),
        onPlayAudio: () {
          // Would play audio
        },
        onMarkImportant: () {
          // Would mark as important
        },
      ),
    );
  }

  void _showQuiz(BuildContext context, AppLocalizations l10n) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => _QuizSheet(
        questions: TajweedLearningService.getQuizQuestions(),
        onClose: () => Navigator.pop(context),
        onAnswer: (questionId, selectedIndex) {
          final isCorrect = TajweedLearningService.checkAnswer(questionId, selectedIndex);
          // Would show result
        },
      ),
    );
  }
}

class _CategorySidebar extends StatelessWidget {
  final List<String> categories;
  final Map<String, String> categoryDescriptions;
  final String? selectedCategory;
  final ValueChanged<String> onCategorySelected;

  const _CategorySidebar({
    required this.categories,
    required this.categoryDescriptions,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 160,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        border: Border(
          right: BorderSide(
            color: Theme.of(context).dividerColor,
          ),
        ),
      ),
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = category == selectedCategory;

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: ChoiceChip(
              label: Text(
                _getCategoryTitle(category),
                style: TextStyle(
                  color: isSelected
                      ? Theme.of(context).colorScheme.onPrimary
                      : Theme.of(context).colorScheme.onSurface,
                ),
              ),
              selected: isSelected,
              onSelected: (_) => onCategorySelected(category),
              avatar: isSelected
                  ? Icon(Icons.check, size: 16)
                  : null,
            ),
          );
        },
      ),
    );
  }

  String _getCategoryTitle(String category) {
    final titles = {
      'makharij': 'Articulation Points',
      'ghunnah': 'Ghunnah',
      'qalqalah': 'Qalqalah',
      'madd': 'Madd',
      'tafkheem': 'Tafkheem/Tarqeeq',
      'laam_rules': 'Laam & Raa',
      'nouani_qaida': 'Nourani Qaida',
    };
    return titles[category] ?? category;
  }
}

class _CategoryDescription extends StatelessWidget {
  final String title;
  final String description;

  const _CategoryDescription({
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.3),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              description,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _TajweedRuleCard extends StatelessWidget {
  final TajweedRule rule;
  final VoidCallback onTap;
  final VoidCallback onPlayAudio;

  const _TajweedRuleCard({
    required this.rule,
    required this.onTap,
    required this.onPlayAudio,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Icon
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: rule.isImportant
                      ? theme.colorScheme.primary.withValues(alpha: 0.2)
                      : theme.colorScheme.surfaceContainerHighest,
                ),
                child: rule.isImportant
                    ? const Icon(Icons.star, color: Colors.amber, size: 20)
                    : const Icon(Icons.menu_book, size: 20),
              ),
              const SizedBox(width: 12),
              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      rule.title,
                      style: theme.textTheme.bodyLarge,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      rule.description,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              // Audio button
              IconButton(
                icon: const Icon(Icons.play_arrow),
                onPressed: onPlayAudio,
                tooltip: 'Play audio',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RuleDetailSheet extends StatelessWidget {
  final TajweedRule rule;
  final VoidCallback onClose;
  final VoidCallback onPlayAudio;
  final VoidCallback onMarkImportant;

  const _RuleDetailSheet({
    required this.rule,
    required this.onClose,
    required this.onPlayAudio,
    required this.onMarkImportant,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppBar(
            title: Text(rule.title),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: onClose,
            ),
            actions: [
              IconButton(
                icon: Icon(
                  rule.isImportant ? Icons.star : Icons.star_border,
                  color: rule.isImportant ? Colors.amber : null,
                ),
                onPressed: onMarkImportant,
              ),
              IconButton(
                icon: const Icon(Icons.play_arrow),
                onPressed: onPlayAudio,
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Arabic name
                  if (rule.arabicName.isNotEmpty)
                    Card(
                      color: theme.colorScheme.surfaceContainerHighest,
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text(
                          rule.arabicName,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontFamily: 'Arabic',
                              ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),

                  // Description
                  Text(
                    rule.description,
                    style: theme.textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 16),

                  // Details
                  Text(
                    rule.details,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontFamily: 'Courier',
                    ),
                    maxLines: 10,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 16),

                  // Examples
                  if (rule.examples.isNotEmpty) ...[
                    Text(
                      'Examples',
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 8),
                    ...rule.examples.map((example) => Card(
                          child: ListTile(
                            leading: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: theme.colorScheme.primary.withValues(alpha: 0.2),
                              ),
                              child: Center(
                                child: Text(
                                  example.arabic,
                                  style: const TextStyle(fontSize: 18),
                                ),
                              ),
                            ),
                            title: Text(example.text),
                            subtitle: Text(
                              example.rule,
                              style: theme.textTheme.bodySmall,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuizSheet extends StatefulWidget {
  final List<TajweedQuizQuestion> questions;
  final VoidCallback onClose;
  final Function(String, int) onAnswer;

  const _QuizSheet({
    required this.questions,
    required this.onClose,
    required this.onAnswer,
  });

  @override
  State<_QuizSheet> createState() => _QuizSheetState();
}

class _QuizSheetState extends State<_QuizSheet> {
  int _currentQuestionIndex = 0;
  int? _selectedOption;

  @override
  Widget build(BuildContext context) {
    if (widget.questions.isEmpty) {
      return const Center(child: Text('No questions available'));
    }

    final question = widget.questions[_currentQuestionIndex];

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppBar(
            title: Text('Tajweed Quiz'),
            leading: IconButton(
              icon: const Icon(Icons.close),
              onPressed: widget.onClose,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Progress
                LinearProgressIndicator(
                  value: (_currentQuestionIndex + 1) / widget.questions.length,
                ),
                const SizedBox(height: 16),

                // Question
                Text(
                  '${_currentQuestionIndex + 1}. ${question.question}',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),

                // Options
                RadioGroup<int>(
                  groupValue: _selectedOption,
                  onChanged: (v) => setState(() => _selectedOption = v),
                  child: Column(
                    children: [
                      ...question.options.asMap().entries.map((entry) {
                        final index = entry.key;
                        final option = entry.value;
                        final isSelected = _selectedOption == index;

                        return ListTile(
                          leading: Radio<int>(value: index),
                    title: Text(option),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: BorderSide(
                        color: isSelected
                            ? Theme.of(context).colorScheme.primary
                            : Colors.grey,
                      ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Submit button
                ElevatedButton(
                  onPressed: _selectedOption != null
                      ? () {
                          widget.onAnswer(
                            question.id,
                            _selectedOption!,
                          );
                          // Would show result
                        }
                      : null,
                  child: const Text('Submit'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
