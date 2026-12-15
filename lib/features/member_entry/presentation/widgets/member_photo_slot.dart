import 'dart:io';

import 'package:flutter/material.dart';

import '../../../../config/l10n/app_localizations.dart';
import '../../../../config/theme/theme_context.dart';

/// One attachment slot: a photo, a signature or a NID scan.
///
/// Two ways in, always both visible rather than hidden behind a menu: an officer
/// standing in a field office with the member in front of them wants to decide
/// between the camera and the gallery in one glance, not open a sheet to find out
/// there is a choice. The two buttons stack instead of sitting side by side
/// because the tile is half the screen width and "Choose file" does not survive
/// an ellipsis in Bangla.
///
/// The slot is a preview plus its label, not a `FormField`: a missing photo is
/// not one of the server's required fields, so nothing here reports a missing
/// attachment as an error.
class MemberPhotoSlot extends StatelessWidget {
  const MemberPhotoSlot({
    super.key,
    required this.label,
    required this.path,
    required this.fileName,
    required this.onCapture,
    required this.onPickFile,
    required this.onClear,
  });

  final String label;

  /// The local path that will be uploaded, or null when nothing is attached.
  final String? path;

  /// The file's name, which is what the officer recognises it by. A camera
  /// capture has no meaningful name of its own, so this falls back to the
  /// field's label.
  final String? fileName;

  final VoidCallback onCapture;
  final VoidCallback onPickFile;
  final VoidCallback onClear;

  /// Extensions `Image.file` can render. A PDF is a legitimate upload for a
  /// signature but cannot be previewed, so it gets a document icon instead of a
  /// decode attempt.
  static const _previewable = {
    '.jpg',
    '.jpeg',
    '.png',
    '.webp',
    '.gif',
    '.bmp',
  };

  bool get _canPreview {
    final lower = path?.toLowerCase();
    if (lower == null) return false;
    return _previewable.any(lower.endsWith);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final attached = path != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Preview(
          path: path,
          canPreview: _canPreview,
          label: label,
          onTap: attached ? onPickFile : onCapture,
          onClear: attached ? onClear : null,
        ),
        const SizedBox(height: 8),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 2),
        Text(
          attached ? (fileName ?? l10n.memberFileAttached) : l10n.memberTapToUpload,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 11.5,
            color: attached ? context.semantics.success : context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 10),
        _SourceButton(
          icon: Icons.photo_camera_outlined,
          label: l10n.memberTakePhoto,
          onPressed: onCapture,
        ),
        const SizedBox(height: 6),
        _SourceButton(
          icon: Icons.upload_file,
          label: l10n.memberChooseFile,
          onPressed: onPickFile,
        ),
      ],
    );
  }
}

class _Preview extends StatelessWidget {
  const _Preview({
    required this.path,
    required this.canPreview,
    required this.label,
    required this.onTap,
    this.onClear,
  });

  final String? path;
  final bool canPreview;
  final String label;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final attached = path != null;

    return Stack(
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: AspectRatio(
              // Square: an ID photo is portrait and a NID scan is landscape, and
              // a fixed ratio would crop whichever one it did not suit. The
              // image is letterboxed inside this instead.
              aspectRatio: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: attached
                      ? context.semantics.success.withValues(alpha: 0.06)
                      : context.colors.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: attached
                        ? context.semantics.success.withValues(alpha: 0.4)
                        : context.colors.outlineVariant,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(11),
                  child: canPreview
                      ? Image.file(
                          File(path!),
                          fit: BoxFit.contain,
                          // A file deleted or truncated between being picked and
                          // being previewed must not take the step down with it.
                          errorBuilder: (_, _, _) => _placeholder(context),
                        )
                      : _placeholder(context, icon: attached ? Icons.description : null),
                ),
              ),
            ),
          ),
        ),
        if (onClear != null)
          Positioned(
            top: 0,
            right: 0,
            child: IconButton(
              onPressed: onClear,
              iconSize: 18,
              visualDensity: VisualDensity.compact,
              style: IconButton.styleFrom(
                backgroundColor: context.colors.surface,
                foregroundColor: context.semantics.danger,
              ),
              icon: const Icon(Icons.close),
              tooltip: AppLocalizations.of(context).memberRemovePhoto,
            ),
          ),
      ],
    );
  }

  Widget _placeholder(BuildContext context, {IconData? icon}) => Center(
        child: Icon(
          icon ?? Icons.add_a_photo_outlined,
          size: 30,
          color: icon == null ? context.semantics.success : context.colors.onSurfaceVariant,
        ),
      );
}

class _SourceButton extends StatelessWidget {
  const _SourceButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 17),
      label: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
      ),
      style: OutlinedButton.styleFrom(
        // A minimum, not a fixed height — at a 2× text scale a fixed one clips
        // the Bangla label.
        minimumSize: const Size(0, 40),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        foregroundColor: context.colors.primary,
        side: BorderSide(color: context.colors.primary),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}
