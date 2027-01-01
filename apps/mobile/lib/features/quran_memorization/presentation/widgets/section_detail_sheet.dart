// _SectionDetailSheet widget - rewritten to fix controller issue
// This replaces the buggy version in hifz_tracker_screen.dart

import 'package:flutter/material.dart';
import 'package:takwa/l10n/app_localizations.dart';
import 'package:takwa/features/quran_memorization/data/hifz_tracker.dart';
import 'package:takwa/core/theme/app_theme.dart';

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
