import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';

import '../../../features/sync/data/models/export_models.dart';
import '../../utils/app_date.dart';
import '../app_database.dart';
import '../tables/sync_tables.dart';

part 'sync_dao.g.dart';

@lazySingleton
@DriftAccessor(
  tables: [
    Registers,
    Groups,
    Members,
    MemberLoans,
    TermSavings,
    MemberReports,
    LoanComponents,
    LoanPurposes,
  ],
)
class SyncDao extends DatabaseAccessor<AppDatabase> with _$SyncDaoMixin {
  SyncDao(super.db);

  /// Records the registers the officer has access to.
  ///
  /// Upserts rather than replacing, so `lastSyncedAt` and `transactionDate`
  /// survive a discovery call — otherwise every sync would report every
  /// register as never-synced.
  Future<void> upsertRegisters(List<RegisterModel> registers) async {
    await batch((batch) {
      for (final register in registers) {
        batch.insert(
          this.registers,
          RegistersCompanion.insert(
            id: Value(register.registerId),
            name: register.registerName,
          ),
          onConflict: DoUpdate(
            (_) => RegistersCompanion(name: Value(register.registerName)),
          ),
        );
      }
    });
  }

  Future<List<RegisterRow>> allRegisters() => select(registers).get();

  Stream<List<RegisterRow>> watchRegisters() => select(registers).watch();

  /// Returns the server transaction date stored from previous export syncs.
  Future<DateTime?> getServerTransactionDate() async {
    final query = select(registers)
      ..where((t) => t.transactionDate.isNotNull())
      ..orderBy([
        (t) => OrderingTerm(expression: t.lastSyncedAt, mode: OrderingMode.desc),
      ])
      ..limit(1);
    final row = await query.getSingleOrNull();
    return row?.transactionDate;
  }

  /// Updates all registers' transaction date (e.g. from a discovery or export call).
  Future<void> updateServerTransactionDate(DateTime date) async {
    await update(registers).write(
      RegistersCompanion(
        transactionDate: Value(date),
      ),
    );
  }

  /// Replaces everything belonging to one register, in a single transaction.
  ///
  /// Delete-then-insert rather than a merge: the export is a full snapshot, and
  /// a member who has left the register would otherwise linger locally and keep
  /// appearing on the collection sheet.
  ///
  /// The whole thing is one transaction so a sync interrupted halfway — a dead
  /// battery, a killed app — leaves the previous snapshot intact rather than a
  /// half-replaced register with groups but no members.
  Future<void> replaceRegisterData({
    required int registerId,
    required ExportModel export,
  }) {
    return transaction(() async {
      final incomingMemberIds = export.members?.map((m) => m.memberId).toList();
      await _clearRegisterRows(registerId, incomingMemberIds);

      await _insertGroups(registerId, export.groups ?? const []);
      await _insertMembers(registerId, export.members ?? const []);

      // Components and purposes are shared across registers rather than scoped
      // to one, so they are upserted globally instead of being cleared here —
      // clearing them would wipe the reference data of every other register.
      await _upsertReferenceData(export);

      await (update(registers)..where((t) => t.id.equals(registerId))).write(
        RegistersCompanion(
          lastSyncedAt: Value(DateTime.now()),
          transactionDate: Value(AppDate.tryParseAny(export.transactionDate)),
        ),
      );
    });
  }

  Future<List<int>> _memberIdsIn(int registerId) async {
    final query = selectOnly(members)
      ..addColumns([members.id])
      ..where(members.registerId.equals(registerId));
    return query.map((row) => row.read(members.id)!).get();
  }

  /// Deletes everything belonging to one register. Children first — foreign
  /// keys are on.
  Future<void> _clearRegisterRows(int registerId, [List<int>? extraMemberIds]) async {
    final memberIds = <int>{
      ...await _memberIdsIn(registerId),
      ...?extraMemberIds,
    }.toList();

    if (memberIds.isNotEmpty) {
      await (delete(
        memberLoans,
      )..where((t) => t.memberId.isIn(memberIds))).go();
      await (delete(
        memberReports,
      )..where((t) => t.memberId.isIn(memberIds))).go();
      await (delete(
        termSavings,
      )..where((t) => t.memberId.isIn(memberIds))).go();
    }
    await (delete(
      members,
    )..where((t) => t.registerId.equals(registerId))).go();
    if (extraMemberIds != null && extraMemberIds.isNotEmpty) {
      await (delete(
        members,
      )..where((t) => t.id.isIn(extraMemberIds))).go();
    }
    await (delete(
      groups,
    )..where((t) => t.registerId.equals(registerId))).go();
  }

  /// The registers whose member data is currently on the device.
  ///
  /// Register id 0 is the field/CDO sentinel and is excluded: those accounts
  /// have no registers to swap between. This is how the app knows which
  /// register's snapshot a switch would be replacing.
  Future<List<int>> loadedRegisterIds() async {
    final query = selectOnly(members)
      ..addColumns([members.registerId])
      ..where(members.registerId.isNotValue(0))
      ..groupBy([members.registerId]);
    return query.map((row) => row.read(members.registerId)!).get();
  }

