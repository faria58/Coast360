// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lookup_dao.dart';

// ignore_for_file: type=lint
mixin _$LookupDaoMixin on DatabaseAccessor<AppDatabase> {
  $MemberLookupsTable get memberLookups => attachedDatabase.memberLookups;
  LookupDaoManager get managers => LookupDaoManager(this);
}

class LookupDaoManager {
  final _$LookupDaoMixin _db;
  LookupDaoManager(this._db);
  $$MemberLookupsTableTableManager get memberLookups =>
      $$MemberLookupsTableTableManager(_db.attachedDatabase, _db.memberLookups);
}
