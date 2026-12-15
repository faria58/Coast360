import 'package:flutter/material.dart';

import '../../../../config/l10n/app_localizations.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../core/widgets/inline_amount_field.dart';
import '../../../../core/widgets/money_text.dart';
import '../../domain/entities/collection_payload.dart';
import '../../domain/entities/member_collection_form.dart';
import '../cubit/collection_sheet_cubit.dart';

/// The per-member collection form, opened from the member list.
///
/// A member header with live **Cash in** and **Cash out**, then one line per
/// section — compulsory, voluntary, each loan, DPS — with the figures on the
/// left and the inputs beside them.
///
/// Every figure and rule lives in [MemberCollectionForm]; this widget renders
/// it and forwards edits. On Save it pops a [RowEntry]; the caller commits it,
/// so the sheet has no knowledge of the database, the outbox or the network.
class MemberCollectionDetailSheet extends StatefulWidget {
  const MemberCollectionDetailSheet({
    super.key,
    required this.entry,
    this.queued,
  });

  final SheetMember entry;

  /// The request still waiting in the upload queue, when this sheet edits one
  /// from the Sync screen. Every entered figure is seeded from it.
  final CollectionPayload? queued;

  @override
  State<MemberCollectionDetailSheet> createState() =>
      _MemberCollectionDetailSheetState();
}

