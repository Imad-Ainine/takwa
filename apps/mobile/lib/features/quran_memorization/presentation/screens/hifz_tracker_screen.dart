// Hifz Tracker Screen
//
// Main screen for tracking Quran memorization progress.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:takwa/l10n/app_localizations.dart';
import 'package:takwa/features/quran_memorization/data/hifz_tracker.dart';
import 'package:takwa/features/quran_memorization/services/hifz_tracker_service.dart';
import 'package:takwa/core/theme/app_theme.dart';
import 'package:takwa/core/widgets/takwa_loading_indicator.dart';

/// Main screen for Hifz (memorization) tracking.
class HifzTrackerScreen extends ConsumerStatefulWidget {
  const HifzTrackerScreen({super.key});

  @override
  ConsumerState<HifzTrackerScreen> createState() => _HifzTrackerScreenState();
}

class _HifzTrackerScreenState extends ConsumerState<HifzTrackerScreen> {
  @override
  void initState() {
    super.initState();
    HifzTrackerService.initialize();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final stats = HifzTrackerService.calculateStats();

    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        title: Text(l10n.hifzTrackerTitle),
        backgroundColor: AppTheme.dark(context).scaffoldBackgroundColor,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddSectionDialog(context, l10n),
            tooltip: 'Add section',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          // Refresh data
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Stats Card
              _StatsCard(
                totalPages: stats.totalPagesMemorized,
                totalSessions: stats.totalSessions,
                totalHours: stats.totalHours,
                currentStreak: stats.currentStreak,
                longestStreak: stats.longestStreak,
                weeklyAverage: stats.weeklyAveragePages,
                monthlyAverage: stats.monthlyAveragePages,
              ),
              const SizedBox(height: 16),

              // Section Progress
              _SectionTitle(title: l10n.myMemorizationProgress),
              const SizedBox(height: 8),
              _SectionsList(
                sections: HifzTrackerService.getSections(),
                onSectionTap: (section) => _showSectionDetail(context, section, l10n),
              ),
              const Divider(height: 32),

              // Goals
              _SectionTitle(title: l10n.myGoals),
              const SizedBox(height: 8),
              _GoalsList(
                goals: HifzTrackerService.getGoals(),
                onGoalTap: (goal) => _showGoalDetail(context, goal, l10n),
                onAddGoal: () => _showAddGoalDialog(context, l10n),
              ),
              const Divider(height: 32),

              // Recent Sessions
              _SectionTitle(title: l10n.recentSessions),
              const SizedBox(height: 8),
              _RecentSessionsList(
                sessions: HifzTrackerService.getCurrentWeekSessions(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddSectionDialog(BuildContext context, AppLocalizations l10n) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => _AddSectionForm(
        onSave: (name, surahName, startPage, endPage, type) {
          HifzTrackerService.addSection(
            name: name,
            surahName: surahName,
            startPage: startPage,
            endPage: endPage,
            type: type,
          );
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.sectionAdded)),
          );
        },
      ),
    );
  }

  void _showSectionDetail(BuildContext context, MemorizationSection section, AppLocalizations l10n) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => _SectionDetailSheet(
        section: section,
        onUpdateProgress: (pages) {
          HifzTrackerService.updateProgress(section.id, pages);
          Navigator.pop(context);
          setState(() {});
        },
      ),
    );
  }

  void _showAddGoalDialog(BuildContext context, AppLocalizations l10n) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => _AddGoalForm(
        onSave: (name, pages, startDate, endDate, daily, dailyPages) {
          HifzTrackerService.addGoal(
            name: name,
            targetPages: pages,
            startDate: startDate,
            targetEndDate: endDate,
            dailyTarget: daily,
            dailyTargetPages: dailyPages,
          );
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.goalAdded)),
          );
        },
      ),
    );
  }

  void _showGoalDetail(BuildContext context, HifzGoal goal, AppLocalizations l10n) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => _GoalDetailSheet(
        goal: goal,
        onUpdate: (updatedGoal) {
          HifzTrackerService.updateGoal(goal.id, updatedGoal);
          Navigator.pop(context);
          setState(() {});
        },
        onDelete: () {
          HifzTrackerService.deleteGoal(goal.id);
          Navigator.pop(context);
          setState(() {});
        },
      ),
    );
  }
}

class _StatsCard extends StatelessWidget {
  final int totalPages;
  final int totalSessions;
  final int totalHours;
  final int currentStreak;
  final int longestStreak;
  final int weeklyAverage;
  final int monthlyAverage;

