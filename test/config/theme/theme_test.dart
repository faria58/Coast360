import 'dart:math' as math;

import 'package:coast_mfi/config/theme/app_colors.dart';
import 'package:coast_mfi/config/theme/app_semantics.dart';
import 'package:coast_mfi/config/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The design system, checked rather than assumed.
///
/// The light palette is what the app renders in the field, so its contrast is
/// the part that has to hold. The dark scheme is verified to be a complete,
/// distinct set of the same roles so the two can never quietly converge.
void main() {
  final light = buildAppTheme(isBangla: false);
  final dark = buildAppTheme(isBangla: false, brightness: Brightness.dark);

  group('light scheme', () {
    test('is seeded from the brand and stays pinned to it', () {
      expect(light.colorScheme.primary, AppColors.brandBlue);
      expect(light.brightness, Brightness.light);
      expect(light.scaffoldBackgroundColor, light.colorScheme.surfaceContainer);
    });

    test('carries the light semantic set', () {
      final semantics = light.extension<AppSemantics>();
      expect(semantics, isNotNull);
      expect(semantics!.success, AppSemantics.light.success);
      expect(semantics.danger, AppColors.danger);
    });
  });

  group('dark scheme', () {
    test('is a complete, distinct set of the same roles', () {
      expect(dark.brightness, Brightness.dark);
      // Not the light values.
      expect(dark.colorScheme.surface, isNot(light.colorScheme.surface));
      expect(dark.colorScheme.onSurface, isNot(light.colorScheme.onSurface));
      expect(dark.colorScheme.primary, isNot(light.colorScheme.primary));
      // Blue 500 is too dark to carry on a dark surface, so the dark primary
      // steps up.
      expect(dark.colorScheme.primary, isNot(AppColors.brandBlue));
    });

    test('carries the dark semantic set', () {
      final semantics = dark.extension<AppSemantics>();
      expect(semantics, isNotNull);
      expect(semantics!.success, AppSemantics.dark.success);
    });
  });

  group('contrast (WCAG)', () {
    // Body text needs 4.5:1; large text and UI/iconography need 3:1.
    const bodyMin = 4.5;
    const uiMin = 3.0;

    for (final (name, theme) in [('light', light), ('dark', dark)]) {
      final scheme = theme.colorScheme;
      final semantics = theme.extension<AppSemantics>()!;

      test('$name: text on surface clears body contrast', () {
        expect(_contrast(scheme.onSurface, scheme.surface), greaterThanOrEqualTo(bodyMin), reason: 'onSurface');
        expect(_contrast(scheme.onSurfaceVariant, scheme.surface), greaterThanOrEqualTo(bodyMin), reason: 'onSurfaceVariant');
      });

      test('$name: primary button text clears body contrast', () {
        expect(_contrast(scheme.onPrimary, scheme.primary), greaterThanOrEqualTo(bodyMin));
      });

      test('$name: semantic accents clear UI contrast', () {
        expect(_contrast(semantics.success, scheme.surface), greaterThanOrEqualTo(uiMin), reason: 'success');
        expect(_contrast(semantics.pending, scheme.surface), greaterThanOrEqualTo(uiMin), reason: 'pending');
        expect(_contrast(semantics.danger, scheme.surface), greaterThanOrEqualTo(uiMin), reason: 'danger');
        expect(_contrast(semantics.offline, scheme.surface), greaterThanOrEqualTo(uiMin), reason: 'offline');
        expect(_contrast(semantics.due, scheme.surface), greaterThanOrEqualTo(uiMin), reason: 'due');
      });
    }
  });
}

/// WCAG 2.1 relative luminance.
double _luminance(Color c) {
  double channel(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * channel(c.r) + 0.7152 * channel(c.g) + 0.0722 * channel(c.b);
}

/// WCAG contrast ratio, brighter over darker.
double _contrast(Color a, Color b) {
  final la = _luminance(a);
  final lb = _luminance(b);
  final hi = math.max(la, lb);
  final lo = math.min(la, lb);
  return (hi + 0.05) / (lo + 0.05);
}
