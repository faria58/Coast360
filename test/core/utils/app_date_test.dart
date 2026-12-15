import 'dart:isolate';

import 'package:coast_mfi/core/utils/app_date.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

void main() {
  setUpAll(initializeDateFormatting);

  // The example carried through the API collection and the proposal.
  final theThirdOfAugust = DateTime(2026, 8, 3);

  test('formats without initializeDateFormatting having run', () {
    // AppDate pins itself to en_US, the one locale intl bundles by default, so
    // it cannot throw LocaleDataException. Any other tag makes formatting
    // depend on startup ordering — and this code sits between a field officer
    // and saving a collection, so it must never be able to fail.
    //
    // Verified in a fresh isolate because setUpAll above initialises the data
    // for every other test in this file.
    expect(
      Isolate.run(() {
        return '${AppDate.display(DateTime(2026, 8, 3))}'
            '|${AppDate.request(DateTime(2026, 8, 3))}';
      }),
      completion('03 Aug 2026|2026-08-03T00:00:00'),
    );
  });

  group('formats', () {
    test('display renders dd MMM yyyy', () {
      expect(AppDate.display(theThirdOfAugust), '03 Aug 2026');
    });

    test('request renders ISO 8601, as the server binds it', () {
      expect(AppDate.request(theThirdOfAugust), '2026-08-03T00:00:00');
    });

    test('display zero-pads single-digit days', () {
      expect(AppDate.display(DateTime(2026, 6, 1)), '01 Jun 2026');
    });

    test('member renders yyyy-MM-dd for the member API', () {
      expect(AppDate.member(DateTime(2026, 6, 10)), '2026-06-10');
    });

    test('tryParseMember reads yyyy-MM-dd and legacy dd-MMM-yyyy shapes', () {
      expect(AppDate.tryParseMember('2026-06-10'), DateTime(2026, 6, 10));
      expect(AppDate.tryParseMember('10-Jun-2026'), DateTime(2026, 6, 10));
      expect(AppDate.tryParseMember('01-Jan-2026'), DateTime(2026, 1, 1));
      // A missing value or any other shape is not a transaction date.
      expect(AppDate.tryParseMember(null), isNull);
      expect(AppDate.tryParseMember(''), isNull);
      expect(AppDate.tryParseMember('not a date'), isNull);
      expect(AppDate.tryParseMember('2026-06-10T00:00:00'), isNull);
    });

    test('tryParseAny handles multiple date formats from backend', () {
      expect(AppDate.tryParseAny('2026-06-10T00:00:00'), DateTime(2026, 6, 10));
      expect(AppDate.tryParseAny('2026-06-10'), DateTime(2026, 6, 10));
      expect(AppDate.tryParseAny('10-Jun-2026'), DateTime(2026, 6, 10));
      expect(AppDate.tryParseAny('06/10/2026'), DateTime(2026, 6, 10));
      expect(AppDate.tryParseAny('10 Jun 2026'), DateTime(2026, 6, 10));
      expect(AppDate.tryParseAny(null), isNull);
      expect(AppDate.tryParseAny(''), isNull);
      expect(AppDate.tryParseAny('invalid'), isNull);
    });

    test('displayDateTime adds the time of day', () {
      // "Last synced 08 Sep 2026" cannot distinguish a register pulled this
      // morning from one pulled at midnight; only one is safe to work from.
      expect(
        AppDate.displayDateTime(DateTime(2026, 9, 8, 14, 30)),
        '08 Sep 2026, 2:30 PM',
      );
    });

    test('displayDateTime handles midnight and noon unambiguously', () {
      expect(
        AppDate.displayDateTime(DateTime(2026, 9, 8, 0, 5)),
        '08 Sep 2026, 12:05 AM',
      );
      expect(
        AppDate.displayDateTime(DateTime(2026, 9, 8, 12, 0)),
        '08 Sep 2026, 12:00 PM',
      );
    });
  });

  group('locale independence', () {
    // The app ships English + Bangla. If these formatters ever pick up the
    // ambient locale, request() puts Bangla digits on the wire and display()
    // stops matching the vendor's web system. Both must be immune.
    for (final locale in ['en', 'bn', 'bn_BD']) {
      test('is unaffected by a $locale default locale', () {
        final previous = Intl.defaultLocale;
        Intl.defaultLocale = locale;
        addTearDown(() => Intl.defaultLocale = previous);

        expect(AppDate.display(theThirdOfAugust), '03 Aug 2026');
        expect(AppDate.request(theThirdOfAugust), '2026-08-03T00:00:00');
        // Bangla would otherwise render both the digits and AM/PM in Bangla.
        expect(
          AppDate.displayDateTime(DateTime(2026, 9, 8, 14, 30)),
          '08 Sep 2026, 2:30 PM',
        );
      });
    }
  });

  group('parseApi', () {
    test('reads the ISO 8601 shape the export returns', () {
      expect(AppDate.parseApi('2026-06-10T00:00:00'), DateTime(2026, 6, 10));
    });

    test('tryParseApi tolerates null and junk', () {
      expect(AppDate.tryParseApi(null), isNull);
      expect(AppDate.tryParseApi(''), isNull);
      expect(AppDate.tryParseApi('not a date'), isNull);
    });
  });

  group('round trip', () {
    test('storage preserves the calendar day across the UTC hop', () {
      // A working date late in the day is where a naive UTC conversion would
      // slide the collection onto the wrong day.
      final lateEvening = DateTime(2026, 8, 3, 23, 30);
      final restored = AppDate.fromStorage(AppDate.toStorage(lateEvening));

      expect(AppDate.display(restored), '03 Aug 2026');
      expect(AppDate.request(restored), '2026-08-03T00:00:00');
    });

    test('dateOnly strips time so same-day collections compare equal', () {
      final morning = AppDate.dateOnly(DateTime(2026, 8, 3, 9));
      final evening = AppDate.dateOnly(DateTime(2026, 8, 3, 21));

      expect(morning, evening);
      expect(AppDate.isSameDay(morning, evening), isTrue);
    });
  });
}