  const _StatsCard({
    required this.totalPages,
    required this.totalSessions,
    required this.totalHours,
    required this.currentStreak,
    required this.longestStreak,
    required this.weeklyAverage,
    required this.monthlyAverage,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      color: colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _StatItem(
                  icon: Icons.menu_book,
                  value: '$totalPages',
                  label: 'Pages',
                ),
                _StatItem(
                  icon: Icons.replay,
                  value: '$totalSessions',
                  label: 'Sessions',
                ),
                _StatItem(
                  icon: Icons.timer,
                  value: '${totalHours}h',
                  label: 'Total Hours',
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _StatItem(
                  icon: Icons.local_fire_department,
                  value: '$currentStreak',
                  label: 'Current Streak',
                ),
                _StatItem(
                  icon: Icons.emoji_events,
                  value: '$longestStreak',
                  label: 'Longest Streak',
                ),
                _StatItem(
                  icon: Icons.calendar_today,
                  value: '$weeklyAverage',
                  label: 'Weekly Avg',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _StatItem({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 4),
        Text(value, style: Theme.of(context).textTheme.titleLarge),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: Theme.of(context).colorScheme.secondary,
          ),
    );
  }
}

class _SectionsList extends StatelessWidget {
  final List<MemorizationSection> sections;
  final ValueChanged<MemorizationSection> onSectionTap;

  const _SectionsList({
    required this.sections,
    required this.onSectionTap,
  });

  @override
  Widget build(BuildContext context) {
    if (sections.isEmpty) {
      return Center(child: Text('No sections yet. Add one!'));
    }

    return Column(
      children: sections.map((section) {
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
            child: Text('${section.progress.memorizedPages}/${section.progress.totalPages}'),
          ),
          title: Text(section.name),
          subtitle: Text('${section.surahName} - ${section.type}'),
          trailing: CircularProgressIndicator(
            value: section.progress.completionPercentage / 100,
            strokeWidth: 2,
          ),
          onTap: () => onSectionTap(section),
        );
      }).toList(),
    );
  }
}

class _GoalsList extends StatelessWidget {
  final List<HifzGoal> goals;
  final ValueChanged<HifzGoal> onGoalTap;
  final VoidCallback onAddGoal;

  const _GoalsList({
    required this.goals,
    required this.onGoalTap,
    required this.onAddGoal,
  });

  @override
  Widget build(BuildContext context) {
    if (goals.isEmpty) {
      return Center(
        child: TextButton(
          onPressed: onAddGoal,
          child: const Text('Add your first goal'),
        ),
      );
    }

    return Column(
      children: goals.map((goal) {
        return ListTile(
          leading: Icon(
            Icons.flag,
            color: Theme.of(context).colorScheme.primary,
          ),
          title: Text(goal.name),
          subtitle: Text('${goal.targetPages} pages'),
          trailing: goal.dailyTarget
              ? Text('${goal.calculateDailyPagesNeeded()} pages/day')
              : null,
          onTap: () => onGoalTap(goal),
        );
      }).toList(),
    );
  }
}

class _RecentSessionsList extends StatelessWidget {
  final List<HifzSession> sessions;

  const _RecentSessionsList({required this.sessions});

