import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/database/daos/collection_dao.dart';
import '../../core/di/injection.dart';
import '../../core/services/locale_service.dart';
import '../../core/widgets/app_logo.dart';
import '../../core/widgets/money_text.dart';
import '../../features/authentication/domain/entities/officer.dart';
import '../../features/authentication/presentation/cubit/auth_cubit.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import 'router.dart';
import '../theme/theme_context.dart';

/// The signed-in navigation drawer.
///
/// It lives on the dashboard — the app's hub. Collection and member entry are
/// started from the dashboard's own buttons, so the drawer does not repeat
/// them: it holds what the dashboard does not, and the two things that are not
/// screens — language and sign-out.
class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final officer = context.select<AuthCubit, Officer?>((c) => c.officer);

    void push(AppRoutes route) {
      Navigator.of(context).pop();
      context.pushNamed(route.name);
    }

    return Drawer(
      backgroundColor: context.colors.surface,
      child: Column(
        children: [
          _DrawerHeader(officer: officer),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                _DrawerItem(
                  icon: Icons.sync_outlined,
                  label: l10n.syncTitle,
                  onTap: () => push(AppRoutes.sync),
                ),

                const _DrawerDivider(),
                const _LanguageItem(),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(12),
            child: _DrawerItem(
              icon: Icons.logout,
              label: l10n.actionLogout,
              tint: context.semantics.danger,
              onTap: () => _confirmSignOut(context),
            ),
          ),
        ],
      ),
    );
  }
}

/// Signing out wipes the device, so it asks first — and the question it asks
/// depends on what is at stake.
///
/// With nothing queued it is a mild confirmation. With unsent collections it
/// names the count and the amount, because those records are an officer's only
/// evidence of cash they are physically holding, and no amount of signing back
/// in brings them back. The safe action is offered first and the destructive
/// one is labelled for what it does.
Future<void> _confirmSignOut(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final pending = await getIt<CollectionDao>().pendingSummary();
  if (!context.mounted) return;

  final atRisk = pending.count > 0;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      icon: Icon(
        atRisk ? Icons.warning_amber_rounded : Icons.logout,
        color: atRisk ? context.semantics.danger : context.colors.onSurfaceVariant,
      ),
      title: Text(l10n.logoutConfirmTitle),
      content: Text(
        atRisk
            ? l10n.logoutConfirmPending(
                pending.count,
                MoneyText.format(pending.amount),
              )
            : l10n.logoutConfirmPlain,
        style: const TextStyle(height: 1.45),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(atRisk ? l10n.logoutUploadFirst : l10n.actionCancel),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          style: TextButton.styleFrom(foregroundColor: context.semantics.danger),
          child: Text(atRisk ? l10n.logoutAnyway : l10n.actionLogout),
        ),
      ],
    ),
  );

  if (!context.mounted) return;
  if (confirmed ?? false) {
    Navigator.of(context).pop();
    await context.read<AuthCubit>().signOut();
  }
}

/// Officer identity, on the brand gradient.
///
/// Their office is shown alongside their name because `officeId` is stamped on
/// every collection they upload — if they are signed in to the wrong branch,
/// this is where they would notice.
class _DrawerHeader extends StatelessWidget {
  const _DrawerHeader({required this.officer});

  final Officer? officer;

  @override
  Widget build(BuildContext context) {
    final name = officer?.name.trim() ?? '';
    final initials = name.isEmpty
        ? '?'
        : name
              .split(RegExp(r'\s+'))
              .where((part) => part.isNotEmpty)
              .take(2)
              .map((part) => part[0].toUpperCase())
              .join();

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: AppColors.brandGradient,
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 56,
                    width: 56,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      initials,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const AppLogo.onBrand(height: 24),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                name.isEmpty ? 'Field officer' : name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (officer?.designation != null) ...[
                const SizedBox(height: 2),
                Text(
                  officer!.designation!,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 12.5,
                  ),
                ),
              ],
              if (officer?.officeName.isNotEmpty ?? false) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.business_outlined,
                        size: 13,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        officer!.officeName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailing,
    this.tint,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Widget? trailing;
  final Color? tint;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
    child: ListTile(
      onTap: onTap,
      dense: true,
      visualDensity: const VisualDensity(vertical: -0.5),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      leading: Icon(icon, size: 21, color: tint ?? context.colors.onSurfaceVariant),
      title: Text(
        label,
        style: TextStyle(
          fontSize: 14.5,
          fontWeight: FontWeight.w600,
          color: tint ?? context.colors.onSurface,
          letterSpacing: -0.1,
        ),
      ),
      trailing: trailing,
    ),
  );
}

class _DrawerDivider extends StatelessWidget {
  const _DrawerDivider();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: 8),
    child: Divider(height: 1),
  );
}

class _LanguageItem extends StatefulWidget {
  const _LanguageItem();

  @override
  State<_LanguageItem> createState() => _LanguageItemState();
}

class _LanguageItemState extends State<_LanguageItem> {
  final _service = getIt<LocaleService>();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return _DrawerItem(
      icon: Icons.language,
      label: l10n.languageLabel,
      trailing: Text(
        _service.currentLabel,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: context.colors.primary,
        ),
      ),
      onTap: () async {
        final locale = await showModalBottomSheet<Locale>(
          context: context,
          builder: (_) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final locale in LocaleService.supported)
                  ListTile(
                    onTap: () => Navigator.of(context).pop(locale),
                    title: Text(LocaleService.labelFor(locale)),
                    trailing:
                        _service.locale?.languageCode == locale.languageCode
                        ? Icon(Icons.check, color: context.colors.primary)
                        : null,
                  ),
              ],
            ),
          ),
        );
        if (locale != null) {
          await _service.set(locale);
          if (mounted) setState(() {});
        }
      },
    );
  }
}
