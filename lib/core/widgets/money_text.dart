import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../config/theme/theme_context.dart';

/// How an amount is being used, which decides its colour.
enum MoneyTone {
  /// Neutral figure.
  plain,

  /// Money received or a settled balance.
  received,

  /// Money still owed.
  due,

  /// A negative or problem amount.
  danger,
}

/// The single way an amount is rendered anywhere in the app.
///
/// Field officers reconcile these figures against a paper register and cash in
/// hand, so ambiguity is the enemy: one format, thousands separators, a fixed
/// two decimals, and tabular figures so digits line up column-wise down a list.
///
/// Amounts are always formatted in the `en` locale for the same reason dates
/// are — Bangla digits would not match the register or the web system.
class MoneyText extends StatelessWidget {
  const MoneyText(
    this.amount, {
    super.key,
    this.tone = MoneyTone.plain,
    this.style,
    this.showSymbol = true,
  });

  final num amount;
  final MoneyTone tone;
  final TextStyle? style;
  final bool showSymbol;

  static final NumberFormat _format = NumberFormat('#,##0.00', 'en');

  /// Formats without building a widget, for labels that embed an amount.
  static String format(num amount, {bool showSymbol = true}) =>
      '${showSymbol ? '৳ ' : ''}${_format.format(amount)}';

  @override
  Widget build(BuildContext context) {
    final semantics = context.semantics;
    final color = switch (tone) {
      MoneyTone.plain => context.colors.onSurface,
      MoneyTone.received => semantics.success,
      MoneyTone.due => semantics.due,
      MoneyTone.danger => semantics.danger,
    };

    return Text(
      format(amount, showSymbol: showSymbol),
      style: (style ?? const TextStyle()).copyWith(
        color: color,
        fontWeight: FontWeight.w600,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      textAlign: TextAlign.right,
      // Amounts must never be abbreviated away — a truncated figure is worse
      // than a wrapped one.
      softWrap: false,
      overflow: TextOverflow.visible,
    );
  }
}