class _MemberCollectionDetailSheetState
    extends State<MemberCollectionDetailSheet> {
  late final MemberCollectionForm _form;

  late final TextEditingController _compulsory;
  late final TextEditingController _voluntary;
  late final TextEditingController _compulsoryRefund;
  late final TextEditingController _voluntaryRefund;
  late final Map<int, TextEditingController> _loanCollection;
  late final Map<int, TextEditingController> _loanRebate;
  late final Map<int, TextEditingController> _dps;

  @override
  void initState() {
    super.initState();
    final entry = widget.entry;
    _form = MemberCollectionForm.seed(
      member: entry.member,
      loans: entry.loans,
      termSavings: entry.termSavings,
      collection: entry.collection,
      queued: widget.queued,
    );

    _compulsory = _make(_form.compulsory);
    _voluntary = _make(_form.voluntary);
    _compulsoryRefund = _make(_form.compulsoryRefund);
    _voluntaryRefund = _make(_form.voluntaryRefund);
    _loanCollection = {
      for (final l in _form.loans) l.summaryId: _make(l.collection),
    };
    _loanRebate = {for (final l in _form.loans) l.summaryId: _make(l.rebate)};
    _dps = {for (final d in _form.dps) d.summaryId: _make(d.collection)};
  }

  /// A zero seed shows as an empty box, not "0" — an empty box reads as
  /// "nothing here yet", which is what it is. Whole taka: the server stores
  /// collection amounts as integers.
  static TextEditingController _make(double value) => TextEditingController(
    text: value > 0 ? MoneyInput.formatWhole(value) : '',
  );

  @override
  void dispose() {
    for (final c in [
      _compulsory,
      _voluntary,
      _compulsoryRefund,
      _voluntaryRefund,
      ..._loanCollection.values,
      ..._loanRebate.values,
      ..._dps.values,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _edit(void Function(double value) apply, String text) =>
      setState(() => apply(MoneyInput.parse(text)));

  void _save() {
    if (!_form.canSave) return;
    Navigator.of(context).pop(_form.toRowEntry());
  }

  // --- Layout -------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final member = widget.entry.member;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final violations = _form.violations;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _DragHandle(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: _IdentityAndTotals(
                name: member.name,
                code: member.code,
                cashIn: _form.cashIn,
                cashOut: _form.cashOut,
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                children: [
                  _savingLine(
                    l10n,
                    key: 'compulsory',
                    label: l10n.collectionCompulsorySaving,
                    balance: _form.compulsoryBalance,
                    collection: _compulsory,
                    refund: _compulsoryRefund,
                    onCollection: (v) => _form.compulsory = v,
                    onRefund: (v) => _form.compulsoryRefund = v,
                    refundError:
                        violations.contains(
                          CollectionRule.compulsoryRefundOverBalance,
                        ) ||
                        violations.contains(CollectionRule.refundTotalTooLarge),
                  ),
                  _savingLine(
                    l10n,
                    key: 'voluntary',
                    label: l10n.collectionVoluntarySaving,
                    balance: _form.voluntaryBalance,
                    collection: _voluntary,
                    refund: _voluntaryRefund,
                    onCollection: (v) => _form.voluntary = v,
                    onRefund: (v) => _form.voluntaryRefund = v,
                    refundError:
                        violations.contains(
                          CollectionRule.voluntaryRefundOverBalance,
                        ) ||
                        violations.contains(CollectionRule.refundTotalTooLarge),
                  ),
                  for (final loan in _form.loans) _loanLine(l10n, loan),
                  for (final credit in _form.credits)
                    _CreditCard(
                      component: credit.component,
                      credit: credit.credit,
                    ),
                  for (final d in _form.dps) _dpsLine(l10n, d),
                ],
              ),
            ),
            _Footer(
              message: _message(l10n, violations),
              canSave: _form.canSave,
              onSave: _save,
            ),
          ],
        ),
      ),
    );
  }

  /// The first broken rule worth explaining. "Nothing entered" has no message:
  /// a disabled Save already says it.
  String? _message(AppLocalizations l10n, List<CollectionRule> violations) {
    for (final rule in violations) {
      switch (rule) {
        case CollectionRule.compulsoryRefundOverBalance:
        case CollectionRule.voluntaryRefundOverBalance:
          return l10n.collectionRefundOverBalance;
        case CollectionRule.refundTotalTooLarge:
          return l10n.collectionRefundTooLarge(
            MoneyText.format(kMaxCombinedRefund, showSymbol: false),
          );
        case CollectionRule.nothingToSave:
          break;
      }
    }
    return null;
  }

  Widget _savingLine(
    AppLocalizations l10n, {
    required String key,
    required String label,
    required double balance,
    required TextEditingController collection,
    required TextEditingController refund,
    required ValueChanged<double> onCollection,
    required ValueChanged<double> onRefund,
    required bool refundError,
  }) {
    return _SectionLine(
      label: _Figures(
        title: label,
        figures: [(l10n.collectionBalance, balance, MoneyTone.plain)],
      ),
      first: _AmountCell(
        key: ValueKey('coll-$key'),
        caption: l10n.collectionCollect,
        controller: collection,
        onChanged: (t) => _edit(onCollection, t),
      ),
      second: _AmountCell(
        key: ValueKey('refund-$key'),
        caption: l10n.collectionRefund,
        controller: refund,
        hasError: refundError,
        onChanged: (t) => _edit(onRefund, t),
      ),
    );
  }

  Widget _loanLine(AppLocalizations l10n, LoanLine loan) {
    final id = loan.summaryId;

    return _SectionLine(
      label: _Figures(
        title: '${l10n.collectionLoan} · ${loan.component}',
        figures: [
          (l10n.collectionDue, loan.due, MoneyTone.due),
          (l10n.collectionLoanTarget, loan.target, MoneyTone.due),
        ],
      ),
      // Rebate takes the collection box's place rather than sitting beside
      // it: on any one visit a loan is either collected or rebated.
      first: loan.rebateChecked
          ? _AmountCell(
              key: ValueKey('rebate-loan-$id'),
              caption: l10n.collectionRebateAmount,
              controller: _loanRebate[id]!,
              onChanged: (t) => _edit((v) => loan.rebate = v, t),
            )
          : _AmountCell(
              key: ValueKey('coll-loan-$id'),
              caption: l10n.collectionCollect,
              controller: _loanCollection[id]!,
              onChanged: (t) => _edit((v) => loan.collection = v, t),
            ),
      second: _RebateToggle(
        key: ValueKey('rebate-check-$id'),
        label: l10n.collectionRebate,
        value: loan.rebateChecked,
        onChanged: (v) => setState(() => loan.rebateChecked = v),
      ),
    );
  }

  Widget _dpsLine(AppLocalizations l10n, DpsLine line) {
    final holding = line.holding;
    final account = holding.accountNo;

    return _SectionLine(
      label: _Figures(
        title: account == null || account.isEmpty
            ? l10n.collectionDps
            : '${l10n.collectionDps} · $account',
        figures: [
          (l10n.collectionBalance, holding.balance, MoneyTone.plain),
          (l10n.collectionDpsTarget, holding.target, MoneyTone.due),
        ],
      ),
      first: _AmountCell(
        key: ValueKey('coll-dps-${line.summaryId}'),
        caption: l10n.collectionCollect,
        controller: _dps[line.summaryId]!,
        onChanged: (t) => _edit((v) => line.collection = v, t),
      ),
    );
  }
}

/// One section on one line: figures on the left, up to two inputs beside them.
///
/// On a narrow handset or at the large font scales field staff run, the
/// figures stack above the inputs instead — the same breakpoint the member
/// row has always used.
class _SectionLine extends StatelessWidget {
  const _SectionLine({required this.label, required this.first, this.second});

  final Widget label;
  final Widget first;
  final Widget? second;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: context.colors.surface,
        border: Border.all(color: context.colors.outlineVariant),
        borderRadius: BorderRadius.circular(10),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final scale = MediaQuery.textScalerOf(context).scale(1);
          final stacked = constraints.maxWidth < 340 || scale > 1.3;

          final inputs = [
            Expanded(child: first),
            const SizedBox(width: 8),
            // An empty slot keeps the collection box the same width on every
            // line, so the boxes line up down the sheet.
            Expanded(child: second ?? const SizedBox.shrink()),
          ];

