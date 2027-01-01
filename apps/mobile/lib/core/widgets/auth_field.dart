import 'package:flutter/material.dart';
import '../theme/ramadan_theme.dart';
import 'package:takwa/l10n/app_localizations.dart';
import 'package:takwa/core/widgets/emoji_text.dart';
import 'package:takwa/core/widgets/icon3d.dart';

class AuthField extends StatefulWidget {
  final TextEditingController ctrl;
  final String hint;
  final IconData icon;

  /// Legacy per-render style object; all theming now resolves from the
  /// active theme via `context.colors` / `context.typography`.
  final AdaptiveStyle style;
  final bool isPassword;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;

  /// External focus node, so a screen can chain fields with
  /// `FocusScope.of(context).nextFocus()` from [onSubmit] below. When null,
  /// this widget manages (and disposes) its own.
  final FocusNode? focusNode;

  /// The last field in its group: switches [textInputAction] from `next` to
  /// `done` and routes the keyboard's submit action to [onSubmit] instead of
  /// advancing focus.
  final bool isLast;

  /// Called when the keyboard's "done" action fires on the last field in a
  /// chain (see [isLast]) — wire this to the screen's submit handler.
  final VoidCallback? onSubmit;

  /// Defaults to `[AutofillHints.password]` when [isPassword], otherwise
  /// `[AutofillHints.email]`. Pass e.g. `[AutofillHints.username]` /
  /// `[AutofillHints.newPassword]` explicitly where that's a better fit —
  /// wrap the surrounding fields in an `AutofillGroup` for this to reach a
  /// password manager at all.
  final Iterable<String>? autofillHints;

  final bool autofocus;

  const AuthField({
    super.key,
    required this.ctrl,
    required this.hint,
    required this.icon,
    required this.style,
    this.isPassword = false,
    this.keyboardType,
    this.validator,
    this.onChanged,
    this.focusNode,
    this.isLast = false,
    this.onSubmit,
    this.autofillHints,
    this.autofocus = false,
  });

  @override
  State<AuthField> createState() => _AuthFieldState();
}

class _AuthFieldState extends State<AuthField> {
  bool _obscure = true;
  bool _focused = false;
  late final FocusNode _focusNode;
  bool _ownsFocusNode = false;

  @override
  void initState() {
    super.initState();
    final external = widget.focusNode;
    if (external != null) {
      _focusNode = external;
    } else {
      _focusNode = FocusNode();
      _ownsFocusNode = true;
    }
  }

