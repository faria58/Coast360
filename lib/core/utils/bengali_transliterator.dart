/// Phonetic Bangla → Latin romanisation for names read from NID cards.
///
/// This is deliberately a small, dependency-free map rather than a dictionary
/// translation: personal names have no English "translation", so the officer
/// gets a Latin-script approximation they can edit in the member form. The
/// recognizer on device is ML Kit (bundled offline), so no network service is
/// involved.
abstract final class BengaliTransliterator {
  static const Map<String, String> _independentVowels = {
    'অ': 'a',
    'আ': 'a',
    'ই': 'i',
    'ঈ': 'i',
    'উ': 'u',
    'ঊ': 'u',
    'ঋ': 'ri',
    'এ': 'e',
    'ঐ': 'ai',
    'ও': 'o',
    'ঔ': 'au',
  };

  /// In Unicode logical order vowel signs follow the consonant they modify,
  /// even when the glyph is drawn before it (ি, ে, ৈ).
  static const Map<String, String> _vowelSigns = {
    'া': 'a',
    'ি': 'i',
    'ী': 'i',
    'ু': 'u',
    'ূ': 'u',
    'ৃ': 'ri',
    'ে': 'e',
    'ৈ': 'ai',
    'ো': 'o',
    'ৌ': 'au',
  };

  /// Consonant sounds without the inherent vowel; the inherent "a" is added
  /// by [transliterate] when no sign or virama follows.
  static const Map<String, String> _consonants = {
    'ক': 'k',
    'খ': 'kh',
    'গ': 'g',
    'ঘ': 'gh',
    'ঙ': 'ng',
    'চ': 'ch',
    'ছ': 'chh',
    'জ': 'j',
    'ঝ': 'jh',
    'ঞ': 'ny',
    'ট': 't',
    'ঠ': 'th',
    'ড': 'd',
    'ঢ': 'dh',
    'ণ': 'n',
    'ত': 't',
    'থ': 'th',
    'দ': 'd',
    'ধ': 'dh',
    'ন': 'n',
    'প': 'p',
    'ফ': 'f',
    'ব': 'b',
    'ভ': 'bh',
    'ম': 'm',
    'য': 'y',
    'র': 'r',
    'ল': 'l',
    'শ': 'sh',
    'ষ': 'sh',
    'স': 's',
    'হ': 'h',
    'ড়': 'r',
    'ঢ়': 'rh',
    'য়': 'y',
    'ক্ষ': 'ksh',
    'জ্ঞ': 'gy',
  };

  static const Map<String, String> _otherMarks = {
    'ং': 'ng',
    'ঁ': 'n',
    'ঃ': 'h',
    '়': '',
    '্': '',
  };

  static const Map<String, String> _digits = {
    '০': '0',
    '১': '1',
    '২': '2',
    '৩': '3',
    '৪': '4',
    '৫': '5',
    '৬': '6',
    '৭': '7',
    '৮': '8',
    '৯': '9',
  };

  /// Words with a conventional English form rather than a purely phonetic
  /// one: title prefixes (মৃত = Late, মোছা/Mst. variants, মো:/MD.) and common
  /// Bangla names whose standard Roman spelling officers expect in the form.
  static const Map<String, String> _wordOverrides = {
    'মৃত': 'Late',
    'মোছা': 'Mst.',
    'মোছাম্মৎ': 'Mst.',
    'মোছাম্মত': 'Mst.',
    'মোসাম্মৎ': 'Mst.',
    'মোসাম্মত': 'Mst.',
    'মুসম্মৎ': 'Mst.',
    'মো': 'MD.',
    'মোহাম্মদ': 'Mohammad',
    'মোহম্মদ': 'Mohammad',
    'মুহাম্মদ': 'Muhammad',
    'ইসলাম': 'Islam',
    'চৌধুরী': 'Chowdhury',
    'চৌধুরি': 'Chowdhury',
  };

  static final RegExp _bengaliRune = RegExp('[\\u0980-\\u09FF]');
  static const String _tokenPunctuation = '.,;:।';

  /// Longest first, so মোছাম্মৎ is replaced before the shorter মোছা or মো.
  static final List<String> _overrideKeys = _wordOverrides.keys.toList()
    ..sort((a, b) => b.length.compareTo(a.length));