          if (stacked) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                label,
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: inputs,
                ),
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(flex: 5, child: label),
              const SizedBox(width: 8),
              Expanded(
                flex: 8,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: inputs,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// A section's title and its read-only figures (balance, due, target).
class _Figures extends StatelessWidget {
  const _Figures({required this.title, required this.figures});

  final String title;

  /// A null amount is shown as a dash: target is missing for most loans, and
  /// an officer must not read that as zero.
  final List<(String, double?, MoneyTone)> figures;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: context.colors.onSurface,
          ),
        ),
        const SizedBox(height: 2),
        for (final (label, amount, tone) in figures)
          // Wrap, not Row: MoneyText never truncates, so at a large font
          // scale the figure has to be able to drop to its own line.
          Wrap(
            spacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 11.5,
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              if (amount == null)
                Text(
                  '—',
                  style: TextStyle(fontSize: 11.5, color: context.colors.onSurfaceVariant),
                )
              else
                MoneyText(
                  amount,
                  tone: tone,
                  style: const TextStyle(fontSize: 11.5),
                ),
            ],
          ),
      ],
    );
  }
}

/// A captioned money input filling its slot.
class _AmountCell extends StatelessWidget {
  const _AmountCell({
    super.key,
    required this.caption,
    required this.controller,
    required this.onChanged,
    this.hasError = false,
  });

  final String caption;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          caption,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 10.5, color: context.colors.onSurfaceVariant),
        ),
        const SizedBox(height: 4),
        InlineAmountField(
          controller: controller,
          width: double.infinity,
          hasError: hasError,
          onChanged: onChanged,
          wholeTaka: true,
        ),
      ],
    );
  }
}

/// The loan line's rebate checkbox, in the slot savings use for refund.
class _RebateToggle extends StatelessWidget {
  const _RebateToggle({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(8),
      child: Row(
        children: [
          SizedBox(
            height: 36,
            width: 36,
            child: Checkbox(
              value: value,
              onChanged: (v) => onChanged(v ?? false),
              visualDensity: VisualDensity.compact,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: context.colors.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Member identity and the two headline figures of the sheet.
class _IdentityAndTotals extends StatelessWidget {
  const _IdentityAndTotals({
    required this.name,
    required this.code,
    required this.cashIn,
    required this.cashOut,
  });

  final String name;
  final String code;
  final double cashIn;
  final double cashOut;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: context.colors.onSurface,
          ),
        ),
        Text(
          code,
          style: TextStyle(fontSize: 12, color: context.colors.onSurfaceVariant),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _CashBox(
                key: const ValueKey('cash-in'),
                label: l10n.collectionCashIn,
                amount: cashIn,
                tone: MoneyTone.received,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _CashBox(
                key: const ValueKey('cash-out'),
                label: l10n.collectionCashOut,
                amount: cashOut,
                tone: MoneyTone.plain,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// One of the two cash boxes, live as the inputs beneath are edited.
class _CashBox extends StatelessWidget {
  const _CashBox({
    super.key,
    required this.label,
    required this.amount,
    required this.tone,
  });

  final String label;
  final double amount;
  final MoneyTone tone;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 11, color: context.colors.onSurfaceVariant),
          ),
          const SizedBox(height: 2),
          // FittedBox rather than wrapping: a cash figure is one number and
          // must stay whole, even at a 2x font scale in a half-width box.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: MoneyText(
              amount,
              tone: tone,
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({
    required this.message,
    required this.canSave,
    required this.onSave,
  });

  /// Why Save is disabled, when there is something to explain.
  final String? message;
  final bool canSave;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      decoration: BoxDecoration(
        color: context.colors.surface,
        border: Border(top: BorderSide(color: context.colors.outlineVariant)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (message != null) ...[
                Text(
                  message!,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: context.semantics.danger,
                  ),
                ),
                const SizedBox(height: 6),
              ],
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: canSave ? onSave : null,
                  child: Text(l10n.actionSave),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DragHandle extends StatelessWidget {
  const _DragHandle();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 4),
      child: Center(
        child: Container(
          width: 36,
          height: 4,
          decoration: BoxDecoration(
            color: context.colors.outlineVariant,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    );
  }
}

/// A loan held as credit — nothing to collect, but shown so the officer knows
/// where the loan went.
class _CreditCard extends StatelessWidget {
  const _CreditCard({required this.component, required this.credit});

  final String component;
  final double credit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: context.colors.surfaceContainer,
        border: Border.all(color: context.colors.outlineVariant),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, size: 14, color: context.semantics.pending),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '$component · ${l10n.rowOverpaidShort} · '
              '${MoneyText.format(credit.abs())}',
              style: TextStyle(
                fontSize: 12.5,
                color: context.colors.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
