import 'dart:io';

import 'package:bd_nid_ocr/bd_nid_ocr.dart';

import '../../../../core/utils/bengali_transliterator.dart';
import '../entities/nid_ocr_data.dart';

/// Extracts editable member details from Bangladesh NID card images.
abstract class NidOcrService {
  /// Scans whichever NID images are available (`frontImage`, `backImage`, or
  /// both) and returns structured fields for auto-filling the member form.
  Future<NidOcrData> scan({File? frontImage, File? backImage});

  /// Releases underlying native ML Kit resources when the screen disposes.
  Future<void> dispose();
}

/// Pure-Dart conversion from `bd_nid_ocr`'s [NidScanResult] into [NidOcrData].
///
/// Kept free of Flutter/ML Kit plugins so date parsing, 10/13/17-digit NID
/// classification, and barcode fallbacks can be unit tested directly.
abstract final class NidOcrMapper {
  static final _multiSpace = RegExp(r'\s+');
  static final _devanagari = RegExp(r'[\u0900-\u097F]');
  static final _latinOrBengali = RegExp(r'[A-Za-z\u0980-\u09FF]');
  static final _digitsOnly = RegExp(r'\D');

  static const _months = <String, int>{
    'jan': 1,
    'january': 1,
    'feb': 2,
    'february': 2,
    'mar': 3,
    'march': 3,
    'apr': 4,
    'april': 4,
    'may': 5,
    'jun': 6,
    'june': 6,
    'jul': 7,
    'july': 7,
    'aug': 8,
    'august': 8,
    'sep': 9,
    'sept': 9,
    'september': 9,
    'oct': 10,
    'october': 10,
    'nov': 11,
    'november': 11,
    'dec': 12,
    'december': 12,
  };

  static NidOcrData fromScanResult(NidScanResult result) {
    final card = result.card;
    final barcode = result.barcodeData;

    final memberName =
        _cleanText(card.name) ??
        _cleanText(barcode['Full Name']?.toString()) ??
        _cleanText(card.nameLocal);

    final fatherName = _cleanParentName(card.fatherName);
    final motherName = _cleanParentName(card.motherName);

    final dateOfBirth =
        parseOcrDate(card.dateOfBirth) ??
        parseOcrDate(barcode['Date of Birth']?.toString());

    final candidates = <String>[
      ?_digits(card.nidNumber),
      ?_digits(barcode['ID Number']?.toString()),
      ?_digits(barcode['Old ID / Personal Number']?.toString()),
    ];

    String? smartCard;
    String? nationalId;
    String? thirteenDigit;

    for (final id in candidates) {
      if (id.length == 10 && smartCard == null) {
        smartCard = id;
      } else if (id.length == 17 && nationalId == null) {
        nationalId = id;
      } else if (id.length == 13 && thirteenDigit == null) {
        thirteenDigit = id;
      }
    }

    if (nationalId == null && thirteenDigit != null) {
      // Old 13-digit BD NIDs convert to 17 digits by prefixing the 4-digit
      // birth year. Fall back to the 13 digits when DOB wasn't read so the
      // officer can verify and prepend the year in the editable field.
      nationalId = dateOfBirth != null
          ? '${dateOfBirth.year}$thirteenDigit'
          : thirteenDigit;
    }

    final genderCode = switch (card.gender?.trim().toLowerCase()) {
      'male' || 'm' => 'M',
      'female' || 'f' => 'F',
      _ => null,
    };

    return NidOcrData(
      memberName: memberName,
      fatherName: fatherName,
      motherName: motherName,
      dateOfBirth: dateOfBirth,
      nationalId: nationalId,
      smartCard: smartCard,
      genderCode: genderCode,
    );
  }

  /// Parses dates emitted by front-side OCR (`12 Mar 1990`), MRZ (`12/03/1990`),
  /// or PDF417 barcodes (`1990-03-12`, `19900312`).
  static DateTime? parseOcrDate(String? raw) {
    final text = raw?.trim();
    if (text == null || text.isEmpty) return null;

    // 1. "12 Mar 1990" / "5 January 1988"
    final namedMonth = RegExp(
      r'^(\d{1,2})\s+([A-Za-z]+)\s+(\d{4})$',
    ).firstMatch(text);
    if (namedMonth != null) {
      final day = int.tryParse(namedMonth.group(1)!);
      final month = _months[namedMonth.group(2)!.toLowerCase()];
      final year = int.tryParse(namedMonth.group(3)!);
      return _validDate(year, month, day);
    }

    // 2. "dd/MM/yyyy", "dd-MM-yyyy", "dd.MM.yyyy"
    final dmy = RegExp(
      r'^(\d{1,2})[/\-.](\d{1,2})[/\-.](\d{4})$',
    ).firstMatch(text);
    if (dmy != null) {
      final day = int.tryParse(dmy.group(1)!);
      final month = int.tryParse(dmy.group(2)!);
      final year = int.tryParse(dmy.group(3)!);
      return _validDate(year, month, day);
    }

    // 3. "yyyy-MM-dd" / "yyyy/MM/dd"
    final ymd = RegExp(
      r'^(\d{4})[/\-.](\d{1,2})[/\-.](\d{1,2})$',
    ).firstMatch(text);
    if (ymd != null) {
      final year = int.tryParse(ymd.group(1)!);
      final month = int.tryParse(ymd.group(2)!);
      final day = int.tryParse(ymd.group(3)!);
      return _validDate(year, month, day);
    }

    // 4. Compact "yyyyMMdd"
    final compact = RegExp(r'^(\d{4})(\d{2})(\d{2})$').firstMatch(text);
    if (compact != null) {
      final year = int.tryParse(compact.group(1)!);
      final month = int.tryParse(compact.group(2)!);
      final day = int.tryParse(compact.group(3)!);
      return _validDate(year, month, day);
    }

    return null;
  }

  static DateTime? _validDate(int? year, int? month, int? day) {
    if (year == null || month == null || day == null) return null;
    if (year < 1900 || year > DateTime.now().year) return null;
    if (month < 1 || month > 12 || day < 1 || day > 31) return null;
    final date = DateTime(year, month, day);
    if (date.year != year || date.month != month || date.day != day) {
      return null;
    }
    return date;
  }

  static String? _cleanText(String? raw) {
    if (raw == null) return null;
    final cleaned = raw.replaceAll(_multiSpace, ' ').trim();
    if (cleaned.isEmpty) return null;
    // NID cards print names in Bangla on the front and Latin on the back/MRZ.
    // Romanise the Bangla ones so the editable form textboxes hold English
    // names regardless of which side the OCR managed to read.
    return BengaliTransliterator.toEnglish(cleaned);
  }

  static String? _cleanParentName(String? raw) {
    final cleaned = _cleanText(raw)
        ?.replaceFirst(RegExp(r'^[:\-\s]+'), '')
        .trim();
    if (cleaned == null || cleaned.isEmpty) return null;
    // bd_nid_ocr uses ML Kit's Devanagari recognizer as a Bengali proxy; drop
    // pure Devanagari hallucinations so officers are not left erasing them.
    if (_devanagari.hasMatch(cleaned) && !_latinOrBengali.hasMatch(cleaned)) {
      return null;
    }
    return cleaned;
  }

  static String? _digits(String? raw) {
    if (raw == null) return null;
    final digits = raw.replaceAll(_digitsOnly, '');
    return digits.isEmpty ? null : digits;
  }
}
