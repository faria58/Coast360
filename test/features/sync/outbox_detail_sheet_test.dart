import 'package:coast_mfi/config/l10n/app_localizations.dart';
import 'package:coast_mfi/config/theme/app_theme.dart';
import 'package:coast_mfi/core/database/app_database.dart';
import 'package:coast_mfi/core/database/daos/collection_dao.dart';
import 'package:coast_mfi/core/database/tables/outbox_tables.dart';
import 'package:coast_mfi/features/collection/domain/entities/collection_payload.dart';
import 'package:coast_mfi/features/collection/domain/entities/member_collection_form.dart';
import 'package:coast_mfi/features/sync/domain/usecases/edit_queued_entry_usecase.dart';
import 'package:coast_mfi/features/sync/presentation/widgets/outbox_detail_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

/// The Sync screen's detail sheet: who may change what, and the delete flow.
void main() {
  OutboxEntryView view({
    OutboxStatus status = OutboxStatus.pending,
    OutboxType type = OutboxType.collection,
    int attempts = 0,
  }) => OutboxEntryView(
    entry: OutboxRow(
      id: 7,
      type: type,
      status: status,
      payloadJson: '{"memberId":514,"memberName":"Ayesha Begum"}',
      idempotencyKey: 'key-7',
      attempts: attempts,
      lastError: status == OutboxStatus.failed ? 'Rejected' : null,
      createdAt: DateTime(2026, 8, 3, 10),
      workingDate: DateTime(2026, 8, 3),
    ),
    record: type == OutboxType.collection
        ? CollectionRow(
            id: 1,
            outboxId: 7,
            memberId: 514,
            groupId: 24,
            registerId: 1,
            officeId: 93,
            workingDate: DateTime(2026, 8, 3),
            compulsorySaving: 100,
            voluntarySaving: 0,
            loanAmount: 500,
            termSavingAmount: 0,
            compulsorySavingRefund: 0,
            voluntarySavingRefund: 0,
            totalAmount: 600,
            createdAt: DateTime(2026, 8, 3, 10),
          )
        : null,
  );

  Future<_FakeEditor> pumpSheet(
    WidgetTester tester,
    OutboxEntryView v, {
    double textScale = 1.0,
    Size size = const Size(400, 900),
  }) async {
    final editor = _FakeEditor();
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    tester.view.padding = const FakeViewPadding(top: 30, bottom: 24);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(isBangla: false),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () =>
                  showOutboxDetailSheet(context, v, editor: editor),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return editor;
  }

  Future<void> scrollTo(WidgetTester tester, Finder target) async {
    await tester.scrollUntilVisible(
      target,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
  }

  group('[TASK-002] T12 who may change what', () {
    for (final status in [OutboxStatus.pending, OutboxStatus.failed]) {
      testWidgets('${status.name}: Edit and Delete', (tester) async {
        await pumpSheet(tester, view(status: status));
        await scrollTo(tester, find.text('Delete'));
        expect(find.text('Edit'), findsOneWidget);
        expect(find.text('Delete'), findsOneWidget);
      });
    }

    testWidgets('inFlight: no buttons, being sent', (tester) async {
      await pumpSheet(tester, view(status: OutboxStatus.inFlight));
      final note = find.textContaining('being sent right now');
      await scrollTo(tester, note);
      expect(note, findsOneWidget);
      expect(find.text('Edit'), findsNothing);
      expect(find.text('Delete'), findsNothing);
    });

    testWidgets('synced: no buttons, already uploaded', (tester) async {
      await pumpSheet(tester, view(status: OutboxStatus.synced));
      final note = find.textContaining('server already has this entry');
      await scrollTo(tester, note);
      expect(note, findsOneWidget);
      expect(find.text('Edit'), findsNothing);
      expect(find.text('Delete'), findsNothing);
    });

    testWidgets(
      '[TASK-004] a queued loan proposal gets Edit as well as Delete',
      (tester) async {
        await pumpSheet(tester, view(type: OutboxType.loanProposal));
        await scrollTo(tester, find.text('Delete'));
        expect(find.text('Edit'), findsOneWidget);
      },
    );
  });

  testWidgets('[TASK-003] a queued new member gets Edit as well as Delete', (
    tester,
  ) async {
    await pumpSheet(tester, view(type: OutboxType.memberEntry));
    await scrollTo(tester, find.text('Delete'));
    expect(find.text('Edit'), findsOneWidget);
  });

  testWidgets(
    '[TASK-002] T13 a tried entry warns it may have reached the server',
    (tester) async {
      await pumpSheet(tester, view(attempts: 2));
      final warning = find.textContaining('already tried 2 times');
      await scrollTo(tester, warning);
      expect(warning, findsOneWidget);
    },
  );

  testWidgets('[TASK-002] T14 delete asks first, then deletes and says so', (
    tester,
  ) async {
    final editor = await pumpSheet(tester, view());
    await scrollTo(tester, find.text('Delete'));

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete this entry?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(editor.deleted, 0);

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    // The dialog's own Delete button, not the sheet's.
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(editor.deleted, 1);
    expect(find.text('Entry deleted.'), findsOneWidget);
    expect(find.byType(OutboxDetailSheet), findsNothing);
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('[TASK-002] T15 fits at ${scale}x on a 320px phone', (
      tester,
    ) async {
      await pumpSheet(
        tester,
        view(attempts: 3),
        textScale: scale,
        size: const Size(320, 700),
      );
      await scrollTo(tester, find.text('Delete'));
      expect(tester.takeException(), isNull);
    });
  }
}

class _FakeEditor implements QueuedEntryEditor {
  int deleted = 0;

  @override
  Future<EditOutcome> deleteEntry(OutboxEntryView view) async {
    deleted++;
    return EditOutcome.done;
  }

  @override
  Future<QueuedCollectionEdit> loadForEdit(OutboxEntryView view) async =>
      const NotEditableCollection(NotEditableReason.dataMissing);

  @override
  Future<EditOutcome> saveEdit(
    OutboxEntryView view,
    CollectionPayload original,
    RowEntry row,
  ) async => EditOutcome.done;
}
