import 'dart:convert';

import 'package:coast_mfi/core/database/app_database.dart';
import 'package:coast_mfi/core/database/daos/submission_dao.dart';
import 'package:coast_mfi/core/database/tables/outbox_tables.dart';
import 'package:coast_mfi/core/services/working_date_service.dart';
import 'package:coast_mfi/features/member_entry/data/models/member_dropdowns.dart';
import 'package:coast_mfi/features/member_entry/domain/entities/member_entry_payload.dart';
import 'package:coast_mfi/features/member_entry/domain/entities/member_form.dart';
import 'package:coast_mfi/features/member_entry/domain/usecases/submit_member_usecase.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

MemberFormValues _submittedForm() {
  return MemberFormValues(
    group: const GroupRow(id: 7, registerId: 1, name: 'Branch'),
    text: const {
      MemberTextField.memberName: 'Rahima Begum',
      MemberTextField.fatherName: 'Karim Mia',
      MemberTextField.motherName: 'Sahera Khatun',
    },
    maritalStatus: const MemberDropdownOption(value: 0, code: 'M', text: 'Married'),
    gender: const MemberDropdownOption(value: 0, code: 'F', text: 'Female'),
    dates: {MemberDateField.admissionDate: DateTime(2026, 8, 3)},
    locations: const {},
  );
}

MemberEntryPayload _payload() =>
    MemberEntryPayload.fromForm(_submittedForm(), fallbackEmployeeId: 4899);

void main() {
  late AppDatabase db;
  late SharedPreferences preferences;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    preferences = await SharedPreferences.getInstance();
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async => db.close());

  SubmitMemberUsecase useCase() => SubmitMemberUsecase(
        SubmissionDao(db),
        WorkingDateService(preferences),
      );

  Future<List<OutboxRow>> queued() => db.select(db.outboxEntries).get();

  group('offline submit', () {
    test('submitting a member queues locally without network call', () async {
      final result = await useCase()(_payload());

      expect(result, isA<MemberQueuedLocally>());
      final entries = await queued();
      expect(entries, hasLength(1));
      expect(entries.single.type, OutboxType.memberEntry);
    });

    test('the queued payload is the member, not a marker', () async {
      final payload = _payload();
      await useCase()(payload);

      final entries = await queued();
      expect(entries, hasLength(1));
      final stored =
          jsonDecode(entries.single.payloadJson) as Map<String, dynamic>;
      expect(stored['memberName'], 'Rahima Begum');
      expect(stored['groupId'], 7);
      expect(stored.keys, containsAll(payload.toJson().keys));
    });

    test('the entry is filed under the working date, not the device clock',
        () async {
      await WorkingDateService(preferences).set(DateTime(2026, 8, 1));
      await useCase()(_payload());

      expect((await queued()).single.workingDate, DateTime(2026, 8, 1));
    });
  });
}
