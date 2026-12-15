import 'package:coast_mfi/config/l10n/app_localizations.dart';
import 'package:coast_mfi/features/member_entry/domain/entities/member_vocabularies.dart';
import 'package:coast_mfi/features/member_entry/presentation/widgets/member_step_tabs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tests the real [MemberStepTabs], not a copy of it.
///
/// This file replaces `step_header_test.dart`, which rebuilt the step header
/// inline and imported none of it. It kept passing after the header it claimed
/// to guard was deleted, and its own comment promised it would fail if a fifth
/// step were added — it did not notice the fifth step. A mirrored layout test is
/// only defensible when the real widget cannot be pumped; this one is a plain
/// `StatelessWidget` with no DI, database or session, so it can be.
void main() {
  /// The five names, in the order the enum declares them.
  const labels = {
    MemberStep.member: 'Member',
    MemberStep.contact: 'Contact and ID',
    MemberStep.address: 'Address',
    MemberStep.images: 'Photos',
    MemberStep.other: 'Other details',
  };

  Future<void> pump(
    WidgetTester tester, {
    MemberStep current = MemberStep.member,
    Set<MemberStep> flagged = const {},
    bool enabled = true,
    Locale locale = const Locale('en'),
    TextScaler textScaler = TextScaler.noScaling,
    ValueChanged<MemberStep>? onSelect,
  }) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        // The Cupertino delegate is included so a bn locale does not trip
        // Flutter's "locale not supported by all delegates" warning, which
        // would surface through takeException() and look like a layout fault.
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: MediaQuery(
            data: MediaQueryData(textScaler: textScaler),
            child: MemberStepTabs(
              current: current,
              flagged: flagged,
              enabled: enabled,
              onSelect: onSelect ?? (_) {},
            ),
          ),
        ),
      ),
    );
  }

  group('the step bar', () {
    testWidgets('draws one control per step, and there are five', (
      tester,
    ) async {
      await pump(tester);

      // The old test claimed it would catch a sixth step. This one cannot be
      // fooled: the count comes from the enum the bar iterates.
      expect(MemberStep.values, hasLength(5));
      for (final step in MemberStep.values) {
        expect(
          find.bySemanticsLabel(labels[step]!),
          findsOneWidget,
          reason: 'no control for ${step.name}',
        );
      }
    });

    testWidgets('every step is reachable by tapping it, not just Next', (
      tester,
    ) async {
      // The reason the bar exists: an officer who spots a gap on step 1 must be
      // able to jump to step 4 and back, not walk the form twice. A step that
      // can only be reached sequentially is the behaviour this replaced.
      final selected = <MemberStep>[];
      await pump(
        tester,
        current: MemberStep.member,
        onSelect: selected.add,
      );

      for (final step in MemberStep.values.where(
        (s) => s != MemberStep.member,
      )) {
        await tester.tap(find.bySemanticsLabel(labels[step]!));
        await tester.pump();
      }

      expect(
        selected,
        containsAll(
          MemberStep.values.where((s) => s != MemberStep.member),
        ),
        reason: 'a step could not be reached by tapping its own icon',
      );
    });

    testWidgets('shows no visible step text, only icons', (tester) async {
      // "Others" and "Additional information" were removed: they name the
      // absence of a subject, and a Bangla officer had to translate on the
      // spot. The names live on as screen-reader labels instead.
      await pump(tester);

      for (final label in labels.values) {
        expect(
          find.text(label),
          findsNothing,
          reason: '"$label" is drawn as chrome, not just announced',
        );
      }
      // Five icons, and a bar of five segments under them.
      expect(find.byType(Icon), findsNWidgets(5));
    });

    testWidgets('says out loud which steps are holding a violation', (
      tester,
    ) async {
      // The marker is a red dot. Colour alone is not a notification, so the
      // hint is what makes this reachable without looking at the screen.
      //
      // Matched on the hint text rather than the label: the label is present
      // whether or not the flag is, so matching the label would pass with the
      // announcement deleted.
      final handle = tester.ensureSemantics();
      await pump(
        tester,
        current: MemberStep.contact,
        flagged: const {MemberStep.address, MemberStep.other},
      );

      for (final step in [MemberStep.address, MemberStep.other]) {
        final node = tester.getSemantics(
          find.bySemanticsLabel(labels[step]!),
        );
        expect(
          node.hint,
          isNotNull,
          reason: '${step.name} is flagged but nothing says so out loud',
        );
        expect(
          node.hint,
          'There is something to fix on this step',
        );
      }

      // A step with nothing wrong must not be announced as one. Flutter reports
      // an unset hint as an empty string rather than null, so this compares
      // against the message itself instead of testing for null.
      expect(
        tester
            .getSemantics(find.bySemanticsLabel(labels[MemberStep.contact]!))
            .hint,
        isNot('There is something to fix on this step'),
        reason: 'an unflagged step should not claim something needs fixing',
      );
      handle.dispose();
    });

    testWidgets('cannot navigate away while a save is in flight', (
      tester,
    ) async {
      final selected = <MemberStep>[];
      await pump(
        tester,
        current: MemberStep.member,
        enabled: false,
        onSelect: selected.add,
      );

      await tester.tap(find.bySemanticsLabel(labels[MemberStep.other]!));
      await tester.pump();

      expect(selected, isEmpty);
    });
  });

  group('layout in the field', () {
    // The bar is five icons plus a bar of segments in whatever width the phone
    // has. Two things break it that a simulator does not: Android users run
    // 1.15-1.3x font scale, and Bangla strings are longer than the English.
    for (final scale in [1.0, 1.15, 1.3]) {
      for (final locale in ['en', 'bn']) {
        testWidgets(
          'five steps fit at ${scale}x text scale in $locale',
          (tester) async {
            await pump(
              tester,
              current: MemberStep.other,
              locale: Locale(locale),
              textScaler: TextScaler.linear(scale),
            );

            expect(tester.takeException(), isNull);
          },
        );
      }
    }

    testWidgets('fits the narrowest phone still in service', (tester) async {
      // A 360dp-wide screen at 3x is 1080 physical px, but the bar has to
      // survive a 320dp device too; that is 40px per icon at the narrowest.
      tester.view.physicalSize = const Size(960, 1600);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(
            body: MemberStepTabs(current: MemberStep.images, onSelect: _ignore),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
    });
  });
}

void _ignore(MemberStep _) {}
