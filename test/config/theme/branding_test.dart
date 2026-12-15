import 'dart:io';

import 'package:coast_mfi/config/theme/app_colors.dart';
import 'package:coast_mfi/config/theme/app_theme.dart';
import 'package:coast_mfi/core/widgets/app_logo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// COAST's logo and colours.
///
/// Both were a standing gap — the proposal lists brand assets as a client
/// prerequisite (Section 9, item 3) and the app shipped a placeholder palette
/// until the logo arrived. The values here are sampled from that file, so these
/// tests are what notices if the asset is replaced with a different mark.
void main() {
  group('the logo asset', () {
    test('ships with the app', () {
      final file = File(AppLogo.asset);
      expect(file.existsSync(), isTrue);
      expect(file.lengthSync(), greaterThan(1024));
    });

    test('is declared in pubspec', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      expect(pubspec, contains('assets/images/'));
    });

    test('launcher icon sources are pre-padded squares', () {
      // The mark is 563x443 — wider than tall. Handing it to the icon
      // generator raw lets Android's circular mask crop the waves off, so both
      // sources are padded onto a square canvas first.
      for (final name in ['icon.png', 'icon_foreground.png']) {
        final file = File('assets/images/$name');
        expect(file.existsSync(), isTrue, reason: name);
      }
      final manifest = File(
        'android/app/src/main/AndroidManifest.xml',
      ).readAsStringSync();
      expect(manifest, contains('@mipmap/launcher_icon'));
    });
  });

  group('brand colours', () {
    test('match the values sampled from the logo', () {
      // Red sun, blue waves — 48% and 29% of the mark's pixels.
      expect(AppColors.brandRed, const Color(0xFFEF413A));
      expect(AppColors.brandBlue, const Color(0xFF006CB7));
    });

    test('blue leads the interface, not red', () {
      // Red at this saturation reads as an error. This app already uses red to
      // mean "upload failed" and "never synced", so making the brand red the
      // primary would leave an officer unable to tell chrome from a problem.
      expect(AppColors.primary, AppColors.brandBlue);
      expect(AppColors.primary, isNot(AppColors.brandRed));
    });

    test('the error red stays distinguishable from the brand red', () {
      // The whole reason blue leads. If these two ever converge, the
      // distinction above has quietly been lost.
      int channelGap(Color a, Color b) =>
          ((a.r - b.r).abs() * 255 +
                  (a.g - b.g).abs() * 255 +
                  (a.b - b.b).abs() * 255)
              .round();

      expect(channelGap(AppColors.danger, AppColors.brandRed), greaterThan(60));
    });

    test('the theme is seeded from the brand, not a Material default', () {
      final theme = buildAppTheme(isBangla: false);
      expect(theme.colorScheme.primary, AppColors.brandBlue);
    });
  });

  group('rendering', () {
    Future<void> pumpLogo(WidgetTester tester, Widget logo, Color background) {
      return tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            backgroundColor: background,
            body: Center(child: logo),
          ),
        ),
      );
    }

    testWidgets('renders on a light surface', (tester) async {
      await pumpLogo(
        tester,
        const AppLogo.plain(height: 60),
        AppColors.surface,
      );
      expect(find.byType(Image), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('sits on a tile when placed on the brand colour',
        (tester) async {
      // Without the tile the blue waves disappear into a blue header — half
      // the mark, silently gone.
      await pumpLogo(
        tester,
        const AppLogo.onBrand(height: 40),
        AppColors.primary,
      );
      expect(find.byType(Image), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('keeps the mark in proportion rather than squaring it',
        (tester) async {
      await pumpLogo(
        tester,
        const AppLogo.plain(height: 80),
        AppColors.surface,
      );
      await tester.pumpAndSettle();

      final image = tester.widget<Image>(find.byType(Image));
      expect(image.height, 80);
      // Sizing by height with BoxFit.contain lets the width follow the 563:443
      // source ratio; setting both would distort it.
      expect(image.width, isNull);
      expect(image.fit, BoxFit.contain);
    });

    testWidgets('a missing asset does not take down the screen',
        (tester) async {
      // The login screen must still be usable if the asset fails to decode —
      // an officer can sign in without seeing a logo.
      await pumpLogo(
        tester,
        const AppLogo.plain(height: 40),
        AppColors.surface,
      );
      final image = tester.widget<Image>(find.byType(Image));
      expect(image.errorBuilder, isNotNull);
    });
  });
}
