import 'package:flutter/material.dart';

import '../../config/l10n/app_localizations.dart';
import '../../config/theme/theme_context.dart';
import 'inline_amount_field.dart';
import 'money_text.dart';

/// Money entry, tuned for one-handed use in the field.
///
/// The common case by far is "paid the full due amount", so the field starts
/// pre-filled with [dueAmount] and the officer only touches it when the payment
/// differs. Full/Half chips cover most of the rest, which keeps the keyboard
/// out of the way for the majority of members on a route.
class AmountField extends StatefulWidget {
  const AmountField({
    super.key,
    required this.label,
    required this.controller,
    this.dueAmount,
    this.onChanged,
    this.enabled = true,
  });

  final String label;
  final TextEditingController controller;

  /// Shown as context and used by the quick-fill chips. Null when there is no
  /// meaningful due (e.g. voluntary savings).
  final double? dueAmount;

  final ValueChanged<double>? onChanged;
  final bool enabled;

  @override
  State<AmountField> createState() => _AmountFieldState();
}

class _AmountFieldState extends State<AmountField> {
  void _fill(double value) {
    widget.controller.text = MoneyInput.format(value);
    widget.onChanged?.call(value);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final due = widget.dueAmount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              widget.label,
              style: context.texts.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
                color: context.colors.onSurface,
              ),
            ),
            if (due != null)
              Row(
                children: [
                  Text(
                    '${l10n.collectionDue} ',
                    style: context.texts.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  MoneyText(
                    due,
                    tone: MoneyTone.due,
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
          ],
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: widget.controller,
          enabled: widget.enabled,
          // decimal: true gives the numeric pad with a separator, which is the
          // only keyboard this field ever needs.
          keyboardType: MoneyInput.keyboard,
          textAlign: TextAlign.right,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
          // Shared with InlineAmountField — see MoneyInput for why two
          // decimals are enforced.
          inputFormatters: MoneyInput.formatters,
          decoration: const InputDecoration(
            prefixText: '${MoneyInput.symbol}  ',
          ),
          onChanged: (value) =>
              widget.onChanged?.call(MoneyInput.parse(value)),
        ),
        if (due != null && due > 0 && widget.enabled) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              ActionChip(
                label: Text(l10n.collectionFillFull),
                onPressed: () => _fill(due),
              ),
              ActionChip(
                label: Text(l10n.collectionFillHalf),
                onPressed: () => _fill(due / 2),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