  @override
  Widget build(BuildContext context) {
    if (sessions.isEmpty) {
      return const Center(child: Text('No sessions this week'));
    }

    return Column(
      children: sessions.take(5).map((session) {
        return ListTile(
          leading: Icon(
            Icons.book,
            color: session.completed ? Colors.green : Colors.orange,
          ),
          title: Text('${session.startPage}-${session.endPage}'),
          subtitle: Text('${session.durationMinutes} min'),
          trailing: Text(
            _formatDate(session.date),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        );
      }).toList(),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final sessionDate = DateTime(date.year, date.month, date.day);

    if (sessionDate.isAtSameMomentAs(today)) {
      return 'Today';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}

// Form widgets - fixed version
import 'package:flutter/material.dart';
import 'package:takwa/l10n/app_localizations.dart';
import 'package:takwa/features/quran_memorization/data/hifz_tracker.dart';

// _SectionDetailSheet widget - fixed version
class _SectionDetailSheet extends StatefulWidget {
  final MemorizationSection section;
  final ValueChanged<int> onUpdateProgress;

  const _SectionDetailSheet({
    required this.section,
    required this.onUpdateProgress,
  });

  @override
  State<_SectionDetailSheet> createState() => _SectionDetailSheetState();
}

class _SectionDetailSheetState extends State<_SectionDetailSheet> {
  final _pagesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _pagesController.text = widget.section.progress.memorizedPages.toString();
  }

  @override
  void dispose() {
    _pagesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppBar(
            title: Text(widget.section.name),
            leading: IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${widget.section.surahName} - ${widget.section.type}'),
                const SizedBox(height: 16),
                LinearProgressIndicator(
                  value: widget.section.progress.completionPercentage / 100,
                ),
                const SizedBox(height: 8),
                Text(
                  '${widget.section.progress.memorizedPages} / ${widget.section.progress.totalPages} pages',
                ),
                const SizedBox(height: 16),
                Text('Update Progress'),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _pagesController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Memorized Pages'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () {
                        final pages = int.tryParse(_pagesController.text);
                        if (pages != null) {
                          widget.onUpdateProgress(pages);
                        }
                      },
                      child: const Text('Update'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Form widgets
class _AddSectionForm extends StatefulWidget {
  final Function(String, String, int, int, String) onSave;

  const _AddSectionForm({required this.onSave});

  @override
  State<_AddSectionForm> createState() => _AddSectionFormState();
}

class _AddSectionFormState extends State<_AddSectionForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _surahController = TextEditingController();
  final _startPageController = TextEditingController();
  final _endPageController = TextEditingController();
  String _type = 'surah';

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16,
        right: 16,
        top: 16,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Section Name'),
              validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _surahController,
              decoration: const InputDecoration(labelText: 'Surah Name'),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _startPageController,
                    decoration: const InputDecoration(labelText: 'Start Page'),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: _endPageController,
                    decoration: const InputDecoration(labelText: 'End Page'),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            DropdownButton<String>(
              value: _type,
              items: const [
                DropdownMenuItem(value: 'surah', child: Text('Surah')),
                DropdownMenuItem(value: 'juz', child: Text('Juz')),
                DropdownMenuItem(value: 'hizb', child: Text('Hizb')),
                DropdownMenuItem(value: 'rub', child: Text('Rub')),
              ],
              onChanged: (v) => setState(() => _type = v!),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _save,
                  child: const Text('Save'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      final name = _nameController.text;
      final surah = _surahController.text;
      final start = int.tryParse(_startPageController.text) ?? 1;
      final end = int.tryParse(_endPageController.text) ?? start + 10;
      widget.onSave(name, surah, start, end, _type);
    }
  }
}

class _AddGoalForm extends StatefulWidget {
  final Function(String, int, DateTime, DateTime?, bool, int?) onSave;

  const _AddGoalForm({required this.onSave});

  @override
  State<_AddGoalForm> createState() => _AddGoalFormState();
}

class _AddGoalFormState extends State<_AddGoalForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _pagesController = TextEditingController();
  DateTime _startDate = DateTime.now();
  DateTime? _endDate;
  bool _dailyTarget = false;
  int? _dailyPages;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16,
        right: 16,
        top: 16,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Goal Name'),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _pagesController,
              decoration: const InputDecoration(labelText: 'Target Pages'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 8),
            ListTile(
              title: const Text('Start Date'),
              subtitle: Text(_formatDate(_startDate)),
              trailing: IconButton(
                icon: const Icon(Icons.calendar_today),
                onPressed: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: _startDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2030),
                  );
                  if (date != null) {
                    setState(() => _startDate = date);
                  }
                },
              ),
            ),
            SwitchListTile(
              title: const Text('Daily Target'),
              subtitle: const Text('Set daily page target'),
              value: _dailyTarget,
              onChanged: (v) => setState(() => _dailyTarget = v),
            ),
            if (_dailyTarget) ...[
              TextFormField(
                decoration: const InputDecoration(labelText: 'Daily Pages'),
                keyboardType: TextInputType.number,
                onChanged: (v) => _dailyPages = int.tryParse(v),
              ),
            ],
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _save,
                  child: const Text('Save'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      widget.onSave(
        _nameController.text,
        int.tryParse(_pagesController.text) ?? 100,
        _startDate,
        _endDate,
        _dailyTarget,
        _dailyPages,
      );
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}

                          _pagesController.text,
                        );
                        if (pages != null) {
                          onUpdateProgress(pages);
                        }
                      },
                      child: const Text('Update'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GoalDetailSheet extends StatelessWidget {
  final HifzGoal goal;
  final ValueChanged<HifzGoal> onUpdate;
  final VoidCallback onDelete;

  const _GoalDetailSheet({
    required this.goal,
    required this.onUpdate,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppBar(
            title: Text(goal.name),
            leading: IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () {
                  // Would open edit dialog
                  Navigator.pop(context);
                },
              ),
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: onDelete,
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Target: ${goal.targetPages} pages'),
                const SizedBox(height: 8),
                Text('Start: ${_formatDate(goal.startDate)}'),
                if (goal.targetEndDate != null)
                  Text('Target: ${_formatDate(goal.targetEndDate!)}'),
                const SizedBox(height: 8),
                if (goal.dailyTarget)
                  Text(
                    'Daily: ${goal.calculateDailyPagesNeeded()} pages/day',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    // Would open update dialog
                    Navigator.pop(context);
                  },
                  child: Text(l10n.editGoal),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: onDelete,
                  child: Text(
                    l10n.deleteGoal,
                    style: TextStyle(color: Colors.red),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
