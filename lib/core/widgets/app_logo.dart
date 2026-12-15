import 'package:flutter/material.dart';

import '../../config/theme/app_colors.dart';

/// COAST Foundation's mark.
///
/// The logo is a red sun over blue waves on a transparent background, and the
/// waves are the same blue as this app's primary. Dropping it straight onto a
/// branded header would make half the mark disappear, so [AppLogo.onBrand]
/// seats it on a light tile. Use [AppLogo.plain] on white or near-white.
///
/// The asset is 563×443 — wider than tall. Everything here sizes by **height**
/// and lets the width follow, so the mark is never squashed into a square.
class AppLogo extends StatelessWidget {
  const AppLogo.plain({super.key, this.height = 40}) : _onBrand = false;

  /// For placement on the primary gradient or any saturated surface.
  const AppLogo.onBrand({super.key, this.height = 40}) : _onBrand = true;

  final double height;
  final bool _onBrand;

  static const String asset = 'assets/images/logo.png';

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      asset,
      height: height,
      fit: BoxFit.contain,
      // The mark carries the brand on its own; a screen reader does not need
      // it announced on every screen it appears.
      excludeFromSemantics: true,
      // A missing or corrupt asset must not take down the login screen — the
      // officer can still sign in without seeing a logo.
      errorBuilder: (_, _, _) => SizedBox(height: height),
    );

    if (!_onBrand) return image;

    final padding = height * 0.28;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: padding,
        vertical: padding * 0.8,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(height * 0.34),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: image,
    );
  }
}
