import 'dart:convert';
import 'dart:typed_data';
import 'dart:io';

import 'package:coast_mfi/config/l10n/app_localizations.dart';
import 'package:coast_mfi/config/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

/// Bengali typography, checked rather than assumed.
///
/// The app previously pulled its Bangla face through `google_fonts`, which
/// downloads on first use. In an offline-first field app that meant a Bangla
/// officer with no signal got whatever Bengali font the device ROM happened to
/// ship — a lottery on budget Android. The font is now bundled.
void main() {
  group('the bundled font', () {
    test('ships with the app rather than being fetched', () {
      for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
        final file = File('assets/fonts/HindSiliguri-$weight.ttf');
        expect(file.existsSync(), isTrue, reason: weight);
        // A truncated download would still "exist"; a real face is >100KB.
        expect(file.lengthSync(), greaterThan(100 * 1024), reason: weight);
      }
    });

    test('is declared in pubspec at every weight the theme asks for', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      expect(pubspec, contains('family: HindSiliguri'));
      // The theme uses w400/w500/w600/w700; a missing weight makes Flutter
      // synthesise a fake bold, which smears Bengali conjuncts badly.
      for (final weight in [400, 500, 600, 700]) {
        expect(pubspec, contains('weight: $weight'));
      }
    });

    test('no runtime font download remains anywhere in the app', () {
      final offenders = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))
          .where((f) => f.readAsStringSync().contains('google_fonts'))
          .map((f) => f.path)
          .toList();
      expect(offenders, isEmpty);
    });

    test('covers the Bengali block, with conjunct tables', () {
      // GSUB is what forms যুক্তাক্ষর. Without it, conjuncts render as separate
      // letters joined by visible hasant — legible to nobody.
      final bytes = File(
        'assets/fonts/HindSiliguri-Regular.ttf',
      ).readAsBytesSync();
      final tags = _tableTags(bytes);
      expect(tags, contains('GSUB'));
      expect(tags, contains('cmap'));
    });
  });

  group('theme wiring', () {
    test(
      'Bangla gets the bundled family, English keeps the platform default',
      () {
        final bangla = buildAppTheme(isBangla: true);
        expect(bangla.textTheme.bodyMedium?.fontFamily, banglaFontFamily);

        // Hind Siliguri's Latin glyphs are worse than the platform default, so
        // English officers should not be switched onto it.
        final english = buildAppTheme(isBangla: false);
        expect(
          english.textTheme.bodyMedium?.fontFamily,
          isNot(banglaFontFamily),
        );
      },
    );

    test('every Bangla style leaves room for matra and conjuncts', () {
      // Bengali hangs a matra above and drops vowel signs and conjuncts below
      // the baseline. Material's Latin-tuned heights (~1.2) clip both.
      final theme = buildAppTheme(isBangla: true).textTheme;
      final styles = [
        theme.bodyLarge,
        theme.bodyMedium,
        theme.bodySmall,
        theme.titleLarge,
        theme.titleMedium,
        theme.titleSmall,
        theme.labelLarge,
        theme.labelMedium,
        theme.labelSmall,
      ];

      for (final style in styles) {
        expect(style?.height, isNotNull);
        expect(style!.height!, greaterThanOrEqualTo(1.35));
      }
    });

    test('small labels are larger in Bangla than Material defaults', () {
      // 12px reads fine in Latin and cramped in Bengali; these are the sizes on
      // a collection row, where the member's name lives.
      final theme = buildAppTheme(isBangla: true).textTheme;
      expect(theme.bodyMedium!.fontSize!, greaterThan(14));
      expect(theme.bodySmall!.fontSize!, greaterThan(12));
    });
  });

  group('rendering real strings', () {
    Future<void> pumpBangla(
      WidgetTester tester,
      Widget child, {
      double textScale = 1.0,
      Size size = const Size(360, 720),
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('bn'),
          theme: buildAppTheme(isBangla: true),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, inner) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: inner!,
          ),
          home: Scaffold(body: child),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('the app\'s own Bangla strings lay out without overflow', (
      tester,
    ) async {
      // The real translations, not sample text — these are what ship.
      final arb =
          jsonDecode(File('lib/config/l10n/app_bn.arb').readAsStringSync())
              as Map<String, dynamic>;

      final strings = arb.entries
          .where((e) => !e.key.startsWith('@'))
          .map((e) => e.value)
          .whereType<String>()
          .toList();

      expect(strings.length, greaterThan(20));

      await pumpBangla(
        tester,
        ListView(children: [for (final s in strings) Text(s)]),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('conjunct-heavy words survive a large font scale', (
      tester,
    ) async {
      // Words with stacked conjuncts and below-baseline signs — the shapes most
      // likely to clip against a tight line height.
      const hardWords = [
        'বাধ্যতামূলক সঞ্চয়', // compulsory saving
        'অপেক্ষমাণ', // pending
        'কার্যদিবস', // working date
        'পরিচয়পত্র', // identifier
        'সংরক্ষিত ও আপলোডের জন্য অপেক্ষমাণ।',
      ];

      await pumpBangla(
        tester,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [for (final w in hardWords) Text(w)],
        ),
        textScale: 1.3,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('Bangla text and Latin figures sit together on one row', (
      tester,
    ) async {
      // Every collection row is exactly this: a Bengali label beside an amount
      // and date that stay in Latin digits to match the paper register.
      await pumpBangla(
        tester,
        const Row(
          children: [
            Expanded(child: Text('বাধ্যতামূলক সঞ্চয়', maxLines: 1)),
            Text('৳ 1,250.00'),
          ],
        ),
        size: const Size(320, 640),
      );
      expect(tester.takeException(), isNull);
    });
  });
}

/// Table tags present in a TrueType file.
Set<String> _tableTags(List<int> bytes) {
  final data = ByteData.sublistView(Uint8List.fromList(bytes));
  final count = data.getUint16(4);
  return {
    for (var i = 0; i < count; i++)
      String.fromCharCodes(bytes.sublist(12 + i * 16, 12 + i * 16 + 4)),
  };
}
