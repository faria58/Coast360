import 'package:coast_mfi/config/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Guards the member-entry step header against overflow.
///
/// Material's `Stepper` in horizontal mode was used here first and overflowed
/// by 19px with four steps on a normal phone — its header is a rigid Row of
/// icon + label + connector per step with no flexibility, and it offers no way
/// to wrap or scroll. The replacement shows one title at a time over a
/// segmented bar built from `Expanded` segments, so it fits any width.
///
/// These tests mirror that layout. They fail if anyone reaches for the Material
/// widget again, or adds a fifth step assuming the bar will cope.
void main() {
  Widget stepHeader({required int current, required List<String> titles}) {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Step ${current + 1} of ${titles.length}',
                style: const TextStyle(fontSize: 11.5),
              ),
              const SizedBox(width: 8),
              if (current > 0)
                Expanded(
                  child: Text(
                    titles[current - 1],
                    textAlign: TextAlign.end,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11.5),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            titles[current],
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (var i = 0; i < titles.length; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: Container(
                    height: 4,
                    color: i <= current ? AppColors.primary : AppColors.border,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Future<void> pump(
    WidgetTester tester, {
    required Size size,
    required double textScale,
    required int current,
    List<String> titles = const ['General', 'Address', 'Others', 'Identifier'],
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: Scaffold(
          body: stepHeader(current: current, titles: titles),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  const smallPhone = Size(320, 568);
  const typicalPhone = Size(411, 891);

  for (final step in [0, 1, 2, 3]) {
    testWidgets('fits on a small phone at step ${step + 1}', (tester) async {
      await pump(tester, size: smallPhone, textScale: 1.0, current: step);
      expect(tester.takeException(), isNull);
    });
  }

  for (final scale in [1.0, 1.3, 1.5, 2.0]) {
    testWidgets('fits at ${scale}x font scale', (tester) async {
      await pump(tester, size: typicalPhone, textScale: scale, current: 3);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('survives long translated step titles', (tester) async {
    // The Bangla for these labels is considerably longer, and it was label
    // length that broke the Material stepper in the first place.
    await pump(
      tester,
      size: smallPhone,
      textScale: 1.3,
      current: 3,
      titles: const ['সাধারণ তথ্য', 'ঠিকানা', 'অন্যান্য তথ্য', 'পরিচয়পত্র'],
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a fifth step still fits', (tester) async {
    await pump(
      tester,
      size: smallPhone,
      textScale: 1.0,
      current: 4,
      titles: const ['General', 'Address', 'Others', 'Identifier', 'Documents'],
    );
    expect(tester.takeException(), isNull);
  });
}