  /// Removes one register's snapshot from the device.
  ///
  /// The register row itself stays — it is still part of the officer's list —
  /// but `lastSyncedAt` is cleared so it reads as never downloaded again. Used
  /// when the officer moves to a different register, because only one register
  /// is kept on the device at a time.
  Future<void> clearRegisterData(int registerId) {
    return transaction(() async {
      await _clearRegisterRows(registerId);
      await (update(registers)..where((t) => t.id.equals(registerId))).write(
        const RegistersCompanion(lastSyncedAt: Value(null)),
      );
    });
  }

  /// Rows are upserted rather than plain-inserted.
  ///
  /// The delete above clears this register's rows, but ids are assigned by the
  /// server across the whole branch — if a member or group ever moves between
  /// registers, the old row still exists under the other register and a plain
  /// insert would throw on the primary key, failing the entire sync. Upserting
  /// lets the newest snapshot win instead of aborting.
  Future<void> _insertGroups(int registerId, List<GroupModel> source) async {
    await batch((batch) {
      batch.insertAll(
        groups,
        mode: InsertMode.insertOrReplace,
        source.map(
          (g) => GroupsCompanion.insert(
            id: Value(g.groupId),
            registerId: registerId,
            name: g.groupName,
            latitude: Value(g.latitude),
            longitude: Value(g.longitude),
          ),
        ),
      );
    });
  }

  /// Upserts groups into the database, usable during discovery when registerId
  /// may not yet be known (defaults to 0).
  Future<void> upsertGroups(
    List<GroupModel> source, {
    int registerId = 0,
  }) async {
    if (source.isEmpty) return;
    await _insertGroups(registerId, source);
  }

  /// Upserts members into the database, usable during discovery when registerId
  /// may not yet be known (e.g. for CDO accounts where members arrive in discovery).
  Future<void> upsertMembers(
    List<ExportMemberModel> source, {
    int registerId = 0,
  }) async {
    if (source.isEmpty) return;
    await _insertMembers(registerId, source);
  }

  /// Upserts loan components and purposes from an export model.
  Future<void> upsertReferenceData(ExportModel export) =>
      _upsertReferenceData(export);

  Future<void> _insertMembers(
    int registerId,
    List<ExportMemberModel> source,
  ) async {
    await batch((batch) {
      batch.insertAll(
        members,
        mode: InsertMode.insertOrReplace,
        source.map((m) {
          final saving = m.generalSaving;
          return MembersCompanion.insert(
            id: Value(m.memberId),
            groupId: m.groupId,
            registerId: registerId,
            code: m.memberCode,
            name: m.memberName,
            contactNo: Value(m.contactNoOwn),
            presentAddress: Value(m.presentAddress),
            latitude: Value(m.latitude),
            longitude: Value(m.longitude),
            showingComponentId: Value(m.showingComponentId),
            compulsorySummaryId: Value(saving?.compulsorySummaryId),
            compulsoryAmount: Value(saving?.compulsoryAmount),
            voluntarySummaryId: Value(saving?.voluntarySummaryId),
            voluntaryAmount: Value(saving?.voluntaryAmount),
          );
        }),
      );

      batch.insertAll(
        memberLoans,
        mode: InsertMode.insertOrReplace,
        source.expand(
          (m) => m.loans.map(
            (l) => MemberLoansCompanion.insert(
              summaryId: Value(l.summaryId),
              memberId: m.memberId,
              loanComponentId: l.loanComponentId,
              component: l.component,
              due: l.due,
              target: Value(l.target),
              realizableAmount: Value(l.realizableAmount),
            ),
          ),
        ),
      );

      batch.insertAll(
        memberReports,
        source.expand(
          (m) => m.reports.map(
            (r) => MemberReportsCompanion.insert(
              memberId: m.memberId,
              date: Value(AppDate.tryParseApi(r.date)),
              receipt: Value(r.receipt),
              payment: Value(r.payment),
              loanNo: Value(r.loanNo),
              disburseDate: Value(AppDate.tryParseApi(r.disburseDate)),
              disbursePrinciple: Value(r.disbursePrinciple),
              disburseServiceCharge: Value(r.disburseServiceCharge),
              principalRepayment: Value(r.principalRepayment),
              serviceChargeRepayment: Value(r.serviceChargeRepayment),
              installment: Value(r.installment),
              principalAmount: Value(r.principalAmount),
              serviceCharge: Value(r.serviceCharge),
            ),
          ),
        ),
      );

      // Preserved verbatim, as real JSON: the live server has never sent one,
      // so parsing it into columns would be guesswork. The collection form
      // reads it with `DpsHolding.fromRaw`. (Map.toString() was stored before,
      // which is not JSON and lost the quoting a parser needs.)
      batch.insertAll(
        termSavings,
        source.expand(
          (m) => m.termSavings.map(
            (t) => TermSavingsCompanion.insert(
              memberId: m.memberId,
              rawJson: jsonEncode(t),
            ),
          ),
        ),
      );
    });
  }

