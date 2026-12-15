import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../config/l10n/app_localizations.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../core/widgets/inline_amount_field.dart';
import '../../../../core/widgets/searchable_picker.dart';
import 'member_field.dart';

/// A digit field with a live counter under it.
///
/// The count ticks up as the officer types ("7/11"), amber until complete, green
/// with a checkmark the moment the exact required digits are met. Errors surface
/// on each keystroke (`onUserInteraction`) rather than waiting for submit,
/// because a silently-truncated NID is discovered at the bank counter, not here.
class MemberDigitsInput extends StatefulWidget {
  const MemberDigitsInput({
    super.key,
    required this.label,
    required this.controller,
    required this.digits,
    required this.emptyHint,
    required this.invalid,
    this.icon,
    this.startsWith01 = false,
    this.required = false,
    this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final int digits;
  final String emptyHint;
  final String? Function(String text) invalid;
  final IconData? icon;
  final bool startsWith01;
  final bool required;
  final ValueChanged<String>? onChanged;

  @override
  State<MemberDigitsInput> createState() => _MemberDigitsInputState();
}

class _MemberDigitsInputState extends State<MemberDigitsInput> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onTextChanged);
  }

  @override
  void didUpdateWidget(MemberDigitsInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onTextChanged);
      widget.controller.addListener(_onTextChanged);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    super.dispose();
  }

  void _onTextChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = widget.controller.text.trim();
    final length = text.length;
    final prefixOk = !widget.startsWith01 || text.startsWith('01');
    final complete =
        widget.startsWith01 ? length == widget.digits && prefixOk : length == widget.digits;
    final statusColor = complete
        ? context.semantics.success
        : (length == 0 ? context.colors.onSurfaceVariant : context.semantics.pending);

    return MemberFieldLabel(
      label: widget.label,
      required: widget.required,
      child: TextFormField(
        controller: widget.controller,
        onChanged: widget.onChanged,
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(widget.digits),
        ],
        autovalidateMode: AutovalidateMode.onUserInteraction,
        validator: (value) {
          final typed = (value ?? '').trim();
          if (widget.required && typed.isEmpty) {
            return l10n.formEnterField(widget.label);
          }
          return typed.isEmpty ? null : widget.invalid(typed);
        },
        decoration: InputDecoration(
          labelText: null,
          prefixIcon: widget.icon == null
              ? null
              : Icon(widget.icon, color: context.colors.primary),
          errorMaxLines: 2,
          helperText: length == 0 ? widget.emptyHint : '$length/${widget.digits}',
          helperStyle: TextStyle(color: statusColor, fontSize: 12),
          suffixIcon: complete
              ? Icon(Icons.check_circle, color: context.semantics.success)
              : null,
        ),
      ),
    );
  }
}

/// A free-text input. Money is not handled here — see [MemberMoneyInput].
class MemberTextInput extends StatelessWidget {
  const MemberTextInput({
    super.key,
    required this.label,
    required this.controller,
    this.icon,
    this.suffixIcon,
    this.keyboardType,
    this.formatters,
    this.required = false,
    this.readOnly = false,
    this.locked = false,
    this.onTap,
    this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final IconData? icon;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? formatters;
  final bool required;
  final bool readOnly;
  final bool locked;
  final VoidCallback? onTap;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final disabled = locked || (readOnly && onTap == null);
    final l10n = AppLocalizations.of(context);

    return MemberFieldLabel(
      label: label,
      required: required,
      child: TextFormField(
        controller: controller,
        onTap: onTap,
        onChanged: onChanged,
        keyboardType: keyboardType,
        inputFormatters: formatters,
        readOnly: readOnly || locked,
        style: disabled
            ? TextStyle(color: context.colors.onSurfaceVariant, fontWeight: FontWeight.w500)
            : null,
        validator: required
            ? (v) => (v ?? '').trim().isEmpty ? l10n.formEnterField(label) : null
            : null,
        decoration: InputDecoration(
          filled: true,
          fillColor: disabled ? context.colors.surfaceContainer : null,
          prefixIcon: icon == null
              ? null
              : Icon(icon, color: disabled ? context.colors.onSurfaceVariant : context.colors.primary),
          suffixIcon: suffixIcon,
        ),
      ),
    );
  }
}

/// A money input.
class MemberMoneyInput extends StatelessWidget {
  const MemberMoneyInput({
    super.key,
    required this.label,
    required this.controller,
    this.icon,
    this.required = false,
    this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final IconData? icon;
  final bool required;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) => MemberTextInput(
        label: label,
        controller: controller,
        icon: icon,
        required: required,
        keyboardType: MoneyInput.keyboard,
        formatters: MoneyInput.formatters,
        onChanged: onChanged,
      );
}

/// A read-only text input that opens a date picker instead of a keyboard.
class MemberDateInput extends StatelessWidget {
  const MemberDateInput({
    super.key,
    required this.label,
    required this.controller,
    required this.onTap,
    this.icon,
    this.locked = false,
    this.required = false,
  });

