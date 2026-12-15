import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../config/theme/theme_context.dart';

/// Formatting rules shared by every money input in the app.
///
/// Kept in one place so the two field widgets cannot drift apart. The
/// two-decimal limit matters: without it "12.345" reaches the payload and is
/// rounded server-side into a figure that no longer matches the receipt in the
/// member's hand.
abstract final class MoneyInput {
  static const String symbol = '৳';

  /// Whole taka only — for the collection form, whose amounts the server
  /// stores as integers (06 Oct 2026: `1000.0` was refused as an `Int32`).
  static final List<TextInputFormatter> wholeTakaFormatters = [
    FilteringTextInputFormatter.digitsOnly,
  ];

  static const TextInputType wholeTakaKeyboard = TextInputType.number;

  /// A whole-taka figure for a whole-taka box: `500`, never `500.00`.
  static String formatWhole(double amount) => '${amount.round()}';

  static final List<TextInputFormatter> formatters = [
    FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
  ];

  static const TextInputType keyboard = TextInputType.numberWithOptions(
    decimal: true,
  );

  /// Amounts are written with two decimals everywhere, so a quick-filled value
  /// reads the same as a typed one — "500.00", never "500.0".
  static String format(double amount) => amount.toStringAsFixed(2);

  static double parse(String text) => double.tryParse(text.trim()) ?? 0;
}

/// A compact, single-line money input sized to sit inside a list row.
///
/// The taller [AmountField] stacks a label, a due line and Full/Half chips,
/// which is right for a bottom sheet and far too tall when 26 of them are on
/// one page. This is the same input with the chrome removed.
class InlineAmountField extends StatelessWidget {
  const InlineAmountField({
    super.key,
    required this.controller,
    this.focusNode,
    this.enabled = true,
    this.readOnly = false,
    this.hasError = false,
    this.onChanged,
    this.onSubmitted,
    this.textInputAction,
    this.width = 118,
    this.wholeTaka = false,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final bool enabled;

  /// Used when the value is the sum of other fields and must not be typed into
  /// directly — the officer edits the parts instead.
  final bool readOnly;

  final bool hasError;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputAction? textInputAction;
  final double width;

  /// Digits only, no decimal point — for amounts the server takes as integers.
  final bool wholeTaka;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final danger = context.semantics.danger;

    return SizedBox(
      width: width,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        enabled: enabled,
        readOnly: readOnly,
        keyboardType: wholeTaka
            ? MoneyInput.wholeTakaKeyboard
            : MoneyInput.keyboard,
        inputFormatters: wholeTaka
            ? MoneyInput.wholeTakaFormatters
            : MoneyInput.formatters,
        textAlign: TextAlign.right,
        textInputAction: textInputAction,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          // Tabular figures so the decimal points line up down the column —
          // an officer scans this against a paper register.
          fontFeatures: const [FontFeature.tabularFigures()],
          color: readOnly ? colors.onSurfaceVariant : colors.onSurface,
        ),
        decoration: InputDecoration(
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 10,
          ),
          prefixText: '${MoneyInput.symbol} ',
          prefixStyle: TextStyle(fontSize: 13, color: colors.onSurfaceVariant),
          filled: true,
          fillColor: readOnly ? colors.surfaceContainer : colors.surfaceContainerHigh,
          enabledBorder: _border(hasError ? danger : colors.outlineVariant),
          focusedBorder: _border(hasError ? danger : colors.primary, width: 1.5),
          disabledBorder: _border(colors.outlineVariant),
        ),
      ),
    );
  }

  static OutlineInputBorder _border(Color color, {double width = 1}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: color, width: width),
      );
}
