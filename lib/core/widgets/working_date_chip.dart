import 'package:flutter/material.dart';

import '../../config/theme/theme_context.dart';
import '../services/working_date_service.dart';
import '../utils/app_date.dart';

/// The global working date, shown in the app bar on every screen.
///
/// It lives here rather than in settings because getting it wrong misfiles a
/// whole day of collections, and the mistake is invisible until reconciliation.
/// When the date is not today it turns amber — a deliberate backdated entry is
/// legitimate, but it should never happen unnoticed.
class WorkingDateChip extends StatelessWidget {
  const WorkingDateChip({super.key, required this.service, this.onTap});

  final WorkingDateService service;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final colors = context.colors;
        final semantics = context.semantics;
        final backdated = service.isBackdated;
        final color = backdated ? semantics.pending : colors.primary;
        final bgColor = backdated
            ? semantics.pending.withValues(alpha: 0.1)
            : colors.primaryContainer;
        final borderColor = backdated
            ? semantics.pending.withValues(alpha: 0.3)
            : colors.primary.withValues(alpha: 0.2);

        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderColor, width: 1),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.event_outlined, size: 16, color: color),
                  const SizedBox(width: 6),
                  Text(
                    AppDate.display(service.current),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: color,
                      letterSpacing: -0.1,
                    ),
                  ),
                  if (onTap != null) ...[
                    const SizedBox(width: 2),
                    Icon(Icons.arrow_drop_down, size: 18, color: color),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Opens the working-date picker.
///
/// The range is deliberately asymmetric: a month back covers catching up on a
/// missed route, while future dates are disallowed entirely — collecting cash
/// against tomorrow is always an error.
Future<void> pickWorkingDate(
  BuildContext context,
  WorkingDateService service,
) async {
  final now = DateTime.now();
  final picked = await showDatePicker(
    context: context,
    initialDate: service.current,
    firstDate: now.subtract(const Duration(days: 31)),
    lastDate: now,
  );

  if (picked != null) await service.set(picked);
}
