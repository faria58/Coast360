import 'package:flutter/material.dart';

import '../../../../config/l10n/app_localizations.dart';
import '../../../../config/theme/theme_context.dart';
import '../../domain/entities/member_form.dart';
import 'member_photo_slot.dart';

/// Current state of on-device NID OCR extraction on the Photos step.
enum NidScanStatus {
  idle,
  scanning,
  success,
  empty,
  failed,
  pdfOnly,
}

/// The four attachments in two rows of two, led by an NID OCR status banner.
///
/// NID Front and NID Back sit in the top row because capturing the NID first
/// triggers OCR auto-fill for the remaining steps; Member portrait and
/// signature sit together below.
class MemberPhotosSection extends StatelessWidget {
  const MemberPhotosSection({
    super.key,
    required this.files,
    required this.onCapture,
    required this.onPickFile,
    required this.onClear,
    this.nidScanStatus = NidScanStatus.idle,
    this.extractedFieldLabels = const [],
    this.onRescanNid,
  });

  /// Attached local paths, keyed by the slot. Absent keys mean empty.
  final Map<MemberFileField, String> files;

  final void Function(MemberFileField field) onCapture;
  final void Function(MemberFileField field) onPickFile;
  final void Function(MemberFileField field) onClear;

  final NidScanStatus nidScanStatus;
  final List<String> extractedFieldLabels;
  final VoidCallback? onRescanNid;

  static const _left = [MemberFileField.nidFrontImg, MemberFileField.memberImg];
  static const _right = [
    MemberFileField.nidBackImg,
    MemberFileField.signatureImg,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasNidAttachment =
        files.containsKey(MemberFileField.nidFrontImg) ||
        files.containsKey(MemberFileField.nidBackImg);

    String labelFor(MemberFileField field) => switch (field) {
          MemberFileField.memberImg => l10n.memberImage,
          MemberFileField.signatureImg => l10n.memberSignature,
          MemberFileField.nidFrontImg => l10n.memberNidFront,
          MemberFileField.nidBackImg => l10n.memberNidBack,
        };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _NidOcrBanner(
          status: nidScanStatus,
          extractedLabels: extractedFieldLabels,
          canRescan: hasNidAttachment && nidScanStatus != NidScanStatus.scanning,
          onRescan: onRescanNid,
        ),
        const SizedBox(height: 16),
        for (var row = 0; row < _left.length; row++) ...[
          if (row > 0) const SizedBox(height: 16),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _slot(_left[row], labelFor(_left[row])),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _slot(_right[row], labelFor(_right[row])),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _slot(MemberFileField field, String label) => MemberPhotoSlot(
        label: label,
        path: files[field],
        fileName: _nameOf(files[field]),
        onCapture: () => onCapture(field),
        onPickFile: () => onPickFile(field),
        onClear: () => onClear(field),
      );

  /// The last path segment, which is what the officer recognises the file by.
  String? _nameOf(String? path) {
    if (path == null) return null;
    final slash = path.lastIndexOf(RegExp(r'[/\\]'));
    final name = slash >= 0 ? path.substring(slash + 1) : path;
    return name.isEmpty ? null : name;
  }
}

class _NidOcrBanner extends StatelessWidget {
  const _NidOcrBanner({
    required this.status,
    required this.extractedLabels,
    required this.canRescan,
    this.onRescan,
  });

  final NidScanStatus status;
  final List<String> extractedLabels;
  final bool canRescan;
  final VoidCallback? onRescan;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final (Color accent, IconData icon, String title, String? subtitle) =
        switch (status) {
          NidScanStatus.idle => (
            context.colors.primary,
            Icons.document_scanner_outlined,
            l10n.memberNidScanHint,
            null,
          ),
          NidScanStatus.scanning => (
            context.colors.primary,
            Icons.document_scanner_outlined,
            l10n.memberNidScanning,
            null,
          ),
          NidScanStatus.success => (
            context.semantics.success,
            Icons.check_circle_outline,
            l10n.memberNidScanSuccess,
            extractedLabels.isEmpty
                ? null
                : l10n.memberNidAutoFilledFields(extractedLabels.join(', ')),
          ),
          NidScanStatus.empty => (
            context.semantics.pending,
            Icons.info_outline,
            l10n.memberNidScanEmpty,
            null,
          ),
          NidScanStatus.failed => (
            context.semantics.danger,
            Icons.warning_amber_rounded,
            l10n.memberNidScanFailed,
            null,
          ),
          NidScanStatus.pdfOnly => (
            context.semantics.pending,
            Icons.picture_as_pdf_outlined,
            l10n.memberNidPdfSkipOcr,
            null,
          ),
        };

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (status == NidScanStatus.scanning)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: accent,
                ),
              ),
            )
          else
            Icon(icon, size: 20, color: accent),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: context.colors.onSurface,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
                if (canRescan && onRescan != null) ...[
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: onRescan,
                    icon: const Icon(Icons.refresh, size: 16),
                    label: Text(l10n.memberNidRescan),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 36),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      foregroundColor: context.colors.primary,
                      side: BorderSide(color: context.colors.primary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
