import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:takwa/core/providers/auth_providers.dart';
import 'package:takwa/core/supabase/supabase_config.dart';
import 'package:takwa/core/theme/app_theme.dart';
import 'package:takwa/core/widgets/custom_pattern_background.dart';
import 'package:takwa/core/widgets/guest_mode_guard.dart';
import 'package:takwa/core/widgets/takwa_loading_indicator.dart';
import 'package:takwa/l10n/app_localizations.dart';
import '../../data/circle_message.dart';
import '../../services/circle_chat_service.dart';
import '../widgets/feature_header.dart';
import 'package:takwa/core/widgets/icon3d.dart';

/// Private chat inside one accountability circle, backed by the
/// `circle_messages` table (members-only RLS). Guests are gated by
/// [GuestModeGuard] like the rest of the circles feature.
class CircleChatScreen extends ConsumerStatefulWidget {
  const CircleChatScreen({
    super.key,
    required this.circleId,
    required this.circleName,
  });

  final String circleId;
  final String circleName;

  @override
  ConsumerState<CircleChatScreen> createState() => _CircleChatScreenState();
}

class _CircleChatScreenState extends ConsumerState<CircleChatScreen> {
  late final CircleChatService _service;
  final _inputController = TextEditingController();
  final _scrollController = ScrollController();

  List<CircleMessage> _messages = const [];
  bool _loading = true;
  bool _loadFailed = false;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _service = CircleChatService.fromSupabase(
      ref.read(supabaseServiceProvider),
    );
    unawaited(_load());
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final messages = await _service.fetchMessages(widget.circleId);
      if (!mounted) return;
      setState(() {
        _messages = messages;
        _loading = false;
        _loadFailed = false;
      });
      _scrollToBottom();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadFailed = true;
      });
    }
  }

  Future<void> _send() async {
    final text = _inputController.text.trim();
    if (text.isEmpty || _sending) return;
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _sending = true);
    try {
      await _service.sendMessage(widget.circleId, text);
      _inputController.clear();
      await _load();
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.circleChatSendError)));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
    });
  }

  String _timeLabel(DateTime dt) =>
      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final myUserId = ref.watch(supabaseUserProvider).value?.id ?? '';

    return GuestModeGuard(
      child: Scaffold(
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
                  FamilyAccountabilityHeader(
                    title: widget.circleName,
                    subtitle: l10n.circleChatTitle,
                  ),
                  Expanded(
                    child: _loading
                        ? const Center(child: TakwaLoadingIndicator())
                        : RefreshIndicator(
                            onRefresh: _load,
                            child: _messages.isEmpty
                                ? ListView(
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    children: [
                                      SizedBox(
                                        height:
                                            MediaQuery.sizeOf(context).height *
                                            0.55,
                                        child: Center(
                                          child: Padding(
                                            padding: const EdgeInsets.all(
                                              AppSpacing.xl,
                                            ),
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon3D(
                                                  _loadFailed
                                                      ? Icons.cloud_off_rounded
                                                      : Icons
                                                            .chat_bubble_outline_rounded,
                                                  size: 48,
                                                  color:
                                                      context.colors.goldText,
                                                ),
                                                const SizedBox(
                                                  height: AppSpacing.md,
                                                ),
                                                Text(
                                                  _loadFailed
                                                      ? l10n.circleChatLoadError
                                                      : l10n.circleChatEmpty,
                                                  textAlign: TextAlign.center,
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .bodyMedium,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  )
                                : ListView.builder(
                                    controller: _scrollController,
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    padding: const EdgeInsets.all(
                                      AppSpacing.lg,
                                    ),
                                    itemCount: _messages.length,
                                    itemBuilder: (context, i) {
                                      final message = _messages[i];
                                      final mine = message.isFrom(myUserId);
                                      return Align(
                                        alignment: mine
                                            ? AlignmentDirectional.centerEnd
                                            : AlignmentDirectional.centerStart,
                                        child: Container(
                                          constraints: BoxConstraints(
                                            maxWidth:
                                                MediaQuery.sizeOf(context)
                                                    .width *
                                                0.78,
                                          ),
                                          margin: const EdgeInsets.only(
                                            bottom: AppSpacing.sm,
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: AppSpacing.md,
                                            vertical: AppSpacing.sm,
                                          ),
                                          decoration: BoxDecoration(
                                            color: mine
                                                ? context.colors.goldDim
                                                : Theme.of(
                                                    context,
                                                  ).colorScheme.surface,
                                            borderRadius:
                                                BorderRadius.circular(
                                                  AppRadius.md,
                                                ),
                                            border: Border.all(
                                              color: context.colors.gold
                                                  .withValues(alpha: 0.3),
                                            ),
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.end,
                                            children: [
                                              Text(
                                                message.body,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodyMedium,
                                              ),
                                              const SizedBox(
                                                height: AppSpacing.xxs,
                                              ),
                                              Text(
                                                _timeLabel(message.createdAt),
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .labelSmall,
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                          ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.sm,
                      AppSpacing.lg,
                      AppSpacing.lg,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _inputController,
                            enabled: !_sending,
                            maxLength: CircleChatService.maxBodyLength,
                            decoration: InputDecoration(
                              hintText: l10n.circleChatHint,
                              counterText: '',
                              filled: true,
                              fillColor: Theme.of(
                                context,
                              ).colorScheme.surface,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  AppRadius.lg,
                                ),
                                borderSide: BorderSide(
                                  color: context.colors.gold.withValues(
                                    alpha: 0.3,
                                  ),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  AppRadius.lg,
                                ),
                                borderSide: BorderSide(
                                  color: context.colors.gold.withValues(
                                    alpha: 0.3,
                                  ),
                                ),
                              ),
                            ),
                            textInputAction: TextInputAction.send,
                            onSubmitted: (_) => unawaited(_send()),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        IconButton.filled(
                          onPressed: _sending ? null : _send,
                          icon: const Icon3D(Icons.send_rounded),
                          tooltip: l10n.circleChatSendLabel,
                          style: IconButton.styleFrom(
                            backgroundColor: context.colors.goldDim,
                            foregroundColor: context.colors.goldText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