  static final RegExp _hasBengali = RegExp('[${_independentVowels.keys.join()}${_vowelSigns.keys.join()}${_consonants.keys.join()}ংঁঃ়্০-৯]');

  /// Returns [value] untouched when it already contains no Bangla script, so
  /// Latin text read from the card's MRZ or PDF417 keeps its original casing.
  /// Otherwise returns a title-cased Latin approximation.
  static String? toEnglish(String? value) {
    final cleaned = value?.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (cleaned == null || cleaned.isEmpty) return null;
    if (!_hasBengali.hasMatch(cleaned)) return cleaned;

    final withTitles = _replaceOverrides(cleaned);
    return transliterate(withTitles)
        .split(' ')
        .map(_titleCaseWord)
        .join(' ');
  }

  /// Replaces conventional words even when OCR glues them to the next name
  /// (`মোছা.আলী`, `মো:আলী`) or drops the space after a colon.
  static String _replaceOverrides(String text) {
    var result = text;
    for (final key in _overrideKeys) {
      final replacement = _wordOverrides[key]!;
      final buffer = StringBuffer();
      var cursor = 0;

      while (cursor < result.length) {
        final index = result.indexOf(key, cursor);
        if (index < 0) {
          buffer.write(result.substring(cursor));
          break;
        }

        buffer.write(result.substring(cursor, index));
        final end = index + key.length;
        final before = index == 0 ? '' : result[index - 1];
        final after = end == result.length ? '' : result[end];
        final isWord =
            (before.isEmpty || !_bengaliRune.hasMatch(before)) &&
            (after.isEmpty || !_bengaliRune.hasMatch(after));

        if (!isWord) {
          buffer.write(key);
          cursor = end;
          continue;
        }

        buffer.write(replacement);
        var next = end;
        while (next < result.length &&
            _tokenPunctuation.contains(result[next])) {
          next++;
        }
        // Keep a separator when a name follows immediately: মোছা.আলী →
        // "Mst. Ali" rather than "Mst.ali".
        if (next < result.length && result[next] != ' ') {
          buffer.write(' ');
        }
        cursor = next;
      }
      result = buffer.toString();
    }
    return result;
  }

  static String _titleCaseWord(String word) {
    if (word.isEmpty) return word;
    // Preserve acronyms such as MD. that came from an override.
    if (word.substring(1).contains(RegExp(r'[A-Z]'))) return word;
    return word[0].toUpperCase() + word.substring(1).toLowerCase();
  }

  /// Lower-case romanisation; exported separately for tests and for callers
  /// that want to apply their own casing.
  static String transliterate(String text) {
    final buffer = StringBuffer();

    for (var i = 0; i < text.length; i++) {
      final char = text[i];

      final consonant = _consonants[char];
      if (consonant != null) {
        buffer.write(consonant);

        final next = i + 1 < text.length ? text[i + 1] : null;
        final sign = next != null ? _vowelSigns[next] : null;
        if (sign != null) {
          buffer.write(sign);
          i++;
        } else if (next != '্' && !_isWordEnd(text, i + 1)) {
          // Bengali drops the inherent vowel at a word end; elsewhere the
          // consonant keeps its "a" unless a virama or vowel sign replaced it.
          buffer.write('a');
        }
        continue;
      }

      final vowel = _independentVowels[char] ?? _vowelSigns[char];
      if (vowel != null) {
        buffer.write(vowel);
        continue;
      }

      final mark = _otherMarks[char];
      if (mark != null) {
        buffer.write(mark);
        continue;
      }

      final digit = _digits[char];
      if (digit != null) {
        buffer.write(digit);
        continue;
      }

      buffer.write(char);
    }

    return buffer.toString();
  }

  static bool _isWordEnd(String text, int start) {
    if (start >= text.length) return true;
    final char = text[start];
    // The inherent vowel is dropped at the end of each word, not just at the
    // end of the whole name (আব্দুল করিম → "abdul karim").
    return char == ' ' ||
        char == '-' ||
        char == '.' ||
        char == ',' ||
        char == '।';
  }
}
