import 'package:flutter/material.dart';

import '../../config/l10n/app_localizations.dart';
import '../../config/theme/theme_context.dart';

/// Placeholder for features whose backend does not exist yet.
///
/// Milestones 3 (approvals, notifications) and 4 (location tracking) have no
/// endpoints in the API collection, no action-level permission model, and — for
/// the map — null coordinates on every member. These screens are routed so the
/// navigation shell is complete and testable, but they state plainly that they
/// are waiting on the server.
///
/// Showing invented data here would be worse than showing nothing: it would
/// make an unbuildable feature look finished during a milestone review.
class AwaitingApiScreen extends StatelessWidget {
  const AwaitingApiScreen({
    super.key,
    required this.title,
    required this.icon,
    this.detail,
  });

  final String title;
  final IconData icon;

  /// What specifically is missing, so the gap is legible without opening docs.
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 56, color: context.colors.onSurfaceVariant),
              const SizedBox(height: 20),
              Text(
                l10n.emptyAwaitingApi,
                style: context.texts.titleMedium?.copyWith(
                  color: context.colors.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                detail ?? l10n.emptyAwaitingApiDetail,
                textAlign: TextAlign.center,
                style: context.texts.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
