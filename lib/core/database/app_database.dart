import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:injectable/injectable.dart';

import 'tables/outbox_tables.dart';
import 'tables/sync_tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Registers,
    Groups,
    Members,
    MemberLoans,
    TermSavings,
    MemberReports,
    LoanComponents,
    LoanPurposes,
    OutboxEntries,
    CollectionRecords,
    MemberLookups,
  ],
)
@lazySingleton
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'coast_mfi'));

  /// Test constructor — lets DAO tests run against an in-memory database.
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (details) async {
      // PRAGMA foreign_keys is connection-local and must run on every open.
      await customStatement('PRAGMA foreign_keys = ON');

      // Idempotent (CREATE INDEX IF NOT EXISTS). Running unconditionally
      // ensures upgraded/migrated installs also receive all performance indexes.
      await _createIndexes();
    },
    onCreate: (m) async {
      await m.createAll();
    },
    onUpgrade: (m, from, to) async {
      // v2: collections gained refunds (compulsory and voluntary). Existing
      // rows were recorded before refunds existed, so they default to zero —
      // nothing handed back.
      if (from < 2) {
        await m.addColumn(
          collectionRecords,
          collectionRecords.compulsorySavingRefund,
        );
        await m.addColumn(
          collectionRecords,
          collectionRecords.voluntarySavingRefund,
        );
      }
      if (from < 3) {
        await m.createTable(memberLookups);
      }
    },
  );

  /// Removes every row this device holds.
  ///
  /// Called on sign-out, and on sign-in when a different officer takes the
  /// device. Two reasons, and the second is the one that bites:
  ///
  /// * The synced tables hold ~1,500 members' names, phone numbers, home
  ///   addresses and balances. That is one branch's client data and has no
  ///   business surviving on a handset the officer has signed out of.
  /// * Without this, signing out and in as a different officer left the
  ///   previous officer's members and collections in place — the new officer
  ///   would open a daily sheet belonging to someone else's branch.
  ///
  /// One transaction, so a kill mid-wipe cannot leave half a register behind.
  /// The order is children first, since foreign keys are on.
  Future<void> clearAllData() => transaction(() async {
        await delete(memberLoans).go();
        await delete(memberReports).go();
        await delete(termSavings).go();
        await delete(members).go();
        await delete(groups).go();
        await delete(loanComponents).go();
        await delete(loanPurposes).go();
        await delete(registers).go();
        await delete(collectionRecords).go();
        await delete(outboxEntries).go();
        await delete(memberLookups).go();
      });

  /// Indexes that make the two hot paths fast on a low-end device.
  ///
  /// Sized against the live data: 1,543 members, 1,271 loans and 20,383 report
  /// rows across five registers. Without these, the member search does a full
  /// scan on every keystroke and the daily sheet re-scans every report row.
  Future<void> _createIndexes() async {
    final existingTables = (await customSelect(
      "SELECT name FROM sqlite_master WHERE type='table'",
    ).get()).map((r) => r.read<String>('name')).toSet();

    if (existingTables.contains('members')) {
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_members_group ON members (group_id)',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_members_register ON members (register_id)',
      );
      // Search is by name, code or phone — the three things printed on a register.
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_members_name ON members (name)',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_members_code ON members (code)',
      );
    }
    if (existingTables.contains('groups')) {
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_groups_register ON groups (register_id)',
      );
    }
    if (existingTables.contains('member_loans')) {
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_loans_member ON member_loans (member_id)',
      );
    }
    if (existingTables.contains('member_reports')) {
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_reports_member ON member_reports (member_id)',
      );
    }
    if (existingTables.contains('term_savings')) {
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_terms_member ON term_savings (member_id)',
      );
    }
    if (existingTables.contains('outbox_entries')) {
      // The sync engine polls for drainable work constantly.
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_outbox_status ON outbox_entries (status)',
      );
    }
    if (existingTables.contains('collection_records')) {
      // The daily sheet asks "what has been collected for this date" per group.
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_collections_date '
        'ON collection_records (working_date, group_id)',
      );
    }
  }
}
