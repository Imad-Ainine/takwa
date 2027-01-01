import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:takwa/core/database/app_database.dart';
import 'package:takwa/core/providers/database_providers.dart';
import 'package:takwa/core/theme/app_theme.dart';
import 'package:takwa/core/widgets/custom_leading_button.dart';
import 'package:takwa/core/widgets/custom_pattern_background.dart';
import 'package:takwa/core/widgets/primary_button.dart';
import 'package:takwa/core/widgets/primary_switch.dart';
import 'package:takwa/core/widgets/takwa_error_state.dart';
import 'package:takwa/core/widgets/takwa_loading_indicator.dart';
import 'package:takwa/features/reminders/presentation/widgets/add_reminder_bottom_sheet.dart';
import 'package:takwa/features/zakat/domain/zakat_calculator.dart';
import 'package:takwa/l10n/app_localizations.dart';
import 'package:takwa/core/widgets/icon3d.dart';

/// Zakat al-Mal calculator. See docs/specs/zakat-calculator.md.
///
/// Deliberately never asserts a "current" gold/silver price itself — the
/// user supplies today's price per gram, since a bundled or fetched number
/// would go stale between app releases for a calculation that matters.
class ZakatCalculatorScreen extends ConsumerStatefulWidget {
  const ZakatCalculatorScreen({super.key});

  @override
  ConsumerState<ZakatCalculatorScreen> createState() =>
      _ZakatCalculatorScreenState();
}

