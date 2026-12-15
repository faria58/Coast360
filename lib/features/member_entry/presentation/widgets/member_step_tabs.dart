import 'package:flutter/material.dart';

import '../../../../config/l10n/app_localizations.dart';
import '../../../../config/theme/theme_context.dart';
import '../../domain/entities/member_vocabularies.dart';

/// The step bar: five icons, any of which jumps straight to that step.
///
/// This replaces a progress indicator that could only be read. An officer who
/// has noticed the address is incomplete from the *address* step must be able to
/// leave, fill in three more things, and come back — with a bar that only moves
/// on Back and Next, the only route between two steps is walking the whole form
/// twice. Tapping the icon is the difference between one gap-filling round trip
/// and two.
///
/// The icons carry no text. Step titles here were "Others" and "Additional
/// information" — labels that describe the absence of a subject rather than its
/// presence, and that a Bangla officer had to translate on the spot. The names
/// survive as screen-reader labels, which is where an untranslatable icon needs
/// them, and as the step's own section headings where one helps.
///
/// Steps holding a violation carry a marker, so a save refused on step 2 does
/// not become a hunt through five screens.
class MemberStepTabs extends StatelessWidget {
  const MemberStepTabs({
    super.key,
    required this.current,
    required this.onSelect,
    this.flagged = const {},
    this.enabled = true,
  });

  final MemberStep current;
  final ValueChanged<MemberStep> onSelect;

  /// Steps with at least one unmet rule on them.
  final Set<MemberStep> flagged;

  /// False while a save is in flight, so the officer cannot navigate away from
  /// a submission mid-flight.
  final bool enabled;

  /// Presentation-only, so the domain enum stays free of Flutter. A new step
  /// without an entry here fails to compile at the switch rather than drawing
  /// nothing.
  static const icons = <MemberStep, IconData>{
    MemberStep.member: Icons.badge_outlined,
    MemberStep.contact: Icons.contact_phone_outlined,
    MemberStep.address: Icons.home_outlined,
    MemberStep.images: Icons.photo_camera_outlined,
    MemberStep.other: Icons.assignment_outlined,
  };

  static String labelOf(MemberStep step, AppLocalizations l10n) =>
      switch (step) {
        MemberStep.member => l10n.memberStepMember,
        MemberStep.contact => l10n.memberStepContact,
        MemberStep.address => l10n.memberStepAddress,
        MemberStep.images => l10n.memberStepImages,
        MemberStep.other => l10n.memberStepOther,
      };

  static String needsAttentionHint(BuildContext context) =>
      AppLocalizations.of(context).memberStepNeedsAttention;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      color: context.colors.surface,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              for (final step in MemberStep.values)
                Expanded(
                  child: _StepTab(
                    step: step,
                    selected: step == current,
                    // A step before the current one has already been walked
                    // past; it is still directly reachable.
                    reached: step.index <= current.index,
                    flagged: flagged.contains(step),
                    enabled: enabled,
                    label: labelOf(step, l10n),
                    onTap: () => onSelect(step),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          _ProgressBar(current: current),
        ],
      ),
    );
  }
}

class _StepTab extends StatelessWidget {
  const _StepTab({
    required this.step,
    required this.selected,
    required this.reached,
    required this.flagged,
    required this.enabled,
    required this.label,
    required this.onTap,
  });

  final MemberStep step;
  final bool selected;
  final bool reached;
  final bool flagged;
  final bool enabled;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final icon = MemberStepTabs.icons[step]!;
    final color = selected
        ? Colors.white
        : (reached ? context.colors.primary : context.colors.onSurfaceVariant);

    return Semantics(
      // The icon is the whole control, so the name has to be attached here.
      label: label,
      button: true,
      selected: selected,
      // A red dot is invisible to a screen reader, so the marker has to be
      // said as well as drawn — otherwise "something to fix" is a thing a
      // sighted officer is told and a blind one is not.
      hint: flagged
          ? MemberStepTabs.needsAttentionHint(context)
          : null,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: selected
                          ? context.colors.primary
                          : (flagged
                              ? context.semantics.danger.withValues(alpha: 0.08)
                              : Colors.transparent),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected
                            ? context.colors.primary
                            : (flagged
                                ? context.semantics.danger.withValues(alpha: 0.45)
                                : context.colors.outlineVariant),
                        width: 1.5,
                      ),
                    ),
                    child: Icon(
                      icon,
                      size: 20,
                      color: flagged && !selected ? context.semantics.danger : color,
                    ),
                  ),
                  if (flagged && !selected)
                    Positioned(
                      right: -1,
                      top: -1,
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: context.semantics.danger,
                          shape: BoxShape.circle,
                          border: Border.all(color: context.colors.surface, width: 1.5),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The thin bar under the icons.
///
/// Segments are `Expanded`, so the number of steps can change without this
/// needing to know it — see `test/features/member_entry/step_tabs_test.dart`.
class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.current});

  final MemberStep current;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < MemberStep.values.length; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: Container(
              height: 4,
              decoration: BoxDecoration(
                color: i <= current.index ? context.colors.primary : context.colors.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
