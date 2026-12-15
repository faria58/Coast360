import 'dart:convert';
import 'dart:io';

import 'package:coast_mfi/core/network/api_envelope.dart';
import 'package:coast_mfi/features/sync/data/models/export_models.dart';
import 'package:flutter_test/flutter_test.dart';

/// Parses the real 664 KB export captured from the live host on 07 Sep 2026.
///
/// The point of these tests is not that parsing "works" — it is that the models
/// match what the *server* sends rather than what the written spec describes.
/// Several assertions below encode facts the spec gets wrong or omits, so if
/// the vendor changes the payload, these fail loudly instead of silently
/// producing empty screens in the field.
void main() {
  late ExportModel export;
  late ExportModel registerList;

  setUpAll(() {
    ExportModel decode(String path) {
      final json =
          jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
      final envelope = ApiEnvelope.fromJson<ExportModel>(
        json,
        (data) => ExportModel.fromJson(data as Map<String, dynamic>),
      );
      expect(envelope.isSuccess, isTrue);
      return envelope.data!;
    }

    export = decode('test/fixtures/export_register_1.json');
    registerList = decode('test/fixtures/export_registers.json');
  });

  group('register list call', () {
    test('returns only registers — everything else is null', () {
      // This is NOT "the full export without a filter". Omitting registerId
      // returns a discovery payload; treating it as a full export would wipe
      // local data on every sync.
      expect(registerList.registers, isNotNull);
      expect(registerList.components, isNull);
      expect(registerList.purposes, isNull);
      expect(registerList.groups, isNull);
      expect(registerList.members, isNull);
      expect(registerList.transactionDate, isNull);
    });

    test('register ids are not contiguous', () {
      final ids = registerList.registers!.map((r) => r.registerId).toList();
      expect(ids, [1, 2, 3, 4, 7]);
    });

    test('register name does not encode its id', () {
      // registerId 7 is named "Reg-05". Nothing may infer one from the other.
      final seventh = registerList.registers!.firstWhere(
        (r) => r.registerId == 7,
      );
      expect(seventh.registerName, 'Reg-05');
    });
  });

  group('per-register export', () {
    test('populates everything except registers', () {
      expect(export.transactionDate, '2026-06-10T00:00:00');
      expect(export.components, hasLength(22));
      expect(export.purposes, hasLength(131));
      expect(export.groups, hasLength(15));
      expect(export.members, hasLength(418));
    });

    test('members carry code, name and contact', () {
      final member = export.members!.firstWhere((m) => m.memberId == 514);
      expect(member.memberCode, '03120');
      expect(member.memberName, 'Rina Akter');
      expect(member.contactNoOwn, '01870560876');
      expect(member.groupId, 24);
    });

    test('every member group resolves within the register', () {
      final groupIds = export.groups!.map((g) => g.groupId).toSet();
      final orphans = export.members!.where(
        (m) => !groupIds.contains(m.groupId),
      );
      expect(orphans, isEmpty);
    });

    test('member ids are unique', () {
      final ids = export.members!.map((m) => m.memberId).toList();
      expect(ids.toSet(), hasLength(ids.length));
    });
  });

  group('loan figures', () {
    late List<ExportLoanModel> loans;

    setUpAll(() {
      loans = export.members!.expand((m) => m.loans).toList();
    });

    test('due is always present, unlike target and realizableAmount', () {
      // The collection sheet pre-fills from `due` precisely because it is the
      // only figure that can be relied on.
      expect(loans, hasLength(360));
      expect(loans.where((l) => l.target != null), hasLength(17));
      expect(loans.where((l) => l.realizableAmount != null), hasLength(64));
    });

    test('due can be negative — an overpaid member holds a credit', () {
      final credits = loans.where((l) => l.due < 0).toList();
      expect(credits, hasLength(1));
      expect(credits.single.due, -2000);
    });

    test('summaryId is unique across members, so it can key the table', () {
      final ids = loans.map((l) => l.summaryId).toList();
      expect(ids.toSet(), hasLength(ids.length));
    });
  });

  group('known data gaps', () {
    test('termSavings is empty for every member', () {
      // The DPS/FDR shape has never been observed. If this ever fails, real
      // data has appeared and the raw JSON needs modelling properly.
      expect(export.members!.every((m) => m.termSavings.isEmpty), isTrue);
    });

    test('no member has coordinates', () {
      expect(export.members!.every((m) => m.latitude == null), isTrue);
    });

    test('the one group with coordinates sends them as strings', () {
      // Group 81 returns {"longitude": "19", "latitude": "21"} — quoted, while
      // every other group sends null. A plain `as double?` cast throws here and
      // aborts the whole register's sync, losing all 418 members because of one
      // bad row. LenientDouble is what stops that.
      final located = export.groups!.where((g) => g.latitude != null).toList();
      expect(located, hasLength(1));
      expect(located.single.groupId, 81);
      expect(located.single.latitude, 21.0);
      expect(located.single.longitude, 19.0);
    });

    test('that lone coordinate is not a real location anyway', () {
      // Bangladesh spans roughly lat 20.5–26.7, lon 88.0–92.7. Longitude 19 is
      // in central Africa, so this is placeholder data entered upstream — the
      // map feature has no usable coordinates at all, not even this one.
      final located = export.groups!.firstWhere((g) => g.latitude != null);
      expect(located.longitude, lessThan(88.0));
    });

    test('generalSaving can be missing', () {
      final without = export.members!.where((m) => m.generalSaving == null);
      expect(without, hasLength(1));
    });
  });

  group('reference data', () {
    test('every component carries a proposal amount band', () {
      // The loan proposal form validates the requested amount against these.
      expect(
        export.components!.every(
          (c) => c.minimumLimit != null && c.maximumLimit != null,
        ),
        isTrue,
      );
      final first = export.components!.first;
      expect(first.componentName, 'Jagoron-TI46I7D');
      expect(first.minimumLimit, 30000);
      expect(first.maximumLimit, 99000);
    });

    test('payment frequency and loan type use single-letter codes', () {
      final frequencies = export.components!
          .map((c) => c.paymentFrequency)
          .toSet();
      final types = export.components!.map((c) => c.loanType).toSet();
      expect(frequencies, {'W', 'M', 'B', 'S'});
      expect(types, {'G', 'P'});
    });
  });

  group('discovery payload', () {
    test('parses exact server lookups and geolocations', () {
      final json = <String, dynamic>{
        'transactionDate': '2026-08-16T00:00:00',
        'occupation': [
          {'text': 'House wife', 'value': 1, 'selected': false},
          {'text': 'Service', 'value': 2, 'selected': false},
        ],
        'maritalStatus': [
          {'text': 'Married', 'value': 'M', 'selected': false},
        ],
        'gender': [
          {'text': 'Male', 'value': 'M', 'selected': false},
        ],
        'academicQualification': [
          {'text': 'Pre_Primary', 'value': 1, 'selected': false},
        ],
        'remarks': [
          {'text': 'Freedom_Fighter', 'value': 1, 'selected': false},
        ],
        'geolocations': [
          {
            'geoLocationId': 1,
            'geoLocationType': 1,
            'geoLocationCode': '10',
            'geoLocationName': 'Barishal',
            'parentId': null,
            'isActive': true,
          },
        ],
      };

      final parsed = ExportModel.fromJson(json);
      expect(parsed.transactionDate, '2026-08-16T00:00:00');
      expect(parsed.occupation, hasLength(2));
      expect(parsed.maritalStatus, hasLength(1));
      expect(parsed.gender, hasLength(1));
      expect(parsed.academicQualification, hasLength(1));
      expect(parsed.remarks, hasLength(1));
      expect(parsed.geolocations, hasLength(1));
      expect(parsed.geolocations!.first.geoLocationName, 'Barishal');
    });
  });

  group('the vendor spec\'s spellings', () {
    // docs/sample/offline-data.md writes `Target`, `RealizableAmount` and
    // `generalSavings`; the live server sends `target`, `realizableAmount` and
    // `generalSaving`. Either must parse, or a spelling change on the server
    // would silently blank the collection form's pre-fills.
    test('a loan reads Target and RealizableAmount', () {
      final loan = ExportLoanModel.fromJson({
        'summaryId': 13,
        'loanComponentId': 3,
        'component': 'G - 282.1 - Agrosor',
        'due': 6694.87,
        'Target': 500,
        'RealizableAmount': '6360.13',
      });
      expect(loan.target, 500);
      expect(loan.realizableAmount, 6360.13);
    });

    test('the live camelCase still wins when both are present', () {
      final loan = ExportLoanModel.fromJson({
        'summaryId': 13,
        'loanComponentId': 3,
        'due': 100,
        'target': 50,
        'Target': 999,
      });
      expect(loan.target, 50);
    });

    test('a member reads generalSavings', () {
      final member = ExportMemberModel.fromJson({
        'memberId': 514,
        'groupId': 24,
        'generalSavings': {
          'compulsorySummaryId': 343,
          'compulsoryAmount': 10000,
          'voluntarySummaryId': 344,
          'voluntaryAmount': 500,
        },
      });
      expect(member.generalSaving?.compulsoryAmount, 10000);
    });
  });
}
