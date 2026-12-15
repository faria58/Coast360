import 'package:flutter/material.dart';

import '../../../../core/widgets/app_logo.dart';

import '../../../../config/theme/theme_context.dart';

/// Shown only while [AuthCubit.restore] decides where to go.
///
/// The router redirects away as soon as the session check resolves, so this is
/// intentionally minimal — a branded pause, not a loading screen with content.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // White rather than the brand colour, so the mark shows in its own
      // colours instead of needing a tile behind it.
      backgroundColor: context.colors.surface,
      body: Center(child: AppLogo.plain(height: 88)),
    );
  }
}
