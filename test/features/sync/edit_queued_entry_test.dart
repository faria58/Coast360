import 'dart:convert';
import 'dart:io';

import 'package:coast_mfi/core/database/app_database.dart';
import 'package:coast_mfi/core/database/daos/collection_dao.dart';
import 'package:coast_mfi/core/database/daos/submission_dao.dart';
import 'package:coast_mfi/core/database/daos/sync_dao.dart';
import 'package:coast_mfi/core/database/tables/outbox_tables.dart';
import 'package:coast_mfi/core/network/api_envelope.dart';
import 'package:coast_mfi/features/collection/domain/entities/collection_payload.dart';
import 'package:coast_mfi/features/collection/domain/entities/member_collection_form.dart';
import 'package:coast_mfi/features/sync/data/models/export_models.dart';
import 'package:coast_mfi/features/sync/domain/usecases/edit_queued_entry_usecase.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// Editing and deleting work still waiting in the upload queue.
///
/// Runs against the real captured register — member 514, loans 13 and 46 —
/// with one DPS added in the vendor spec's shape, so the edit is checked
/// against data the app really holds.
void main() {
  late AppDatabase db;
  late CollectionDao collections;
  late SubmissionDao submissions;
  late SyncDao sync;
  late EditQueuedEntryUsecase usecase;
  late ExportModel export;

  final workingDate = DateTime(2026, 8, 3);

  setUpAll(() {
    final json =
        jsonDecode(
              File('test/fixtures/export_register_1.json').readAsStringSync(),
            )
            as Map<String, dynamic>;
    final base = ApiEnvelope.fromJson<ExportModel>(
      json,
      (data) => ExportModel.fromJson(data as Map<String, dynamic>),
    ).data!;
    export = base.copyWith(
      members: [
        for (final m in base.members ?? const <ExportMemberModel>[])
          m.memberId == 514
              ? m.copyWith(
                  termSavings: [
                    {
                      'summaryId': 901,
                      'accountNo': 'TS-1',
                      'Target': 500,
                      'Amount': 2000,
                    },
                  ],
                )
              : m,
      ],
    );
  });

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    collections = CollectionDao(db);
    submissions = SubmissionDao(db);
    sync = SyncDao(db);
    usecase = EditQueuedEntryUsecase(collections, submissions, sync);
    await sync.replaceRegisterData(registerId: 1, export: export);
  });

  tearDown(() => db.close());

  CollectionPayload payload({
    double compulsory = 100,
    double loan13 = 500,
    double rebate46 = 0,
    double dps = 200,
  }) => CollectionPayload(
    officeId: 93,
    groupId: 24,
    memberId: 514,
    transactionDate: workingDate,
    compulsorySavingSummaryId: 343,
    compulsorySavingCollectionAmount: compulsory,
    compulsorySavingRefund: 300,
    volunteerSavingSummaryId: 344,
    loans: [
      if (loan13 > 0)
        LoanCollection(loanSummaryId: 13, collectionAmount: loan13),
      if (rebate46 > 0)
        LoanCollection(
          loanSummaryId: 46,
          collectionAmount: 0,
          rebateAmount: rebate46,
        ),
    ],
    dps: [
      if (dps > 0)
        TermCollection(
          summaryId: 901,
          collectionAmount: dps,
          kind: TermKind.dps,
        ),
    ],
  );

  Future<int> queue([CollectionPayload? p]) =>
      collections.saveCollection(payload: p ?? payload(), registerId: 1);

  Future<OutboxEntryView> view(int id) async =>
      (await collections.watchOutboxDetailed().first).firstWhere(
        (v) => v.entry.id == id,
      );

  Future<OutboxRow> row(int id) =>
      (db.select(db.outboxEntries)..where((t) => t.id.equals(id))).getSingle();

  Future<void> setStatus(int id, OutboxStatus status, {String? error}) =>
      (db.update(db.outboxEntries)..where((t) => t.id.equals(id))).write(
        OutboxEntriesCompanion(status: Value(status), lastError: Value(error)),
      );

  group('the queued payload', () {
    test('[TASK-002] T01 round-trips through toJson / fromJson', () {
      final original = CollectionPayload(
        officeId: 93,
        groupId: 24,
        memberId: 514,
        transactionDate: workingDate,
        collectionType: 'I',
        compulsorySavingSummaryId: 343,
        compulsorySavingCollectionAmount: 217.5,
        compulsorySavingRefund: 100,
        volunteerSavingSummaryId: 344,
        volunteerSavingCollectionAmount: 20,
        volunteerSavingRefund: 0,
        loans: const [
          LoanCollection(loanSummaryId: 13, collectionAmount: 500),
          LoanCollection(
            loanSummaryId: 46,
            collectionAmount: 0,
            rebateAmount: 300,
          ),
        ],
        dps: const [
          TermCollection(
            summaryId: 901,
            collectionAmount: 200,
            kind: TermKind.dps,
          ),
          TermCollection(
            summaryId: 902,
            collectionAmount: 50,
            kind: TermKind.dps,
          ),
        ],
        fdr: const [
          TermCollection(
            summaryId: 903,
            collectionAmount: 10,
            kind: TermKind.fdr,
          ),
        ],
      );

      final decoded = CollectionPayload.fromJson(
        jsonDecode(jsonEncode(original.toJson())) as Map<String, dynamic>,
        transactionDate: workingDate,
      );

      expect(decoded.toJson(), original.toJson());
      expect(decoded.dps, hasLength(2));
      expect(decoded.fdr.single.summaryId, 903);
    });

    test(
      '[TASK-002] T02 reads int amounts and treats missing lists as empty',
      () {
        final decoded = CollectionPayload.fromJson({
          'officeId': 93,
          'groupId': 24,
          'memberId': 514,
          'compulsorySavingCollectionAmount': 217,
          'compulsorySavingSummaryId': '343',
          'loans': [
            {'loanSummaryId': 13, 'loanCollectionAmount': 500},
          ],
        }, transactionDate: workingDate);

        expect(decoded.compulsorySavingCollectionAmount, 217.0);
        expect(decoded.compulsorySavingSummaryId, 343);
        expect(decoded.loans.single.collectionAmount, 500.0);
        expect(decoded.dps, isEmpty);
        expect(decoded.fdr, isEmpty);
      },
    );

    test('[TASK-002] T02b still reads the old `loan` key on a queued entry', () {
      // Entries queued before the loans list was renamed carry `loan`; the
      // decoder must not drop their loan lines.
      final decoded = CollectionPayload.fromJson({
        'officeId': 93,
        'groupId': 24,
        'memberId': 514,
        'loan': [
          {'loanSummaryId': 13, 'loanCollectionAmount': 500},
        ],
      }, transactionDate: workingDate);

      expect(decoded.loans.single.collectionAmount, 500.0);
    });
  });

  test(
    '[TASK-002] T03 the form seeds every entered figure from the queue',
    () async {
      final member = (await sync.membersInGroup(
        24,
      )).firstWhere((m) => m.id == 514);
      final form = MemberCollectionForm.seed(
        member: member,
        loans: await sync.loansFor(514),
        termSavings: await sync.termSavingsFor(514),
        queued: payload(compulsory: 100, loan13: 500, rebate46: 300, dps: 200),
      );

      expect(form.compulsory, 100);
      expect(form.compulsoryRefund, 300);
      expect(form.voluntaryRefund, 0);
      expect(form.loan(13).collection, 500);
      expect(form.loan(13).rebateChecked, isFalse);
      expect(form.loan(46).rebateChecked, isTrue);
      expect(form.loan(46).rebate, 300);
      expect(form.dpsLine(901).collection, 200);
      expect(form.cashIn, 100 + 500 + 300 + 200);
      expect(form.cashOut, 300);
    },
  );

  group('replaceQueuedCollection', () {
    test(
      '[TASK-002] T04 updates in place and keeps the queue position',
      () async {
        final first = await queue();
        // A second member queued after it.
        final second = await collections.saveCollection(
          payload: CollectionPayload(
            officeId: 93,
            groupId: 24,
            memberId: 515,
            transactionDate: workingDate,
            compulsorySavingCollectionAmount: 50,
          ),
          registerId: 1,
        );
        final before = await row(first);

        final outcome = await collections.replaceQueuedCollection(
          outboxId: first,
          payload: payload(compulsory: 999, loan13: 1),
        );

        expect(outcome, EditOutcome.done);
        final after = await row(first);
        expect(after.id, before.id);
        expect(after.idempotencyKey, before.idempotencyKey);
        expect(after.createdAt, before.createdAt);
        expect(after.workingDate, before.workingDate);
        expect(
          (jsonDecode(after.payloadJson)
              as Map)['compulsorySavingCollectionAmount'],
          999,
        );

        final record = await collections.collectionFor(
          memberId: 514,
          workingDate: workingDate,
        );
        expect(record!.compulsorySaving, 999);
        expect(record.totalAmount, 999 + 1 + 200);

        final pending = await collections.pendingEntries();
        expect(pending.map((r) => r.id), [first, second]);
      },
    );

    test('[TASK-002] T05 a failed entry goes back to waiting', () async {
      final id = await queue();
      await setStatus(id, OutboxStatus.failed, error: 'Rejected');

      await collections.replaceQueuedCollection(
        outboxId: id,
        payload: payload(),
      );

      final after = await row(id);
      expect(after.status, OutboxStatus.pending);
      expect(after.lastError, isNull);
    });

    test('[TASK-002] T06 refused once the entry is being sent', () async {
      final id = await queue();
      final before = await row(id);
      await setStatus(id, OutboxStatus.inFlight);

      final outcome = await collections.replaceQueuedCollection(
        outboxId: id,
        payload: payload(compulsory: 999),
      );

      expect(outcome, EditOutcome.sending);
      expect((await row(id)).payloadJson, before.payloadJson);
      final record = await collections.collectionFor(
        memberId: 514,
        workingDate: workingDate,
      );
      expect(record!.compulsorySaving, 100);
    });
  });

  test(
    '[TASK-002] T07 an uploaded entry can be neither edited nor deleted',
    () async {
      final id = await queue();
      await setStatus(id, OutboxStatus.synced);

      expect(
        await collections.replaceQueuedCollection(
          outboxId: id,
          payload: payload(),
        ),
        EditOutcome.uploaded,
      );
      expect(
        await collections.deleteQueuedCollection(id),
        EditOutcome.uploaded,
      );
      expect((await row(id)).status, OutboxStatus.synced);
    },
  );

  test(
    '[TASK-002] T08 delete removes the entry and the daily-sheet record',
    () async {
      final id = await queue();

      expect(await collections.deleteQueuedCollection(id), EditOutcome.done);

      expect(await db.select(db.outboxEntries).get(), isEmpty);
      final sheet = await collections
          .watchGroupCollections(groupId: 24, workingDate: workingDate)
          .first;
      expect(sheet.containsKey(514), isFalse);
    },
  );

  test(
    '[TASK-002] T09 a loan proposal deletes while waiting, not while sending',
    () async {
      final waiting = await submissions.enqueue(
        type: OutboxType.loanProposal,
        payload: {'memberId': 514, 'proposedAmount': 20000},
        workingDate: workingDate,
      );
      final sending = await submissions.enqueue(
        type: OutboxType.loanProposal,
        payload: {'memberId': 515, 'proposedAmount': 10000},
        workingDate: workingDate,
      );
      await setStatus(sending, OutboxStatus.inFlight);

      expect(await submissions.deleteQueued(waiting), EditOutcome.done);
      expect(await submissions.deleteQueued(sending), EditOutcome.sending);
      expect((await db.select(db.outboxEntries).get()).map((r) => r.id), [
        sending,
      ]);
    },
  );

  test(
    '[TASK-002] T10 the Collection tab cannot replace an entry being sent',
    () async {
      final id = await queue();
      await setStatus(id, OutboxStatus.inFlight);

      await expectLater(
        queue(payload(compulsory: 999)),
        throwsA(isA<CollectionBeingSent>()),
      );
      final after = await row(id);
      expect(after.status, OutboxStatus.inFlight);
      expect(await db.select(db.outboxEntries).get(), hasLength(1));
    },
  );

  group('the use case', () {
    test(
      '[TASK-002] T11 a member gone from local data cannot be edited, only deleted',
      () async {
        final id = await queue();
        // A re-sync that no longer carries member 514.
        await sync.replaceRegisterData(
          registerId: 1,
          export: export.copyWith(
            members: [
              for (final m in export.members!)
                if (m.memberId != 514) m,
            ],
          ),
        );

        final loaded = await usecase.loadCollection(await view(id));
        expect(loaded, isA<NotEditableCollection>());
        expect(
          (loaded as NotEditableCollection).reason,
          NotEditableReason.dataMissing,
        );

        expect(await usecase.delete(await view(id)), EditOutcome.done);
        expect(await db.select(db.outboxEntries).get(), isEmpty);
      },
    );

    test('loads an editable collection with the queued figures', () async {
      final id = await queue(payload(rebate46: 300));

      final loaded = await usecase.loadCollection(await view(id));

      expect(loaded, isA<EditableCollection>());
      final editable = loaded as EditableCollection;
      expect(editable.member.member.id, 514);
      expect(editable.queued.loans.map((l) => l.loanSummaryId), [13, 46]);
    });

    test('save keeps the entry working date and queued ids', () async {
      final id = await queue();
      final loaded =
          await usecase.loadCollection(await view(id)) as EditableCollection;

      final outcome = await usecase.saveCollection(
        await view(id),
        loaded.queued,
        const RowEntry(compulsory: 40, voluntary: 0, loans: {13: 60}),
      );

      expect(outcome, EditOutcome.done);
      final sent =
          jsonDecode((await row(id)).payloadJson) as Map<String, dynamic>;
      expect(sent['transactionDate'], '2026-08-03T00:00:00');
      expect(sent['compulsorySavingSummaryId'], 343);
      expect(sent['officeId'], 93);
      expect(sent['loans'], [
        {
          'loanSummaryId': 13,
          'loanCollectionAmount': 60.0,
          'loanRebateAmount': 0.0,
        },
      ]);
    });
  });
}
