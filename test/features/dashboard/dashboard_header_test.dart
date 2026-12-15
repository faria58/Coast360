import 'package:coast_mfi/config/l10n/app_localizations.dart';
import 'package:coast_mfi/config/theme/app_colors.dart';
import 'package:coast_mfi/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:coast_mfi/core/utils/app_date.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

/// Guards the dashboard header against layout overflow.
///
/// The header has a fixed height and contains text, which is the classic recipe
/// for a RenderFlex overflow — and it already produced one at the default font
/// size. Two things make it worse in the field than in a simulator: Android
/// users routinely run a 1.15–1.3x font scale, and the Bangla label for
/// "Working date" is longer than the English.
///
/// This reproduces the header's layout rather than pumping the whole screen,
/// which would need the full DI graph, a database and a signed-in session.
void main() {
  /// Mirrors `_GreetingHeader`: a fixed-height box, bottom-aligned content that
  /// sizes to itself, and text that ellipsises rather than pushing.
  Widget header({required String officeName, required String greeting}) {
    return Builder(
      builder: (context) {
        return SizedBox(
          height: dashboardHeaderHeight(context),
          width: double.infinity,
          // SafeArea and the 48px top inset are part of the real layout and
          // were missing from the first version of this test — which is exactly
          // why it passed while the device overflowed. The status bar eats into
          // the same fixed height the text has to fit inside.
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 48, 20, 16),
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      greeting,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      officeName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12.5),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.pending,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.event_outlined, size: 16),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              '${AppLocalizations.of(context).workingDate}: '
                              '${AppDate.display(DateTime(2026, 8, 3))}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.edit_outlined, size: 13),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> pump(
    WidgetTester tester, {
    required double textScale,
    required Locale locale,
    required Size size,
    String officeName = '204420 - Sonarpara',
    double statusBar = 30,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    // A real handset's status bar. Without this SafeArea consumes nothing and
    // the header gets ~30px more room than it ever has on a device.
    tester.view.padding = FakeViewPadding(top: statusBar);
    tester.view.viewPadding = FakeViewPadding(top: statusBar);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        // Cupertino delegate included so a bn locale does not trip Flutter's
        // "locale not supported by all delegates" warning, which would surface
        // through takeException() and masquerade as a layout failure.
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: Scaffold(
          body: header(officeName: officeName, greeting: 'Hello, Omer'),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  // 320x568 is a small cheap Android handset — the hardest case.
  const smallPhone = Size(320, 568);
  const typicalPhone = Size(411, 891);

  for (final scale in [1.0, 1.15, 1.3, 1.5, 2.0]) {
    testWidgets('does not overflow at ${scale}x font scale in English', (
      tester,
    ) async {
      await pump(
        tester,
        textScale: scale,
        locale: const Locale('en'),
        size: typicalPhone,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('does not overflow at ${scale}x font scale in Bangla', (
      tester,
    ) async {
      // The Bangla label is longer than the English, so it fails first.
      await pump(
        tester,
        textScale: scale,
        locale: const Locale('bn'),
        size: typicalPhone,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('survives a small screen with a long office name', (
    tester,
  ) async {
    await pump(
      tester,
      textScale: 1.3,
      locale: const Locale('bn'),
      size: smallPhone,
      officeName: '204420 - Sonarpara Branch Office, Cox\'s Bazar District',
    );
    expect(tester.takeException(), isNull);
  });
}
