import 'package:flutter/material.dart';

import '../../../../config/theme/theme_context.dart';

/// A one- or two-column responsive grid of form fields.
///
/// The form used to hand every field a pixel width computed by the screen, which
/// meant each field had to be told how wide it was allowed to be and the two
/// side-by-side composites (date-of-birth with its age, marital status with the
/// spouse name) had to compute it again. Here the grid owns the arithmetic: one
/// column on a phone, two once there is room for two fields to sit side by side,
/// and every child is simply `Expanded` into its cell.
///
/// Columns are decided by [minColumnWidth] rather than a hardcoded breakpoint,
/// so a step with long Bangla labels and a 1.5× text scale still gets two
/// columns if its labels fit, and only drops to one when they genuinely do not.
class MemberFieldGrid extends StatelessWidget {
  const MemberFieldGrid({
    super.key,
    required this.children,
    this.spacing = 16,
    this.minColumnWidth = 280,
  });

  final List<Widget> children;

  final double spacing;

  /// How much width a single column needs before a second is worth adding.
  final double minColumnWidth;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        final inner = constraints.maxWidth;
        final columns =
            inner >= minColumnWidth * 2 + spacing ? 2 : 1;
        final rows = <Widget>[];

        for (var start = 0; start < children.length; start += columns) {
          final slice = children.sublist(
            start,
            (start + columns).clamp(0, children.length),
          );
          rows.add(
            Padding(
              padding: EdgeInsets.only(
                bottom: start + columns >= children.length ? 0 : spacing,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < columns; i++) ...[
                    if (i > 0) SizedBox(width: spacing),
                    Expanded(
                      // A short final row would otherwise stretch its one child
                      // across the full width; keep it at its column's share.
                      child: i < slice.length
                          ? slice[i]
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: rows,
        );
      },
    );
  }
}

/// A label sitting above a field rather than floating inside it.
///
/// Above, because the form puts fields side by side and a floating label is
/// clipped by the narrower column — "Spouse's name" and the Bangla equivalents
/// are the fields that break first, and a clipped label is an unreadable one.
///
/// Named `MemberFieldLabel` rather than `MemberField`: the domain already owns
/// `MemberField` as the *field a rule is about*, and two types with that name in
/// one file's imports is a name the reader has to disambiguate by eye.
class MemberFieldLabel extends StatelessWidget {
  const MemberFieldLabel({
    super.key,
    required this.label,
    required this.child,
    this.required = false,
  });

  final String label;
  final Widget child;
  final bool required;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            text: label,
            children: [
              if (required)
                TextSpan(
                  text: ' *',
                  style: TextStyle(
                    color: context.semantics.danger,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        // A minimum, not a fixed height: the input is free to grow when a Bangla
        // label or a large text scale needs the extra line.
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: child,
        ),
      ],
    );
  }
}
