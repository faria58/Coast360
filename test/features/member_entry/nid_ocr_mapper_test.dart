import 'package:bd_nid_ocr/bd_nid_ocr.dart';
import 'package:coast_mfi/features/member_entry/domain/services/nid_ocr_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('NidOcrMapper.parseOcrDate', () {
    test('parses named-month front OCR date', () {
      expect(
        NidOcrMapper.parseOcrDate('12 Mar 1990'),
        DateTime(1990, 3, 12),
      );
      expect(
        NidOcrMapper.parseOcrDate('5 January 1988'),
        DateTime(1988, 1, 5),
      );
    });

    test('parses MRZ dd/MM/yyyy and ISO yyyy-MM-dd dates', () {
      expect(
        NidOcrMapper.parseOcrDate('14/02/1994'),
        DateTime(1994, 2, 14),
      );
      expect(
        NidOcrMapper.parseOcrDate('1994-02-14'),
        DateTime(1994, 2, 14),
      );
      expect(
        NidOcrMapper.parseOcrDate('19940214'),
        DateTime(1994, 2, 14),
      );
    });

    test('rejects invalid calendar dates', () {
      expect(NidOcrMapper.parseOcrDate('31/02/1990'), isNull);
      expect(NidOcrMapper.parseOcrDate('not a date'), isNull);
      expect(NidOcrMapper.parseOcrDate(''), isNull);
    });
  });

  group('NidOcrMapper.fromScanResult', () {
    test('maps Smart Card (10 digits) and MRZ gender to smartCard', () {
      const result = NidScanResult(
        card: NidCard(
          nidNumber: '1234567890',
          name: '  RAHIMA   BEGUM  ',
          dateOfBirth: '14 Feb 1994',
          gender: 'Female',
        ),
        barcodeData: {},
      );

      final mapped = NidOcrMapper.fromScanResult(result);

      expect(mapped.memberName, 'RAHIMA BEGUM');
      expect(mapped.smartCard, '1234567890');
      expect(mapped.nationalId, isNull);
      expect(mapped.dateOfBirth, DateTime(1994, 2, 14));
      expect(mapped.genderCode, 'F');
    });

    test('maps 17-digit NID to nationalId', () {
      const result = NidScanResult(
        card: NidCard(
          nidNumber: '19941234567890123',
          name: 'KARIM MIA',
          dateOfBirth: '14/02/1994',
          gender: 'Male',
        ),
        barcodeData: {},
      );

      final mapped = NidOcrMapper.fromScanResult(result);

      expect(mapped.nationalId, '19941234567890123');
      expect(mapped.smartCard, isNull);
      expect(mapped.genderCode, 'M');
    });

    test('converts old 13-digit NID to 17-digit using DOB year', () {
      const result = NidScanResult(
        card: NidCard(
          nidNumber: '1234567890123',
          name: 'SAHERA KHATUN',
          dateOfBirth: '01 Jan 1985',
        ),
        barcodeData: {},
      );

      final mapped = NidOcrMapper.fromScanResult(result);

      expect(mapped.nationalId, '19851234567890123');
      expect(mapped.dateOfBirth, DateTime(1985, 1, 1));
    });

    test('romanises Bangla names so the editable form shows English text', () {
      const result = NidScanResult(
        card: NidCard(
          name: 'RAHIMA BEGUM',
          fatherName: 'আব্দুল করিম',
          motherName: 'সাহেরা খাতুন',
        ),
        barcodeData: {},
      );

      final mapped = NidOcrMapper.fromScanResult(result);

      expect(mapped.fatherName, 'Abdul Karim');
      expect(mapped.motherName, 'Sahera Khatun');
    });

    test('maps মৃত and মোছা prefixes in OCR names', () {
      const result = NidScanResult(
        card: NidCard(
          name: 'MD ABDUR RAHIM',
          fatherName: 'মৃত আব্দুল করিম',
          motherName: 'মোছা সাহেরা খাতুন',
        ),
        barcodeData: {},
      );

      final mapped = NidOcrMapper.fromScanResult(result);

      expect(mapped.fatherName, 'Late Abdul Karim');
      expect(mapped.motherName, 'Mst. Sahera Khatun');
    });

    test('falls back to PDF417 barcode payload and drops Devanagari noise', () {
      const result = NidScanResult(
        card: NidCard(
          fatherName: 'राम कुमार',
          motherName: 'Sahera Khatun',
        ),
        barcodeData: {
          'Full Name': 'MD ABDUR RAHIM',
          'ID Number': '1234567890',
          'Old ID / Personal Number': '19901234567890123',
          'Date of Birth': '1990-05-20',
        },
      );

      final mapped = NidOcrMapper.fromScanResult(result);

      expect(mapped.memberName, 'MD ABDUR RAHIM');
      expect(mapped.fatherName, isNull);
      expect(mapped.motherName, 'Sahera Khatun');
      expect(mapped.smartCard, '1234567890');
      expect(mapped.nationalId, '19901234567890123');
      expect(mapped.dateOfBirth, DateTime(1990, 5, 20));
    });
  });
}
