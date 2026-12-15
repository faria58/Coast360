import 'package:coast_mfi/config/l10n/app_localizations.dart';
import 'package:coast_mfi/core/utils/data_freshness.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// The device holds a snapshot while the server keeps moving — a member pays at
/// the branch counter, a loan is rescheduled, another officer collects. None of
/// that reaches this device until the next sync, and collecting against an old
/// figure means taking the wrong amount of cash.
///
/// The app cannot detect those changes, so it reports how old its data is and
/// lets the officer judge.
void main() {
  final now = DateTime(2026, 9, 8, 14, 0);

  DataFreshness at(Duration age) =>
      DataFreshness.of(now.subtract(age), now: now);

  group('classification', () {
    test('never downloaded', () {
      expect(DataFreshness.of(null, now: now), DataFreshness.none);
    });

    test('a sync this morning is fresh', () {
      expect(at(const Duration(hours: 2)), DataFreshness.fresh);
      expect(at(const Duration(minutes: 5)), DataFreshness.fresh);
    });

    test('half a working day old is ageing', () {
      // Postings happen through the day, so by this point the device may
      // already disagree with the branch ledger.
      expect(at(const Duration(hours: 6)), DataFreshness.ageing);
      expect(at(const Duration(hours: 12)), DataFreshness.ageing);
    });

    test('yesterday or older is stale', () {
      expect(at(const Duration(hours: 18)), DataFreshness.stale);
      expect(at(const Duration(days: 3)), DataFreshness.stale);
    });

    test('only a fresh snapshot passes without comment', () {
      expect(at(const Duration(hours: 1)).needsAttention, isFalse);
      expect(at(const Duration(hours: 7)).needsAttention, isTrue);
      expect(at(const Duration(days: 2)).needsAttention, isTrue);
      expect(DataFreshness.of(null, now: now).needsAttention, isTrue);
    });
  });

  group('age wording', () {
    // Exercised through the real English localisations — the wording is read by
    // an officer, and a Bangla officer gets the bn plural forms of the same
    // keys rather than English leaking through.
    late AppLocalizations en;
    setUpAll(() async {
      en = await AppLocalizations.delegate.load(const Locale('en'));
    });

    String describe(Duration age) =>
        DataFreshness.describeAge(now.subtract(age), l10n: en, now: now);

    test('reads as elapsed time, not as a timestamp', () {
      // "9 hours ago" prompts a decision; "08 Sep 2026, 5:00 AM" makes the
      // officer do the subtraction themselves.
      expect(describe(const Duration(seconds: 20)), 'just now');
      expect(describe(const Duration(minutes: 1)), '1 minute ago');
      expect(describe(const Duration(minutes: 45)), '45 minutes ago');
      expect(describe(const Duration(hours: 1)), '1 hour ago');
      expect(describe(const Duration(hours: 9)), '9 hours ago');
      expect(describe(const Duration(days: 1)), '1 day ago');
      expect(describe(const Duration(days: 4)), '4 days ago');
    });

    test('singular and plural are both handled', () {
      expect(describe(const Duration(minutes: 1)), contains('1 minute '));
      expect(describe(const Duration(minutes: 2)), contains('2 minutes '));
      expect(describe(const Duration(hours: 1)), contains('1 hour '));
      expect(describe(const Duration(hours: 2)), contains('2 hours '));
    });

    test('Bangla gets its own wording, not English', () async {
      final bn = await AppLocalizations.delegate.load(const Locale('bn'));
      final phrase = DataFreshness.describeAge(
        now.subtract(const Duration(hours: 9)),
        l10n: bn,
        now: now,
      );
      expect(phrase, isNot(contains('ago')));
      expect(phrase, contains('ঘণ্টা'));
    });
  });

  test('boundaries fall on the documented thresholds', () {
    // Just inside each boundary stays in the gentler state, so the wording does
    // not flip back and forth for an officer watching the screen.
    expect(
      at(DataFreshness.ageingAfter - const Duration(minutes: 1)),
      DataFreshness.fresh,
    );
    expect(at(DataFreshness.ageingAfter), DataFreshness.ageing);
    expect(
      at(DataFreshness.staleAfter - const Duration(minutes: 1)),
      DataFreshness.ageing,
    );
    expect(at(DataFreshness.staleAfter), DataFreshness.stale);
  });
}