class _ZakatCalculatorScreenState
    extends ConsumerState<ZakatCalculatorScreen> {
  final _cashCtrl = TextEditingController();
  final _bankCtrl = TextEditingController();
  final _goldGramsCtrl = TextEditingController();
  final _goldPriceCtrl = TextEditingController();
  final _goldValueCtrl = TextEditingController();
  final _silverGramsCtrl = TextEditingController();
  final _silverPriceCtrl = TextEditingController();
  final _silverValueCtrl = TextEditingController();
  final _tradeGoodsCtrl = TextEditingController();
  final _debtCtrl = TextEditingController();
  final _currencyCtrl = TextEditingController();

  ZakatNisabBasis _nisabBasis = ZakatNisabBasis.silver;
  bool _hawlConfirmed = false;
  ZakatResult? _result;

  @override
  void initState() {
    super.initState();
    _loadLatest();
  }

  Future<void> _loadLatest() async {
    final latest = await ref.read(zakatDaoProvider).getLatest();
    if (latest == null || !mounted) return;
    setState(() {
      _cashCtrl.text = _fmtInput(latest.cashAmount);
      _bankCtrl.text = _fmtInput(latest.bankAmount);
      _goldGramsCtrl.text = _fmtInput(latest.goldGrams);
      _goldPriceCtrl.text = _fmtInput(latest.goldPricePerGram);
      _goldValueCtrl.text = _fmtInput(latest.goldValue);
      _silverGramsCtrl.text = _fmtInput(latest.silverGrams);
      _silverPriceCtrl.text = _fmtInput(latest.silverPricePerGram);
      _silverValueCtrl.text = _fmtInput(latest.silverValue);
      _tradeGoodsCtrl.text = _fmtInput(latest.tradeGoodsValue);
      _debtCtrl.text = _fmtInput(latest.debtAmount);
      _currencyCtrl.text = latest.currencyLabel;
      _nisabBasis = latest.nisabStandard == NisabStandard.gold
          ? ZakatNisabBasis.gold
          : ZakatNisabBasis.silver;
      _hawlConfirmed = latest.hawlConfirmed;
    });
  }

  static String _fmtInput(double v) => v == 0 ? '' : _trimZeros(v);

  static String _trimZeros(double v) {
    final s = v.toStringAsFixed(2);
    return s.endsWith('.00') ? s.substring(0, s.length - 3) : s;
  }

  double _num(TextEditingController c) => double.tryParse(c.text.trim()) ?? 0;

  ZakatInputs get _inputs => ZakatInputs(
    cashAmount: _num(_cashCtrl),
    bankAmount: _num(_bankCtrl),
    goldGrams: _num(_goldGramsCtrl),
    goldPricePerGram: _num(_goldPriceCtrl),
    goldValue: _num(_goldValueCtrl),
    silverGrams: _num(_silverGramsCtrl),
    silverPricePerGram: _num(_silverPriceCtrl),
    silverValue: _num(_silverValueCtrl),
    tradeGoodsValue: _num(_tradeGoodsCtrl),
    debtAmount: _num(_debtCtrl),
    nisabBasis: _nisabBasis,
    hawlConfirmed: _hawlConfirmed,
  );

  void _calculate() {
    setState(() => _result = computeZakat(_inputs));
  }

  Future<void> _save() async {
    final inputs = _inputs;
    final result = _result ?? computeZakat(inputs);
    await ref.read(zakatDaoProvider).save(
      ZakatCalculationsCompanion.insert(
        cashAmount: Value(inputs.cashAmount),
        bankAmount: Value(inputs.bankAmount),
        goldGrams: Value(inputs.goldGrams),
        goldPricePerGram: Value(inputs.goldPricePerGram),
        goldValue: Value(inputs.goldValue),
        silverGrams: Value(inputs.silverGrams),
        silverPricePerGram: Value(inputs.silverPricePerGram),
        silverValue: Value(inputs.silverValue),
        tradeGoodsValue: Value(inputs.tradeGoodsValue),
        debtAmount: Value(inputs.debtAmount),
        nisabStandard: Value(
          _nisabBasis == ZakatNisabBasis.gold
              ? NisabStandard.gold
              : NisabStandard.silver,
        ),
        currencyLabel: Value(_currencyCtrl.text.trim()),
        hawlConfirmed: Value(inputs.hawlConfirmed),
        resultDue: Value(result.amountDue),
      ),
    );
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.zakatSavedMessage)));
  }

  /// Populate all form controllers and toggles from a saved history record.
  /// Called when the user taps a history row (R1.2).
  void _populateFromHistory(ZakatCalculation record) {
    setState(() {
      _cashCtrl.text = _fmtInput(record.cashAmount);
      _bankCtrl.text = _fmtInput(record.bankAmount);
      _goldGramsCtrl.text = _fmtInput(record.goldGrams);
      _goldPriceCtrl.text = _fmtInput(record.goldPricePerGram);
      _goldValueCtrl.text = _fmtInput(record.goldValue);
      _silverGramsCtrl.text = _fmtInput(record.silverGrams);
      _silverPriceCtrl.text = _fmtInput(record.silverPricePerGram);
      _silverValueCtrl.text = _fmtInput(record.silverValue);
      _tradeGoodsCtrl.text = _fmtInput(record.tradeGoodsValue);
      _debtCtrl.text = _fmtInput(record.debtAmount);
      _currencyCtrl.text = record.currencyLabel;
      _nisabBasis = record.nisabStandard == NisabStandard.gold
          ? ZakatNisabBasis.gold
          : ZakatNisabBasis.silver;
      _hawlConfirmed = record.hawlConfirmed;
      // Clear the result so the user sees the populated inputs fresh.
      _result = null;
    });
  }

  @override
  void dispose() {
    _cashCtrl.dispose();
    _bankCtrl.dispose();
    _goldGramsCtrl.dispose();
    _goldPriceCtrl.dispose();
    _goldValueCtrl.dispose();
    _silverGramsCtrl.dispose();
    _silverPriceCtrl.dispose();
    _silverValueCtrl.dispose();
    _tradeGoodsCtrl.dispose();
    _debtCtrl.dispose();
    _currencyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: context.colors.background,
      body: Stack(
        children: [
          const Positioned.fill(
            child: CustomPatternBackground(pattern: BackgroundPattern.adhkar),
          ),
          SafeArea(
            child: Column(
              children: [
                _buildAppBar(context, l10n),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.md,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _DisclaimerBanner(text: l10n.zakatDisclaimer),
                        const SizedBox(height: AppSpacing.lg),
                        // ── Zakat al-Mal heading (R2.5) ──────────────
                        _sectionTitle(context, l10n.zakatMalSectionHeading),
                        const SizedBox(height: AppSpacing.sm),
                        _sectionTitle(context, l10n.zakatAssetsSectionTitle),
                        const SizedBox(height: AppSpacing.sm),
                        _numberField(l10n.zakatCashLabel, _cashCtrl),
                        _numberField(l10n.zakatBankLabel, _bankCtrl),
                        _numberField(l10n.zakatGoldGramsLabel, _goldGramsCtrl),
                        _numberField(l10n.zakatGoldPriceLabel, _goldPriceCtrl),
                        _numberField(
                          l10n.zakatGoldValueLabel,
                          _goldValueCtrl,
                        ),
                        _numberField(
                          l10n.zakatSilverGramsLabel,
                          _silverGramsCtrl,
                        ),
                        _numberField(
                          l10n.zakatSilverPriceLabel,
                          _silverPriceCtrl,
                        ),
                        _numberField(
                          l10n.zakatSilverValueLabel,
                          _silverValueCtrl,
                        ),
                        Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppSpacing.sm,
                          ),
                          child: Text(
                            l10n.zakatPriceHelperText,
                            style: context.typography.caption,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppSpacing.md,
                          ),
                          child: Text(
                            l10n.zakatMetalValueHelperText,
                            style: context.typography.caption,
                          ),
                        ),
                        _numberField(
                          l10n.zakatTradeGoodsLabel,
                          _tradeGoodsCtrl,
                        ),
                        _numberField(l10n.zakatDebtLabel, _debtCtrl),
                        TextFormField(
                          controller: _currencyCtrl,
                          decoration: InputDecoration(
                            labelText: l10n.zakatCurrencyLabel,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        _sectionTitle(context, l10n.zakatNisabSectionTitle),
                        const SizedBox(height: AppSpacing.sm),
                        _NisabPicker(
                          value: _nisabBasis,
                          onChanged: (v) => setState(() => _nisabBasis = v),
                          l10n: l10n,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        _HawlToggle(
                          value: _hawlConfirmed,
                          onChanged: (v) =>
                              setState(() => _hawlConfirmed = v),
                          l10n: l10n,
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        PrimaryButton(
                          label: l10n.zakatCalculateButton,
                          onTap: _calculate,
                        ),
                        if (_result != null) ...[
                          const SizedBox(height: AppSpacing.lg),
                          _ResultCard(
                            result: _result!,
                            currency: _currencyCtrl.text.trim(),
                            l10n: l10n,
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          PrimaryButton(
                            label: l10n.zakatSaveButton,
                            isOutline: true,
                            onTap: _save,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          TextButton.icon(
                            onPressed: () => showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              builder: (_) => AddReminderBottomSheet(
                                initialTitle: l10n.zakatReminderDefaultTitle,
                              ),
                            ),
                            icon: const Icon3D(Icons.notifications_active_outlined),
                            label: Text(l10n.zakatSetReminderButton),
                          ),
                        ],
                        // ── Zakat al-Fitr section (R2.1–2.5) ─────────
                        const SizedBox(height: AppSpacing.lg),
                        _ZakatFitrahSection(l10n: l10n),
                        // ── Calculation history (R1.1, 1.3, 1.5) ─────
                        const SizedBox(height: AppSpacing.lg),
                        _ZakatHistorySection(
                          l10n: l10n,
                          onRowTap: _populateFromHistory,
                        ),
                        const SizedBox(height: AppSpacing.xxl),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          CustomLeadingButton(onPressed: () => Navigator.pop(context)),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              l10n.zakatCalculatorAppBarTitle,
              style: context.typography.headingMedium,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String text) {
    return Text(text, style: context.typography.headingMedium);
  }

  Widget _numberField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(labelText: label),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  History Section — R1.1, R1.3, R1.5
// ─────────────────────────────────────────────────────────────────────────────

/// Displays up to 50 most-recent saved Zakat calculations.
///
/// Handles loading, error, empty, and data states. Tapping a row calls
/// [onRowTap] so the parent state can populate the form fields (R1.2).
class _ZakatHistorySection extends ConsumerWidget {
  const _ZakatHistorySection({
    required this.l10n,
    required this.onRowTap,
  });

  final AppLocalizations l10n;
  final ValueChanged<ZakatCalculation> onRowTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(zakatHistoryProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.zakatHistorySectionTitle,
          style: context.typography.headingMedium,
        ),
        const SizedBox(height: AppSpacing.sm),
        historyAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
            child: TakwaLoadingIndicator(),
          ),
          error: (_, __) => TakwaErrorState(
            compact: true,
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
            onRetry: () => ref.invalidate(zakatHistoryProvider),
          ),
          data: (history) {
            if (history.isEmpty) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                child: Text(
                  l10n.zakatHistoryEmpty,
                  style: context.typography.bodyMedium.copyWith(
                    color: context.colors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
              );
            }
            return ListView.separated(
              // The outer SingleChildScrollView handles scrolling —
              // keep this list non-scrollable and sized to its content.
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: history.length,
              separatorBuilder: (_, __) =>
                  Divider(color: context.colors.border, height: 1),
              itemBuilder: (context, index) => _ZakatHistoryRow(
                record: history[index],
                onTap: () => onRowTap(history[index]),
              ),
            );
          },
        ),
      ],
    );
  }
}

/// One row in the history list (date, amount, currency).
class _ZakatHistoryRow extends StatelessWidget {
  const _ZakatHistoryRow({required this.record, required this.onTap});

  final ZakatCalculation record;
  final VoidCallback onTap;

  static final _dateFmt = DateFormat('dd MMM yyyy');

  @override
  Widget build(BuildContext context) {
    final currency = record.currencyLabel.trim();
    final amountStr = record.resultDue.toStringAsFixed(2);
    final displayAmount = currency.isEmpty ? amountStr : '$amountStr $currency';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.sm,
          horizontal: AppSpacing.xs,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _dateFmt.format(record.computedAt),
              style: context.typography.bodyMedium,
            ),
            Text(
              displayAmount,
              style: context.typography.bodyMedium.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Zakat al-Fitr Section — R2.1–2.5
// ─────────────────────────────────────────────────────────────────────────────

/// Collapsible companion section for Zakat al-Fitr calculation.
///
/// Holds its own local state for the three inputs and the computed result,
/// recomputing on every change. Invalid inputs show field-level error text;
/// the total is only shown when both inputs are valid.
class _ZakatFitrahSection extends StatefulWidget {
  const _ZakatFitrahSection({required this.l10n});

  final AppLocalizations l10n;

  @override
  State<_ZakatFitrahSection> createState() => _ZakatFitrahSectionState();
}

class _ZakatFitrahSectionState extends State<_ZakatFitrahSection> {
  final _membersCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _currencyCtrl = TextEditingController();

  ZakatFitrahResult _fitrahResult =
      const ZakatFitrahResult(totalDue: 0, isValid: false);

  String? _membersError;
  String? _priceError;

  @override
  void initState() {
    super.initState();
    _membersCtrl.addListener(_recompute);
    _priceCtrl.addListener(_recompute);
    _currencyCtrl.addListener(_recompute);
  }

  void _recompute() {
    final membersText = _membersCtrl.text.trim();
    final priceText = _priceCtrl.text.trim();

    final members = int.tryParse(membersText) ?? -1;
    final price = double.tryParse(priceText) ?? -1;

    final validMembers = members >= 1 && members <= 99;
    final validPrice = price >= 0.01 && price <= 999999.99;

    setState(() {
      // Only show errors when the field has content (don't pre-validate empty).
      _membersError = membersText.isNotEmpty && !validMembers
          ? widget.l10n.zakatFitrahInvalidMembers
          : null;
      _priceError = priceText.isNotEmpty && !validPrice
          ? widget.l10n.zakatFitrahInvalidPrice
          : null;

      _fitrahResult = computeZakatFitrah(
        ZakatFitrahInputs(
          members: members,
          pricePerPerson: price,
          currencyLabel: _currencyCtrl.text.trim(),
        ),
      );
    });
  }

  @override
  void dispose() {
    _membersCtrl.dispose();
    _priceCtrl.dispose();
    _currencyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;
    final currency = _currencyCtrl.text.trim();

    return Container(
      decoration: BoxDecoration(
        color: context.colors.card,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: context.colors.border),
      ),
      child: ExpansionTile(
        shape: const Border(),  // remove default ExpansionTile borders
        collapsedShape: const Border(),
        tilePadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        childrenPadding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        title: Text(
          l10n.zakatFitrahSectionHeading,
          style: context.typography.headingMedium,
        ),
        children: [
          // Members field
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: TextFormField(
              controller: _membersCtrl,
              decoration: InputDecoration(
                labelText: l10n.zakatFitrahMembersLabel,
                errorText: _membersError,
              ),
              keyboardType: TextInputType.number,
            ),
          ),
          // Price per person field
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: TextFormField(
              controller: _priceCtrl,
              decoration: InputDecoration(
                labelText: l10n.zakatFitrahPricePerPersonLabel,
                errorText: _priceError,
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ),
          ),
          // Currency label field
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: TextFormField(
              controller: _currencyCtrl,
              decoration: InputDecoration(
                labelText: l10n.zakatFitrahCurrencyLabel,
              ),
            ),
          ),
          // Total — only displayed when both inputs are valid (R2.3, R2.4)
          if (_fitrahResult.isValid) ...[
            const SizedBox(height: AppSpacing.sm),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.zakatFitrahTotalLabel,
                  style: context.typography.bodyMedium,
                ),
                Text(
                  currency.isEmpty
                      ? _fitrahResult.totalDue.toStringAsFixed(2)
                      : '${_fitrahResult.totalDue.toStringAsFixed(2)} $currency',
                  style: context.typography.bodyMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    color: context.colors.success,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Existing private widgets (unchanged)
// ─────────────────────────────────────────────────────────────────────────────

class _DisclaimerBanner extends StatelessWidget {
  final String text;
  const _DisclaimerBanner({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: context.colors.goldDim,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: context.colors.gold.withValues(alpha: 0.25)),
      ),
      child: Text(
        text,
        style: context.typography.caption.copyWith(
          color: context.colors.goldText,
        ),
      ),
    );
  }
}

class _NisabPicker extends StatelessWidget {
  final ZakatNisabBasis value;
  final ValueChanged<ZakatNisabBasis> onChanged;
  final AppLocalizations l10n;
  const _NisabPicker({
    required this.value,
    required this.onChanged,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _option(
            context,
            l10n.zakatNisabGoldOption,
            ZakatNisabBasis.gold,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _option(
            context,
            l10n.zakatNisabSilverOption,
            ZakatNisabBasis.silver,
          ),
        ),
      ],
    );
  }

  Widget _option(BuildContext context, String label, ZakatNisabBasis basis) {
    final selected = value == basis;
    return GestureDetector(
      onTap: () => onChanged(basis),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? context.colors.goldDim : context.colors.card,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: selected
                ? context.colors.gold
                : context.colors.border,
          ),
        ),
        child: Text(
          label,
          style: context.typography.labelLarge.copyWith(
            color: selected ? context.colors.goldText : context.colors.textPrimary,
          ),
        ),
      ),
    );
  }
}

class _HawlToggle extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final AppLocalizations l10n;
  const _HawlToggle({
    required this.value,
    required this.onChanged,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: context.colors.card,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: context.colors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.zakatHawlLabel, style: context.typography.labelLarge),
                const SizedBox(height: 2),
                Text(l10n.zakatHawlSublabel, style: context.typography.caption),
              ],
            ),
          ),
          PrimarySwitch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  final ZakatResult result;
  final String currency;
  final AppLocalizations l10n;
  const _ResultCard({
    required this.result,
    required this.currency,
    required this.l10n,
  });

  String _fmt(double v) {
    final suffix = currency.isEmpty ? '' : ' $currency';
    return '${v.toStringAsFixed(2)}$suffix';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: context.colors.card,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: context.colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.zakatResultTitle, style: context.typography.headingMedium),
          const SizedBox(height: AppSpacing.md),
          _row(context, l10n.zakatResultWealthLabel, _fmt(result.netWealth)),
          _row(
            context,
            l10n.zakatResultNisabLabel,
            result.nisabThreshold > 0
                ? _fmt(result.nisabThreshold)
                : l10n.zakatMissingPriceMessage,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(_message(), style: context.typography.bodyLarge.copyWith(
            color: result.zakatDue ? context.colors.success : context.colors.textSecondary,
            fontWeight: FontWeight.w700,
          )),
        ],
      ),
    );
  }

  String _message() {
    if (result.zakatDue) {
      return l10n.zakatResultDueMessage(_fmt(result.amountDue));
    }
    if (result.meetsNisab) {
      return l10n.zakatResultHawlPendingMessage;
    }
    if (result.nisabThreshold > 0) {
      return '${l10n.zakatResultNotDueMessage}\n'
          '${l10n.zakatResultShortfallMessage(_fmt(result.shortfallToNisab))}';
    }
    return l10n.zakatResultNotDueMessage;
  }

  Widget _row(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: context.typography.bodyMedium),
          Text(
            value,
            style: context.typography.bodyMedium.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
