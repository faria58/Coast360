import 'package:flutter/material.dart';

import '../../config/l10n/app_localizations.dart';
import '../../config/theme/theme_context.dart';

/// A searchable bottom-sheet picker.
///
/// Exists because several of this app's lists are far too long to scroll: 131
/// loan purposes, 22 components, and up to 428 members in a single group. A
/// plain `DropdownButton` on any of those is unusable on a phone held in one
/// hand.
///
/// Filtering runs over an in-memory list here, which is fine at these sizes.
/// The full 1,543-member search goes through an indexed SQL query instead —
/// see `SyncDao.searchMembers`.
Future<T?> showSearchablePicker<T>({
  required BuildContext context,
  required String title,
  required List<T> items,
  required String Function(T) label,
  String Function(T)? subtitle,
  T? selected,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _PickerSheet<T>(
      title: title,
      items: items,
      label: label,
      subtitle: subtitle,
      selected: selected,
    ),
  );
}

class _PickerSheet<T> extends StatefulWidget {
  const _PickerSheet({
    required this.title,
    required this.items,
    required this.label,
    this.subtitle,
    this.selected,
  });

  final String title;
  final List<T> items;
  final String Function(T) label;
  final String Function(T)? subtitle;
  final T? selected;

  @override
  State<_PickerSheet<T>> createState() => _PickerSheetState<T>();
}

class _PickerSheetState<T> extends State<_PickerSheet<T>> {
  String _query = '';

  List<T> get _visible {
    final term = _query.trim().toLowerCase();
    if (term.isEmpty) return widget.items;
    return widget.items
        .where(
          (item) =>
              widget.label(item).toLowerCase().contains(term) ||
              (widget.subtitle?.call(item).toLowerCase().contains(term) ??
                  false),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final visible = _visible;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SizedBox(
        // Tall enough to show a useful number of rows, short enough that the
        // sheet still reads as a sheet.
        height: MediaQuery.of(context).size.height * 0.75,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    autofocus: widget.items.length > 15,
                    onChanged: (value) => setState(() => _query = value),
                    decoration: InputDecoration(
                      hintText: l10n.actionSearch,
                      prefixIcon: const Icon(Icons.search),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: visible.isEmpty
                  ? Center(
                      child: Text(
                        l10n.searchNoResults,
                        style: TextStyle(color: context.colors.onSurfaceVariant),
                      ),
                    )
                  : ListView.separated(
                      itemCount: visible.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final item = visible[index];
                        final isSelected = item == widget.selected;

                        return ListTile(
                          onTap: () => Navigator.of(context).pop(item),
                          title: Text(
                            widget.label(item),
                            style: TextStyle(
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                          subtitle: widget.subtitle == null
                              ? null
                              : Text(widget.subtitle!(item)),
                          trailing: isSelected
                              ? Icon(
                                  Icons.check,
                                  color: context.colors.primary,
                                )
                              : null,
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A form field that opens a [showSearchablePicker].
class PickerField extends StatelessWidget {
  const PickerField({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
    this.enabled = true,
    this.required = false,
    this.errorText,
  });

  final String label;

  /// Display text, or null for the empty state.
  final String? value;
  final VoidCallback onTap;
  final bool enabled;
  final bool required;

  /// A picker is not a [FormField], so `Form.validate()` cannot see it. Screens
  /// that require a selection pass the message in here and show it themselves —
  /// otherwise a required picker looks optional, and the omission only surfaces
  /// later as a null on submit.
  final String? errorText;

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
          style: context.texts.labelMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(10),
          child: InputDecorator(
            decoration: InputDecoration(
              enabled: enabled,
              errorText: errorText,
              suffixIcon: const Icon(Icons.keyboard_arrow_down),
            ),
            child: Text(
              value ?? AppLocalizations.of(context).formSelect,
              style: TextStyle(
                fontSize: 15,
                color: value == null
                    ? context.colors.onSurfaceVariant
                    : context.colors.onSurface,
                fontWeight: value == null ? FontWeight.w400 : FontWeight.w500,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