  final String label;
  final TextEditingController controller;
  final VoidCallback onTap;
  final IconData? icon;
  final bool locked;
  final bool required;

  @override
  Widget build(BuildContext context) => MemberTextInput(
        label: label,
        controller: controller,
        icon: icon,
        required: required,
        readOnly: true,
        locked: locked,
        onTap: locked ? null : onTap,
        suffixIcon: locked ? null : const Icon(Icons.arrow_drop_down),
      );
}

/// A dropdown over a fixed set of options whose identity is a value of type
/// [T], not its display label.
///
/// The generic matters: the member form used to hold the *localised* label in
/// its state and recover the API's letter from it by list position, so
/// reordering a label in an ARB file silently changed the code sent to the
/// server. Carrying the value and labelling it at the last moment makes that
/// impossible.
class MemberSelectInput<T> extends StatelessWidget {
  const MemberSelectInput({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.labelOf,
    required this.onChanged,
    this.icon,
    this.required = false,
  });

  final String label;
  final T? value;
  final List<T> options;
  final String Function(T) labelOf;
  final ValueChanged<T?> onChanged;
  final IconData? icon;
  final bool required;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return MemberFieldLabel(
      label: label,
      required: required,
      child: DropdownButtonFormField<T>(
        initialValue: value,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: null,
          hintText: l10n.formSelect,
          prefixIcon:
              icon == null ? null : Icon(icon, color: context.colors.primary),
        ),
        items: [
          for (final option in options)
            DropdownMenuItem<T>(
              value: option,
              child: Text(labelOf(option), overflow: TextOverflow.ellipsis),
            ),
        ],
        validator: required
            ? (v) => v == null ? l10n.formEnterField(label) : null
            : null,
        onChanged: onChanged,
      ),
    );
  }
}

/// A [PickerField] with the form's required/error treatment.
///
/// [PickerField] is not a `FormField`, so `Form.validate()` cannot see it — the
/// same limitation the collection screens work around. The error text is
/// therefore supplied by whoever knows the state of the form, which for the
/// address cascade means "the first level still missing".
class MemberPickerInput extends StatelessWidget {
  const MemberPickerInput({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
    this.enabled = true,
    this.required = false,
    this.errorText,
  });

  final String label;
  final String? value;
  final VoidCallback onTap;
  final bool enabled;
  final bool required;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return PickerField(
      label: label,
      value: value,
      enabled: enabled,
      required: required,
      errorText: errorText,
      onTap: onTap,
    );
  }
}

/// A label above a value the officer cannot change.
///
/// Used for the country, which the server fixes. Showing it as a disabled
/// control invites the officer to try to change it; showing it as plain text says
/// plainly that this is a given.
class MemberReadOnlyValue extends StatelessWidget {
  const MemberReadOnlyValue({
    super.key,
    required this.label,
    required this.value,
    this.icon,
  });

  final String label;
  final String value;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return MemberFieldLabel(
      label: label,
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: context.colors.surfaceContainer,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: context.colors.outlineVariant),
        ),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 20, color: context.colors.onSurfaceVariant),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A tick box the officer can read at arm's length in a village.
class MemberToggleTile extends StatelessWidget {
  const MemberToggleTile({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final bool value;
  final ValueChanged<bool?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.colors.outlineVariant),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: CheckboxListTile(
          value: value,
          onChanged: onChanged,
          title: Text(title),
          activeColor: context.colors.primary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}

/// A heading for a group of fields inside a step.
class MemberSubTitle extends StatelessWidget {
  const MemberSubTitle(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.bold,
          color: context.colors.primary,
        ),
      ),
    );
  }
}
