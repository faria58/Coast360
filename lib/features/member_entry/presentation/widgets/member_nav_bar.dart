import 'package:flutter/material.dart';

import '../../../../config/l10n/app_localizations.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../core/widgets/app_button.dart';

/// Back and Next, pinned to the foot of the screen.
///
/// These used to sit at the end of the scrolling column, which put them behind
/// a screenful of fields: on the busiest steps the officer scrolled past a dozen
/// inputs, reached the bottom, found the button, and had to scroll back up to
/// read the error it had just raised. Pinned, they are in the same place on
/// every step, and the keyboard cannot push them off.
class MemberNavBar extends StatelessWidget {
  const MemberNavBar({
    super.key,
    required this.onBack,
    required this.onNext,
    required this.onSubmit,
    required this.isFirst,
    required this.isLast,
    required this.busy,
  });

  final VoidCallback onBack;
  final VoidCallback onNext;
  final VoidCallback onSubmit;
  final bool isFirst;
  final bool isLast;

  /// A save is in flight; both buttons lock and Next shows progress.
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      decoration: BoxDecoration(
        color: context.colors.surface,
        border: Border(top: BorderSide(color: context.colors.outlineVariant)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            if (!isFirst) ...[
              Expanded(
                child: AppButton.outlined(
                  onPressed: busy ? null : onBack,
                  icon: const Icon(Icons.arrow_back),
                  label: l10n.actionBack,
                ),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: isLast
                  ? AppButton.primary(
                      onPressed: busy ? null : onSubmit,
                      busy: busy,
                      icon: const Icon(Icons.save_outlined),
                      label: busy ? l10n.memberSaving : l10n.memberCreateTitle,
                    )
                  : AppButton.primary(
                      onPressed: busy ? null : onNext,
                      icon: const Icon(Icons.arrow_forward),
                      label: l10n.actionNext,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
