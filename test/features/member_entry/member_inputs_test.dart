import 'package:coast_mfi/config/l10n/app_localizations.dart';
import 'package:coast_mfi/config/theme/app_color_scheme.dart';
import 'package:coast_mfi/config/theme/app_colors.dart';
import 'package:coast_mfi/config/theme/app_theme.dart';
import 'package:coast_mfi/features/member_entry/presentation/widgets/member_field.dart';
import 'package:coast_mfi/features/member_entry/presentation/widgets/member_inputs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tests the input widgets rather than mirroring them.
///
/// These exist because of a real bug: [MemberMoneyInput] is a thin wrapper over
/// [MemberTextInput], and when it was first written it did not pass `onChanged`
/// through. Every fee on the last step rendered, accepted keystrokes, and then
/// vanished before the payload was built — the officer saw a figure that was
/// never sent. Nothing failed, the build was clean, and no test noticed.
///
/// A wrapper that silently drops a callback is invisible from the outside, so
/// the forwarding is asserted here for every wrapper.
void main() {
  Future<void> pump(WidgetTester tester, Widget child) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAppTheme(isBangla: false),
        home: Scaffold(body: child),
      ),
    );
  }

  group('wrappers forward what they are given', () {
    testWidgets('MemberTextInput reports every keystroke', (tester) async {
      final typed = <String>[];
      final controller = TextEditingController();

      await pump(
        tester,
        MemberTextInput(
          label: 'Name',
          controller: controller,
          onChanged: typed.add,
        ),
      );

      await tester.enterText(find.byType(TextField), 'Rahima');
      await tester.pump();

      expect(typed, ['Rahima']);
      controller.dispose();
    });

    testWidgets('MemberMoneyInput reports the amount, not the raw key', (
      tester,
    ) async {
      final typed = <String>[];
      final controller = TextEditingController();

      await pump(
        tester,
        MemberMoneyInput(
          label: 'Admission fee',
          controller: controller,
          onChanged: typed.add,
        ),
      );

      await tester.enterText(find.byType(TextField), '1500');
      await tester.pump();

      // This is the assertion the bug would have failed: with the callback
      // dropped, `typed` stayed empty while the field looked perfectly filled.
      expect(typed, ['1500']);
      expect(controller.text, '1500');
      controller.dispose();
    });

    testWidgets('MemberMoneyInput only accepts money-shaped input', (
      tester,
    ) async {
      final controller = TextEditingController();

      await pump(
        tester,
        MemberMoneyInput(
          label: 'Admission fee',
          controller: controller,
          onChanged: (_) {},
        ),
      );

      // Letters cannot reach the form even if the keyboard offers them, so the
      // amount that is validated is the amount that is shown.
      await tester.enterText(find.byType(TextField), '15ab00');
      await tester.pump();

      expect(controller.text, isNot(contains('a')));
      expect(controller.text, isNot(contains('b')));
      controller.dispose();
    });
  });

  group('required fields are marked for the validator, not just the eye', () {
    testWidgets('a required field refuses to submit empty', (tester) async {
      final formKey = GlobalKey<FormState>();
      final controller = TextEditingController();

      await pump(
        tester,
        Form(
          key: formKey,
          child: MemberTextInput(
            label: 'Name',
            controller: controller,
            required: true,
          ),
        ),
      );

      expect(formKey.currentState!.validate(), isFalse);
      controller.dispose();
    });

    testWidgets('whitespace does not satisfy a required field', (
      tester,
    ) async {
      // An officer who taps the field and types a space has entered nothing,
      // and the old `_buildMemberPayload` treated " " as a value.
      final formKey = GlobalKey<FormState>();
      final controller = TextEditingController();

      await pump(
        tester,
        Form(
          key: formKey,
          child: MemberTextInput(
            label: 'Name',
            controller: controller,
            required: true,
          ),
        ),
      );

      controller.text = '   ';
      expect(formKey.currentState!.validate(), isFalse);
      controller.dispose();
    });

    testWidgets('an optional field submits empty', (tester) async {
      final formKey = GlobalKey<FormState>();
      final controller = TextEditingController();

      await pump(
        tester,
        Form(
          key: formKey,
          child: MemberTextInput(label: 'TIN', controller: controller),
        ),
      );

      expect(formKey.currentState!.validate(), isTrue);
      controller.dispose();
    });
  });

  group('locked and read-only styling', () {
    testWidgets(
      'locked MemberDateInput has no lock icon and has distinct fill color',
      (tester) async {
        final controller = TextEditingController(text: '01-Jan-2026');
        await pump(
          tester,
          MemberDateInput(
            label: 'Admission date',
            controller: controller,
            onTap: () {},
            locked: true,
          ),
        );

        expect(find.byIcon(Icons.lock_outline), findsNothing);
        expect(find.byIcon(Icons.lock), findsNothing);

        final textField = tester.widget<TextField>(find.byType(TextField));
        expect(
          textField.decoration?.fillColor,
          AppColorScheme.light().surfaceContainer,
        );
        controller.dispose();
      },
    );

    testWidgets(
      'read-only MemberTextInput has distinct fill color',
      (tester) async {
        final controller = TextEditingController(text: '28');
        await pump(
          tester,
          MemberTextInput(
            label: 'Age',
            controller: controller,
            readOnly: true,
          ),
        );

        final textField = tester.widget<TextField>(find.byType(TextField));
        expect(
          textField.decoration?.fillColor,
          AppColorScheme.light().surfaceContainer,
        );
        controller.dispose();
      },
    );

    testWidgets(
      'required MemberFieldLabel shows red asterisk',
      (tester) async {
        await pump(
          tester,
          const MemberFieldLabel(
            label: 'Name',
            required: true,
            child: SizedBox(),
          ),
        );

        final richText = tester.widget<RichText>(find.byType(RichText));
        expect(richText.text.toPlainText(), 'Name *');

        final spans = <TextSpan>[];
        richText.text.visitChildren((span) {
          if (span is TextSpan) spans.add(span);
          return true;
        });

        final asteriskSpan = spans.firstWhere((s) => s.text == ' *');
        expect(asteriskSpan.style?.color, AppColors.danger);
      },
    );
  });
}