  Future<void> _upsertReferenceData(ExportModel export) async {
    await batch((batch) {
      for (final c in export.components ?? const <ComponentModel>[]) {
        batch.insert(
          loanComponents,
          LoanComponentsCompanion.insert(
            id: Value(c.componentId),
            name: c.componentName,
            paymentFrequency: Value(c.paymentFrequency),
            minimumLimit: Value(c.minimumLimit),
            maximumLimit: Value(c.maximumLimit),
            loanType: Value(c.loanType),
          ),
          mode: InsertMode.insertOrReplace,
        );
      }
      for (final p in export.purposes ?? const <PurposeModel>[]) {
        batch.insert(
          loanPurposes,
          LoanPurposesCompanion.insert(
            id: Value(p.purposeId),
            name: p.purposeName,
          ),
          mode: InsertMode.insertOrReplace,
        );
      }
    });
  }

  // --- Reads used by the collection module --------------------------------

  Stream<List<GroupRow>> watchGroups(int registerId) =>
      (select(groups)..where((t) => t.registerId.equals(registerId))).watch();

  Future<List<MemberRow>> membersInGroup(int groupId) =>
      (select(members)
            ..where((t) => t.groupId.equals(groupId))
            ..orderBy([(t) => OrderingTerm(expression: t.code)]))
          .get();

  /// Members of a group, re-emitted whenever a download rewrites them.
  Stream<List<MemberRow>> watchMembersInGroup(int groupId) =>
      (select(members)
            ..where((t) => t.groupId.equals(groupId))
            ..orderBy([(t) => OrderingTerm(expression: t.code)]))
          .watch();

  /// Fires whenever a download rewrites members, their loans or their DPS.
  ///
  /// A register's download replaces those tables wholesale, so a screen that
  /// read them once — the group's daily sheet, kept alive in its tab while the
  /// officer syncs — would otherwise keep showing the old dues.
  Stream<void> watchMemberData() => db
      .tableUpdates(
        TableUpdateQuery.onAllTables([members, memberLoans, termSavings]),
      )
      .map((_) {});

  /// How many members are on the device, for the dashboard.
  Stream<int> watchMemberCount() {
    final count = members.id.count();
    final query = selectOnly(members)..addColumns([count]);
    return query.map((row) => row.read(count) ?? 0).watchSingle();
  }

  Stream<int> watchGroupCount() {
    final count = groups.id.count();
    final query = selectOnly(groups)..addColumns([count]);
    return query.map((row) => row.read(count) ?? 0).watchSingle();
  }

  /// Reference data shared across registers, for the loan proposal form.
  Future<List<LoanComponentRow>> allComponents() => (select(
    loanComponents,
  )..orderBy([(t) => OrderingTerm(expression: t.name)])).get();

  Future<List<LoanPurposeRow>> allPurposes() => (select(
    loanPurposes,
  )..orderBy([(t) => OrderingTerm(expression: t.name)])).get();

  Future<List<GroupRow>> allGroups() => (select(
    groups,
  )..orderBy([(t) => OrderingTerm(expression: t.name)])).get();

  Future<List<MemberRow>> allMembers() => (select(
    members,
  )..orderBy([(t) => OrderingTerm(expression: t.name)])).get();

  Future<List<MemberLoanRow>> loansFor(int memberId) =>
      (select(memberLoans)..where((t) => t.memberId.equals(memberId))).get();

  /// Batch query for all loans across multiple members, avoiding N+1 queries.
  Future<List<MemberLoanRow>> loansForMembers(List<int> memberIds) {
    if (memberIds.isEmpty) return Future.value(const []);
    return (select(memberLoans)..where((t) => t.memberId.isIn(memberIds))).get();
  }

  Future<List<TermSavingRow>> termSavingsFor(int memberId) =>
      (select(termSavings)..where((t) => t.memberId.equals(memberId))).get();

  /// Batch query for all term savings across multiple members, avoiding N+1 queries.
  Future<List<TermSavingRow>> termSavingsForMembers(List<int> memberIds) {
    if (memberIds.isEmpty) return Future.value(const []);
    return (select(termSavings)..where((t) => t.memberId.isIn(memberIds))).get();
  }

  /// Indexed search over name, code and phone — the three identifiers printed
  /// on a paper register. Runs in SQLite rather than filtering a loaded list,
  /// because the full member set is 1,543 rows.
  Future<List<MemberRow>> searchMembers(String term, {int limit = 50}) {
    final pattern = '%${term.trim()}%';
    return (select(members)
          ..where(
            (t) =>
                t.name.like(pattern) |
                t.code.like(pattern) |
                t.contactNo.like(pattern),
          )
          ..limit(limit))
        .get();
  }
}
