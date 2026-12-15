import 'package:coast_mfi/core/utils/bengali_transliterator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BengaliTransliterator.toEnglish', () {
    test('romanises Bangla NID parent names into title-case English', () {
      expect(
        BengaliTransliterator.toEnglish('আব্দুল করিম'),
        'Abdul Karim',
      );
      expect(
        BengaliTransliterator.toEnglish('সাহেরা খাতুন'),
        'Sahera Khatun',
      );
      expect(BengaliTransliterator.toEnglish('মোহাম্মদ'), 'Mohammad');
    });

    test('maps Bengali name titles to their English forms', () {
      expect(
        BengaliTransliterator.toEnglish('মৃত আব্দুল করিম'),
        'Late Abdul Karim',
      );
      expect(
        BengaliTransliterator.toEnglish('মোছা সাহেরা খাতুন'),
        'Mst. Sahera Khatun',
      );
      expect(
        BengaliTransliterator.toEnglish('মোছা. সাহেরা'),
        'Mst. Sahera',
      );
    });

    test('reads every Mst. spelling, including glued and punctuated forms', () {
      const spellings = [
        'মোছা.',
        'মোছা:',
        'মোসাম্মৎ',
        'মোসাম্মত',
        'মুসম্মৎ',
        'মোছাম্মৎ',
        'মোছাম্মত',
      ];
      for (final spelling in spellings) {
        expect(
          BengaliTransliterator.toEnglish('$spelling আলী'),
          'Mst. Ali',
          reason: spelling,
        );
        expect(
          BengaliTransliterator.toEnglish('$spelling.খাতুন'),
          'Mst. Khatun',
          reason: spelling,
        );
      }
    });

    test('reads মো: as MD.', () {
      expect(
        BengaliTransliterator.toEnglish('মো: আব্দুল করিম'),
        'MD. Abdul Karim',
      );
      expect(BengaliTransliterator.toEnglish('মো:আলী'), 'MD. Ali');
    });

    test('uses conventional spellings for common Bangla names', () {
      expect(
        BengaliTransliterator.toEnglish('মোহাম্মদ ইসলাম চৌধুরী'),
        'Mohammad Islam Chowdhury',
      );
      expect(
        BengaliTransliterator.toEnglish('মোহম্মদ চৌধুরি'),
        'Mohammad Chowdhury',
      );
      expect(BengaliTransliterator.toEnglish('মুহাম্মদ'), 'Muhammad');
    });

    test('romanises ফ as f', () {
      expect(BengaliTransliterator.toEnglish('ফাতেমা'), 'Fatema');
      expect(BengaliTransliterator.toEnglish('ফারুক'), 'Faruk');
      expect(BengaliTransliterator.transliterate('ফ'), 'f');
    });

    test('leaves Latin OCR text untouched', () {
      expect(
        BengaliTransliterator.toEnglish('MD ABDUR RAHIM'),
        'MD ABDUR RAHIM',
      );
      expect(BengaliTransliterator.toEnglish('Sahera Khatun'), 'Sahera Khatun');
      expect(BengaliTransliterator.toEnglish('  RAHIMA   BEGUM  '), 'RAHIMA BEGUM');
    });

    test('handles null and blank values', () {
      expect(BengaliTransliterator.toEnglish(null), isNull);
      expect(BengaliTransliterator.toEnglish('   '), isNull);
    });

    test('transliterates conjuncts and vowel signs in logical order', () {
      expect(BengaliTransliterator.transliterate('করিম'), 'karim');
      expect(BengaliTransliterator.transliterate('রহিমা'), 'rahima');
      expect(BengaliTransliterator.transliterate('বাবা'), 'baba');
      expect(BengaliTransliterator.transliterate('মা'), 'ma');
    });
  });
}
