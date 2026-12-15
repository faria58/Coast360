// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'collection_dao.dart';

// ignore_for_file: type=lint
mixin _$CollectionDaoMixin on DatabaseAccessor<AppDatabase> {
  $OutboxEntriesTable get outboxEntries => attachedDatabase.outboxEntries;
  $CollectionRecordsTable get collectionRecords =>
      attachedDatabase.collectionRecords;
  $MembersTable get members => attachedDatabase.members;
  $GroupsTable get groups => attachedDatabase.groups;
  CollectionDaoManager get managers => CollectionDaoManager(this);
}

class CollectionDaoManager {
  final _$CollectionDaoMixin _db;
  CollectionDaoManager(this._db);
  $$OutboxEntriesTableTableManager get outboxEntries =>
      $$OutboxEntriesTableTableManager(_db.attachedDatabase, _db.outboxEntries);
  $$CollectionRecordsTableTableManager get collectionRecords =>
      $$CollectionRecordsTableTableManager(
        _db.attachedDatabase,
        _db.collectionRecords,
      );
  $$MembersTableTableManager get members =>
      $$MembersTableTableManager(_db.attachedDatabase, _db.members);
  $$GroupsTableTableManager get groups =>
      $$GroupsTableTableManager(_db.attachedDatabase, _db.groups);
}
