import 'package:coast_mfi/config/l10n/app_localizations.dart';
import 'package:coast_mfi/core/widgets/app_button.dart';
import 'package:coast_mfi/features/member_entry/presentation/widgets/member_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: const [Locale('en'), Locale('bn')],
    home: Scaffold(body: Center(child: child)),
  );
}

void main() {
  group('AppButton', () {
    testWidgets('renders primary button with label and icon', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        _wrap(
          AppButton.primary(
            label: 'Next',
            icon: const Icon(Icons.arrow_forward),
            onPressed: () => tapped = true,
          ),
        ),
      );

      expect(find.text('Next'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_forward), findsOneWidget);

      await tester.tap(find.byType(AppButton));
      expect(tapped, isTrue);
    });

    testWidgets('renders outlined button with label and icon', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        _wrap(
          AppButton.outlined(
            label: 'Back',
            icon: const Icon(Icons.arrow_back),
            onPressed: () => tapped = true,
          ),
        ),
      );

      expect(find.text('Back'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back), findsOneWidget);

      await tester.tap(find.byType(AppButton));
      expect(tapped, isTrue);
    });

    testWidgets('both primary and outlined buttons have identical shape',
        (tester) async {
      await tester.pumpWidget(
        _wrap(
          Row(
            children: [
              Expanded(
                child: AppButton.outlined(
                  label: 'Back',
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () {},
                ),
              ),
              Expanded(
                child: AppButton.primary(
                  label: 'Next',
                  icon: const Icon(Icons.arrow_forward),
                  onPressed: () {},
                ),
              ),
            ],
          ),
        ),
      );

      final outlinedFinder = find.byType(OutlinedButton);
      final filledFinder = find.byType(FilledButton);

      expect(outlinedFinder, findsOneWidget);
      expect(filledFinder, findsOneWidget);

      final outlinedButton = tester.widget<OutlinedButton>(outlinedFinder);
      final filledButton = tester.widget<FilledButton>(filledFinder);

      // Verify identical height
      expect(tester.getSize(outlinedFinder).height, 52.0);
      expect(tester.getSize(filledFinder).height, 52.0);

      // Verify identical shape and border radius (the shared AppRadius.md).
      final outlinedShape = outlinedButton.style?.shape?.resolve({}) as RoundedRectangleBorder?;
      final filledShape = filledButton.style?.shape?.resolve({}) as RoundedRectangleBorder?;

      expect(outlinedShape?.borderRadius, BorderRadius.circular(12.0));
      expect(filledShape?.borderRadius, BorderRadius.circular(12.0));
    });

    testWidgets('busy state shows progress indicator and disables press',
        (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        _wrap(
          AppButton.primary(
            label: 'Saving...',
            busy: true,
            onPressed: () => tapped = true,
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.tap(find.byType(AppButton));
      expect(tapped, isFalse);
    });
  });

  group('MemberNavBar', () {
    testWidgets('first step shows only forward button', (tester) async {
      await tester.pumpWidget(
        _wrap(
          MemberNavBar(
            onBack: () {},
            onNext: () {},
            onSubmit: () {},
            isFirst: true,
            isLast: false,
            busy: false,
          ),
        ),
      );

      expect(find.byIcon(Icons.arrow_back), findsNothing);
      expect(find.byIcon(Icons.arrow_forward), findsOneWidget);
      expect(find.byType(AppButton), findsOneWidget);
    });

    testWidgets('subsequent step shows both Back and Next buttons',
        (tester) async {
      var backed = false;
      var nexted = false;

      await tester.pumpWidget(
        _wrap(
          MemberNavBar(
            onBack: () => backed = true,
            onNext: () => nexted = true,
            onSubmit: () {},
            isFirst: false,
            isLast: false,
            busy: false,
          ),
        ),
      );

      expect(find.byIcon(Icons.arrow_back), findsOneWidget);
      expect(find.byIcon(Icons.arrow_forward), findsOneWidget);
      expect(find.byType(AppButton), findsNWidgets(2));

      // Verify identical length (width) and height
      final backSize = tester.getSize(find.byType(OutlinedButton));
      final nextSize = tester.getSize(find.byType(FilledButton));
      expect(backSize.width, nextSize.width);
      expect(backSize.height, nextSize.height);

      await tester.tap(find.byIcon(Icons.arrow_back));
      expect(backed, isTrue);

      await tester.tap(find.byIcon(Icons.arrow_forward));
      expect(nexted, isTrue);
    });

    testWidgets('last step shows Submit button with save icon',
        (tester) async {
      var submitted = false;

      await tester.pumpWidget(
        _wrap(
          MemberNavBar(
            onBack: () {},
            onNext: () {},
            onSubmit: () => submitted = true,
            isFirst: false,
            isLast: true,
            busy: false,
          ),
        ),
      );

      expect(find.byIcon(Icons.arrow_back), findsOneWidget);
      expect(find.byIcon(Icons.save_outlined), findsOneWidget);

      await tester.tap(find.byIcon(Icons.save_outlined));
      expect(submitted, isTrue);
    });
  });
}
