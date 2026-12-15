// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_dao.dart';

// ignore_for_file: type=lint
mixin _$SyncDaoMixin on DatabaseAccessor<AppDatabase> {
  $RegistersTable get registers => attachedDatabase.registers;
  $GroupsTable get groups => attachedDatabase.groups;
  $MembersTable get members => attachedDatabase.members;
  $MemberLoansTable get memberLoans => attachedDatabase.memberLoans;
  $TermSavingsTable get termSavings => attachedDatabase.termSavings;
  $MemberReportsTable get memberReports => attachedDatabase.memberReports;
  $LoanComponentsTable get loanComponents => attachedDatabase.loanComponents;
  $LoanPurposesTable get loanPurposes => attachedDatabase.loanPurposes;
  SyncDaoManager get managers => SyncDaoManager(this);
}

class SyncDaoManager {
  final _$SyncDaoMixin _db;
  SyncDaoManager(this._db);
  $$RegistersTableTableManager get registers =>
      $$RegistersTableTableManager(_db.attachedDatabase, _db.registers);
  $$GroupsTableTableManager get groups =>
      $$GroupsTableTableManager(_db.attachedDatabase, _db.groups);
  $$MembersTableTableManager get members =>
      $$MembersTableTableManager(_db.attachedDatabase, _db.members);
  $$MemberLoansTableTableManager get memberLoans =>
      $$MemberLoansTableTableManager(_db.attachedDatabase, _db.memberLoans);
  $$TermSavingsTableTableManager get termSavings =>
      $$TermSavingsTableTableManager(_db.attachedDatabase, _db.termSavings);
  $$MemberReportsTableTableManager get memberReports =>
      $$MemberReportsTableTableManager(_db.attachedDatabase, _db.memberReports);
  $$LoanComponentsTableTableManager get loanComponents =>
      $$LoanComponentsTableTableManager(
        _db.attachedDatabase,
        _db.loanComponents,
      );
  $$LoanPurposesTableTableManager get loanPurposes =>
      $$LoanPurposesTableTableManager(_db.attachedDatabase, _db.loanPurposes);
}