  @override
  void dispose() {
    if (_ownsFocusNode) _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final typography = context.typography;
    final l10n = AppLocalizations.of(context)!;

    // A raw TextField wrapped in our own FormField<String> rather than
    // TextFormField: TextFormField hides its FormFieldState from callers, so
    // there was no way to read "is this field currently invalid" back out to
    // drive the AnimatedContainer border below — which is exactly why a
    // failed validator used to have zero visual effect (WCAG 3.3.1/3.3.2).
    // autovalidateMode: onUserInteraction means this works even though none
    // of the three screens that use AuthField wrap it in a Form or ever call
    // formKey.currentState.validate().
    return FormField<String>(
      validator: widget.validator,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      builder: (field) {
        final hasError = field.hasError;
        final borderColor = hasError
            ? colors.dangerText
            : (_focused ? colors.gold : colors.borderSubdued);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Focus(
              onFocusChange: (val) => setState(() => _focused = val),
              child: AnimatedContainer(
                duration: AppMotion.fast,
                curve: AppMotion.standard,
                decoration: BoxDecoration(
                  color: _focused
                      ? colors.card.withValues(alpha: 0.6)
                      : colors.background.withValues(alpha: 0.55),
                  borderRadius: AppRadius.input,
                  border: Border.all(
                    color: borderColor,
                    width: (_focused || hasError) ? 2 : 1.5,
                  ),
                  boxShadow: _focused
                      ? [
                          BoxShadow(
                            color: (hasError
                                    ? colors.danger
                                    : colors.focusRing)
                                .withValues(alpha: 0.15),
                            blurRadius: 20,
                            spreadRadius: 2,
                          ),
                        ]
                      : [],
                ),
                child: TextField(
                  controller: widget.ctrl,
                  focusNode: _focusNode,
                  autofocus: widget.autofocus,
                  obscureText: widget.isPassword ? _obscure : false,
                  keyboardType: widget.keyboardType,
                  textInputAction: widget.isLast
                      ? TextInputAction.done
                      : TextInputAction.next,
                  autofillHints:
                      widget.autofillHints ??
                      (widget.isPassword
                          ? const [AutofillHints.password]
                          : const [AutofillHints.email]),
                  onChanged: (v) {
                    field.didChange(v);
                    widget.onChanged?.call(v);
                  },
                  onSubmitted: (_) {
                    if (widget.isLast) {
                      widget.onSubmit?.call();
                    } else {
                      FocusScope.of(context).nextFocus();
                    }
                  },
                  style: typography.bodyLarge.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                  cursorColor: colors.gold,
                  decoration: InputDecoration(
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                    focusedErrorBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    // Was hintText only, which — per WCAG 3.3.2 — disappears
                    // the instant the user types, leaving an unlabeled
                    // field. labelText floats above the value once there is
                    // one instead of being replaced by it.
                    labelText: widget.hint,
                    labelStyle: typography.labelMedium.copyWith(
                      color: colors.textDim,
                    ),
                    floatingLabelStyle: typography.labelMedium.copyWith(
                      fontSize: 12,
                      color: hasError
                          ? colors.dangerText
                          : (_focused ? colors.gold : colors.textSecondary),
                    ),
                    prefixIcon: Icon3D(
                      widget.icon,
                      color: hasError
                          ? colors.dangerText
                          : (_focused ? colors.gold : colors.textSecondary),
                      size: 20,
                    ),
                    suffixIcon: widget.isPassword
                        ? IconButton(
                            onPressed: () =>
                                setState(() => _obscure = !_obscure),
                            tooltip: _obscure
                                ? l10n.authShowPasswordTooltip
                                : l10n.authHidePasswordTooltip,
                            icon: Icon3D(
                              _obscure
                                  ? Icons.visibility_rounded
                                  : Icons.visibility_off_rounded,
                              color: colors.textSecondary,
                              size: 20,
                            ),
                          )
                        : null,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.xs,
                    ),
                  ),
                ),
              ),
            ),
            if (hasError) ...[
              const SizedBox(height: AppSpacing.xs),
              Padding(
                padding: const EdgeInsetsDirectional.only(start: AppSpacing.md),
                child: Text(
                  field.errorText!,
                  style: typography.bodySmall.copyWith(
                    color: colors.dangerText,
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class PasswordStrengthBar extends StatelessWidget {
  final double strength; // 0..1

  /// Legacy per-render style object; theming resolves from the theme.
  final AdaptiveStyle style;
  const PasswordStrengthBar({
    super.key,
    required this.strength,
    required this.style,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context)!;
    final label = strength < 0.26
        ? l10n.authPasswordStrengthWeak
        : strength < 0.51
        ? l10n.authPasswordStrengthMedium
        : strength < 0.76
        ? l10n.authPasswordStrengthGood
        : l10n.authPasswordStrengthStrong;
    // Semantic `*Text` roles clear WCAG AA at every brightness, so the
    // label stays readable without dark-mode branching.
    final color = strength < 0.26
        ? colors.dangerText
        : strength < 0.76
        ? colors.warningText
        : colors.successText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: Stack(
            children: [
              Container(
                height: 4,
                color: colors.borderSubdued.withValues(alpha: 0.5),
              ),
              AnimatedFractionallySizedBox(
                duration: AppMotion.fast,
                curve: AppMotion.standard,
                widthFactor: strength.clamp(0.05, 1.0),
                alignment: AlignmentDirectional.centerStart,
                child: Container(
                  height: 4,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [color.withValues(alpha: 0.75), color],
                    ),
                    borderRadius: BorderRadius.circular(AppRadius.xs),
                    boxShadow: [
                      BoxShadow(
                        color: color.withValues(alpha: 0.4),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        EmojiText(
          l10n.authPasswordStrengthLabel(label),
          style: context.typography.caption.copyWith(color: color),
        ),
      ],
    );
  }
}
