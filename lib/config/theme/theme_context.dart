import 'package:flutter/material.dart';

import 'app_semantics.dart';

/// Short reads for the theme, so a widget says `context.colors.onSurface`
/// instead of threading `Theme.of(context).colorScheme` through every line.
///
/// Prefer these over `AppColors.*` in anything that must follow the light/dark
/// theme; the `AppColors` constants are the light values only.
extension AppThemeContext on BuildContext {
  ColorScheme get colors => Theme.of(this).colorScheme;

  TextTheme get texts => Theme.of(this).textTheme;

  AppSemantics get semantics => AppSemantics.of(this);
}
