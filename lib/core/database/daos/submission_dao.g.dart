// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'submission_dao.dart';

// ignore_for_file: type=lint
mixin _$SubmissionDaoMixin on DatabaseAccessor<AppDatabase> {
  $OutboxEntriesTable get outboxEntries => attachedDatabase.outboxEntries;
  SubmissionDaoManager get managers => SubmissionDaoManager(this);
}

class SubmissionDaoManager {
  final _$SubmissionDaoMixin _db;
  SubmissionDaoManager(this._db);
  $$OutboxEntriesTableTableManager get outboxEntries =>
      $$OutboxEntriesTableTableManager(_db.attachedDatabase, _db.outboxEntries);
}
