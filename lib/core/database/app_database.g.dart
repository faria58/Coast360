// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $RegistersTable extends Registers
    with TableInfo<$RegistersTable, RegisterRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RegistersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastSyncedAtMeta = const VerificationMeta(
    'lastSyncedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastSyncedAt = GeneratedColumn<DateTime>(
    'last_synced_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _transactionDateMeta = const VerificationMeta(
    'transactionDate',
  );
  @override
  late final GeneratedColumn<DateTime> transactionDate =
      GeneratedColumn<DateTime>(
        'transaction_date',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    lastSyncedAt,
    transactionDate,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'registers';
  @override
  VerificationContext validateIntegrity(
    Insertable<RegisterRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('last_synced_at')) {
      context.handle(
        _lastSyncedAtMeta,
        lastSyncedAt.isAcceptableOrUnknown(
          data['last_synced_at']!,
          _lastSyncedAtMeta,
        ),
      );
    }
    if (data.containsKey('transaction_date')) {
      context.handle(
        _transactionDateMeta,
        transactionDate.isAcceptableOrUnknown(
          data['transaction_date']!,
          _transactionDateMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RegisterRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RegisterRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      lastSyncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_synced_at'],
      ),
      transactionDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}transaction_date'],
      ),
    );
  }

  @override
  $RegistersTable createAlias(String alias) {
    return $RegistersTable(attachedDatabase, alias);
  }
}

class RegisterRow extends DataClass implements Insertable<RegisterRow> {
  final int id;
  final String name;

  /// When this register last completed a full pull. Null means never synced.
  final DateTime? lastSyncedAt;

  /// The server's own `transactionDate` for the export.
  final DateTime? transactionDate;
  const RegisterRow({
    required this.id,
    required this.name,
    this.lastSyncedAt,
    this.transactionDate,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || lastSyncedAt != null) {
      map['last_synced_at'] = Variable<DateTime>(lastSyncedAt);
    }
    if (!nullToAbsent || transactionDate != null) {
      map['transaction_date'] = Variable<DateTime>(transactionDate);
    }
    return map;
  }

  RegistersCompanion toCompanion(bool nullToAbsent) {
    return RegistersCompanion(
      id: Value(id),
      name: Value(name),
      lastSyncedAt: lastSyncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSyncedAt),
      transactionDate: transactionDate == null && nullToAbsent
          ? const Value.absent()
          : Value(transactionDate),
    );
  }

  factory RegisterRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RegisterRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      lastSyncedAt: serializer.fromJson<DateTime?>(json['lastSyncedAt']),
      transactionDate: serializer.fromJson<DateTime?>(json['transactionDate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'lastSyncedAt': serializer.toJson<DateTime?>(lastSyncedAt),
      'transactionDate': serializer.toJson<DateTime?>(transactionDate),
    };
  }

  RegisterRow copyWith({
    int? id,
    String? name,
    Value<DateTime?> lastSyncedAt = const Value.absent(),
    Value<DateTime?> transactionDate = const Value.absent(),
  }) => RegisterRow(
    id: id ?? this.id,
    name: name ?? this.name,
    lastSyncedAt: lastSyncedAt.present ? lastSyncedAt.value : this.lastSyncedAt,
    transactionDate: transactionDate.present
        ? transactionDate.value
        : this.transactionDate,
  );
  RegisterRow copyWithCompanion(RegistersCompanion data) {
    return RegisterRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      lastSyncedAt: data.lastSyncedAt.present
          ? data.lastSyncedAt.value
          : this.lastSyncedAt,
      transactionDate: data.transactionDate.present
          ? data.transactionDate.value
          : this.transactionDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RegisterRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('transactionDate: $transactionDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, lastSyncedAt, transactionDate);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RegisterRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.lastSyncedAt == this.lastSyncedAt &&
          other.transactionDate == this.transactionDate);
}

class RegistersCompanion extends UpdateCompanion<RegisterRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<DateTime?> lastSyncedAt;
  final Value<DateTime?> transactionDate;
  const RegistersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.transactionDate = const Value.absent(),
  });
  RegistersCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.lastSyncedAt = const Value.absent(),
    this.transactionDate = const Value.absent(),
  }) : name = Value(name);
  static Insertable<RegisterRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<DateTime>? lastSyncedAt,
    Expression<DateTime>? transactionDate,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (lastSyncedAt != null) 'last_synced_at': lastSyncedAt,
      if (transactionDate != null) 'transaction_date': transactionDate,
    });
  }

  RegistersCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<DateTime?>? lastSyncedAt,
    Value<DateTime?>? transactionDate,
  }) {
    return RegistersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      transactionDate: transactionDate ?? this.transactionDate,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (lastSyncedAt.present) {
      map['last_synced_at'] = Variable<DateTime>(lastSyncedAt.value);
    }
    if (transactionDate.present) {
      map['transaction_date'] = Variable<DateTime>(transactionDate.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RegistersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('transactionDate: $transactionDate')
          ..write(')'))
        .toString();
  }
}

class $GroupsTable extends Groups with TableInfo<$GroupsTable, GroupRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GroupsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _registerIdMeta = const VerificationMeta(
    'registerId',
  );
  @override
  late final GeneratedColumn<int> registerId = GeneratedColumn<int>(
    'register_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    registerId,
    name,
    latitude,
    longitude,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'groups';
  @override
  VerificationContext validateIntegrity(
    Insertable<GroupRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('register_id')) {
      context.handle(
        _registerIdMeta,
        registerId.isAcceptableOrUnknown(data['register_id']!, _registerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_registerIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GroupRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GroupRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      registerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}register_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      ),
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      ),
    );
  }

  @override
  $GroupsTable createAlias(String alias) {
    return $GroupsTable(attachedDatabase, alias);
  }
}

class GroupRow extends DataClass implements Insertable<GroupRow> {
  final int id;

  /// Which register this group came from. Groups are scoped to a register, so
  /// this is how a pull knows what to replace.
  final int registerId;
  final String name;

  /// Null for 69 of 70 groups in the live data — the map feature has no data
  /// behind it yet.
  final double? latitude;
  final double? longitude;
  const GroupRow({
    required this.id,
    required this.registerId,
    required this.name,
    this.latitude,
    this.longitude,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['register_id'] = Variable<int>(registerId);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || latitude != null) {
      map['latitude'] = Variable<double>(latitude);
    }
    if (!nullToAbsent || longitude != null) {
      map['longitude'] = Variable<double>(longitude);
    }
    return map;
  }

  GroupsCompanion toCompanion(bool nullToAbsent) {
    return GroupsCompanion(
      id: Value(id),
      registerId: Value(registerId),
      name: Value(name),
      latitude: latitude == null && nullToAbsent
          ? const Value.absent()
          : Value(latitude),
      longitude: longitude == null && nullToAbsent
          ? const Value.absent()
          : Value(longitude),
    );
  }

  factory GroupRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GroupRow(
      id: serializer.fromJson<int>(json['id']),
      registerId: serializer.fromJson<int>(json['registerId']),
      name: serializer.fromJson<String>(json['name']),
      latitude: serializer.fromJson<double?>(json['latitude']),
      longitude: serializer.fromJson<double?>(json['longitude']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'registerId': serializer.toJson<int>(registerId),
      'name': serializer.toJson<String>(name),
      'latitude': serializer.toJson<double?>(latitude),
      'longitude': serializer.toJson<double?>(longitude),
    };
  }

  GroupRow copyWith({
    int? id,
    int? registerId,
    String? name,
    Value<double?> latitude = const Value.absent(),
    Value<double?> longitude = const Value.absent(),
  }) => GroupRow(
    id: id ?? this.id,
    registerId: registerId ?? this.registerId,
    name: name ?? this.name,
    latitude: latitude.present ? latitude.value : this.latitude,
    longitude: longitude.present ? longitude.value : this.longitude,
  );
  GroupRow copyWithCompanion(GroupsCompanion data) {
    return GroupRow(
      id: data.id.present ? data.id.value : this.id,
      registerId: data.registerId.present
          ? data.registerId.value
          : this.registerId,
      name: data.name.present ? data.name.value : this.name,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GroupRow(')
          ..write('id: $id, ')
          ..write('registerId: $registerId, ')
          ..write('name: $name, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, registerId, name, latitude, longitude);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GroupRow &&
          other.id == this.id &&
          other.registerId == this.registerId &&
          other.name == this.name &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude);
}

class GroupsCompanion extends UpdateCompanion<GroupRow> {
  final Value<int> id;
  final Value<int> registerId;
  final Value<String> name;
  final Value<double?> latitude;
  final Value<double?> longitude;
  const GroupsCompanion({
    this.id = const Value.absent(),
    this.registerId = const Value.absent(),
    this.name = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
  });
  GroupsCompanion.insert({
    this.id = const Value.absent(),
    required int registerId,
    required String name,
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
  }) : registerId = Value(registerId),
       name = Value(name);
  static Insertable<GroupRow> custom({
    Expression<int>? id,
    Expression<int>? registerId,
    Expression<String>? name,
    Expression<double>? latitude,
    Expression<double>? longitude,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (registerId != null) 'register_id': registerId,
      if (name != null) 'name': name,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
    });
  }

  GroupsCompanion copyWith({
    Value<int>? id,
    Value<int>? registerId,
    Value<String>? name,
    Value<double?>? latitude,
    Value<double?>? longitude,
  }) {
    return GroupsCompanion(
      id: id ?? this.id,
      registerId: registerId ?? this.registerId,
      name: name ?? this.name,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (registerId.present) {
      map['register_id'] = Variable<int>(registerId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GroupsCompanion(')
          ..write('id: $id, ')
          ..write('registerId: $registerId, ')
          ..write('name: $name, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude')
          ..write(')'))
        .toString();
  }
}

class $MembersTable extends Members with TableInfo<$MembersTable, MemberRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MembersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<int> groupId = GeneratedColumn<int>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _registerIdMeta = const VerificationMeta(
    'registerId',
  );
  @override
  late final GeneratedColumn<int> registerId = GeneratedColumn<int>(
    'register_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contactNoMeta = const VerificationMeta(
    'contactNo',
  );
  @override
  late final GeneratedColumn<String> contactNo = GeneratedColumn<String>(
    'contact_no',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _presentAddressMeta = const VerificationMeta(
    'presentAddress',
  );
  @override
  late final GeneratedColumn<String> presentAddress = GeneratedColumn<String>(
    'present_address',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _showingComponentIdMeta =
      const VerificationMeta('showingComponentId');
  @override
  late final GeneratedColumn<int> showingComponentId = GeneratedColumn<int>(
    'showing_component_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _compulsorySummaryIdMeta =
      const VerificationMeta('compulsorySummaryId');
  @override
  late final GeneratedColumn<int> compulsorySummaryId = GeneratedColumn<int>(
    'compulsory_summary_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _compulsoryAmountMeta = const VerificationMeta(
    'compulsoryAmount',
  );
  @override
  late final GeneratedColumn<double> compulsoryAmount = GeneratedColumn<double>(
    'compulsory_amount',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _voluntarySummaryIdMeta =
      const VerificationMeta('voluntarySummaryId');
  @override
  late final GeneratedColumn<int> voluntarySummaryId = GeneratedColumn<int>(
    'voluntary_summary_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _voluntaryAmountMeta = const VerificationMeta(
    'voluntaryAmount',
  );
  @override
  late final GeneratedColumn<double> voluntaryAmount = GeneratedColumn<double>(
    'voluntary_amount',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    groupId,
    registerId,
    code,
    name,
    contactNo,
    presentAddress,
    latitude,
    longitude,
    showingComponentId,
    compulsorySummaryId,
    compulsoryAmount,
    voluntarySummaryId,
    voluntaryAmount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'members';
  @override
  VerificationContext validateIntegrity(
    Insertable<MemberRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('register_id')) {
      context.handle(
        _registerIdMeta,
        registerId.isAcceptableOrUnknown(data['register_id']!, _registerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_registerIdMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('contact_no')) {
      context.handle(
        _contactNoMeta,
        contactNo.isAcceptableOrUnknown(data['contact_no']!, _contactNoMeta),
      );
    }
    if (data.containsKey('present_address')) {
      context.handle(
        _presentAddressMeta,
        presentAddress.isAcceptableOrUnknown(
          data['present_address']!,
          _presentAddressMeta,
        ),
      );
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    }
    if (data.containsKey('showing_component_id')) {
      context.handle(
        _showingComponentIdMeta,
        showingComponentId.isAcceptableOrUnknown(
          data['showing_component_id']!,
          _showingComponentIdMeta,
        ),
      );
    }
    if (data.containsKey('compulsory_summary_id')) {
      context.handle(
        _compulsorySummaryIdMeta,
        compulsorySummaryId.isAcceptableOrUnknown(
          data['compulsory_summary_id']!,
          _compulsorySummaryIdMeta,
        ),
      );
    }
    if (data.containsKey('compulsory_amount')) {
      context.handle(
        _compulsoryAmountMeta,
        compulsoryAmount.isAcceptableOrUnknown(
          data['compulsory_amount']!,
          _compulsoryAmountMeta,
        ),
      );
    }
    if (data.containsKey('voluntary_summary_id')) {
      context.handle(
        _voluntarySummaryIdMeta,
        voluntarySummaryId.isAcceptableOrUnknown(
          data['voluntary_summary_id']!,
          _voluntarySummaryIdMeta,
        ),
      );
    }
    if (data.containsKey('voluntary_amount')) {
      context.handle(
        _voluntaryAmountMeta,
        voluntaryAmount.isAcceptableOrUnknown(
          data['voluntary_amount']!,
          _voluntaryAmountMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MemberRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MemberRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}group_id'],
      )!,
      registerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}register_id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      contactNo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contact_no'],
      ),
      presentAddress: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}present_address'],
      ),
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      ),
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      ),
      showingComponentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}showing_component_id'],
      ),
      compulsorySummaryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}compulsory_summary_id'],
      ),
      compulsoryAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}compulsory_amount'],
      ),
      voluntarySummaryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}voluntary_summary_id'],
      ),
      voluntaryAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}voluntary_amount'],
      ),
    );
  }

  @override
  $MembersTable createAlias(String alias) {
    return $MembersTable(attachedDatabase, alias);
  }
}

class MemberRow extends DataClass implements Insertable<MemberRow> {
  final int id;
  final int groupId;

  /// Denormalised from the group so the collection sheet and the search index
  /// can filter by register without a join.
  final int registerId;
  final String code;
  final String name;
  final String? contactNo;
  final String? presentAddress;

  /// Null for every member in the live export.
  final double? latitude;
  final double? longitude;
  final int? showingComponentId;
  final int? compulsorySummaryId;
  final double? compulsoryAmount;
  final int? voluntarySummaryId;
  final double? voluntaryAmount;
  const MemberRow({
    required this.id,
    required this.groupId,
    required this.registerId,
    required this.code,
    required this.name,
    this.contactNo,
    this.presentAddress,
    this.latitude,
    this.longitude,
    this.showingComponentId,
    this.compulsorySummaryId,
    this.compulsoryAmount,
    this.voluntarySummaryId,
    this.voluntaryAmount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['group_id'] = Variable<int>(groupId);
    map['register_id'] = Variable<int>(registerId);
    map['code'] = Variable<String>(code);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || contactNo != null) {
      map['contact_no'] = Variable<String>(contactNo);
    }
    if (!nullToAbsent || presentAddress != null) {
      map['present_address'] = Variable<String>(presentAddress);
    }
    if (!nullToAbsent || latitude != null) {
      map['latitude'] = Variable<double>(latitude);
    }
    if (!nullToAbsent || longitude != null) {
      map['longitude'] = Variable<double>(longitude);
    }
    if (!nullToAbsent || showingComponentId != null) {
      map['showing_component_id'] = Variable<int>(showingComponentId);
    }
    if (!nullToAbsent || compulsorySummaryId != null) {
      map['compulsory_summary_id'] = Variable<int>(compulsorySummaryId);
    }
    if (!nullToAbsent || compulsoryAmount != null) {
      map['compulsory_amount'] = Variable<double>(compulsoryAmount);
    }
    if (!nullToAbsent || voluntarySummaryId != null) {
      map['voluntary_summary_id'] = Variable<int>(voluntarySummaryId);
    }
    if (!nullToAbsent || voluntaryAmount != null) {
      map['voluntary_amount'] = Variable<double>(voluntaryAmount);
    }
    return map;
  }

  MembersCompanion toCompanion(bool nullToAbsent) {
    return MembersCompanion(
      id: Value(id),
      groupId: Value(groupId),
      registerId: Value(registerId),
      code: Value(code),
      name: Value(name),
      contactNo: contactNo == null && nullToAbsent
          ? const Value.absent()
          : Value(contactNo),
      presentAddress: presentAddress == null && nullToAbsent
          ? const Value.absent()
          : Value(presentAddress),
      latitude: latitude == null && nullToAbsent
          ? const Value.absent()
          : Value(latitude),
      longitude: longitude == null && nullToAbsent
          ? const Value.absent()
          : Value(longitude),
      showingComponentId: showingComponentId == null && nullToAbsent
          ? const Value.absent()
          : Value(showingComponentId),
      compulsorySummaryId: compulsorySummaryId == null && nullToAbsent
          ? const Value.absent()
          : Value(compulsorySummaryId),
      compulsoryAmount: compulsoryAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(compulsoryAmount),
      voluntarySummaryId: voluntarySummaryId == null && nullToAbsent
          ? const Value.absent()
          : Value(voluntarySummaryId),
      voluntaryAmount: voluntaryAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(voluntaryAmount),
    );
  }

  factory MemberRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MemberRow(
      id: serializer.fromJson<int>(json['id']),
      groupId: serializer.fromJson<int>(json['groupId']),
      registerId: serializer.fromJson<int>(json['registerId']),
      code: serializer.fromJson<String>(json['code']),
      name: serializer.fromJson<String>(json['name']),
      contactNo: serializer.fromJson<String?>(json['contactNo']),
      presentAddress: serializer.fromJson<String?>(json['presentAddress']),
      latitude: serializer.fromJson<double?>(json['latitude']),
      longitude: serializer.fromJson<double?>(json['longitude']),
      showingComponentId: serializer.fromJson<int?>(json['showingComponentId']),
      compulsorySummaryId: serializer.fromJson<int?>(
        json['compulsorySummaryId'],
      ),
      compulsoryAmount: serializer.fromJson<double?>(json['compulsoryAmount']),
      voluntarySummaryId: serializer.fromJson<int?>(json['voluntarySummaryId']),
      voluntaryAmount: serializer.fromJson<double?>(json['voluntaryAmount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'groupId': serializer.toJson<int>(groupId),
      'registerId': serializer.toJson<int>(registerId),
      'code': serializer.toJson<String>(code),
      'name': serializer.toJson<String>(name),
      'contactNo': serializer.toJson<String?>(contactNo),
      'presentAddress': serializer.toJson<String?>(presentAddress),
      'latitude': serializer.toJson<double?>(latitude),
      'longitude': serializer.toJson<double?>(longitude),
      'showingComponentId': serializer.toJson<int?>(showingComponentId),
      'compulsorySummaryId': serializer.toJson<int?>(compulsorySummaryId),
      'compulsoryAmount': serializer.toJson<double?>(compulsoryAmount),
      'voluntarySummaryId': serializer.toJson<int?>(voluntarySummaryId),
      'voluntaryAmount': serializer.toJson<double?>(voluntaryAmount),
    };
  }

  MemberRow copyWith({
    int? id,
    int? groupId,
    int? registerId,
    String? code,
    String? name,
    Value<String?> contactNo = const Value.absent(),
    Value<String?> presentAddress = const Value.absent(),
    Value<double?> latitude = const Value.absent(),
    Value<double?> longitude = const Value.absent(),
    Value<int?> showingComponentId = const Value.absent(),
    Value<int?> compulsorySummaryId = const Value.absent(),
    Value<double?> compulsoryAmount = const Value.absent(),
    Value<int?> voluntarySummaryId = const Value.absent(),
    Value<double?> voluntaryAmount = const Value.absent(),
  }) => MemberRow(
    id: id ?? this.id,
    groupId: groupId ?? this.groupId,
    registerId: registerId ?? this.registerId,
    code: code ?? this.code,
    name: name ?? this.name,
    contactNo: contactNo.present ? contactNo.value : this.contactNo,
    presentAddress: presentAddress.present
        ? presentAddress.value
        : this.presentAddress,
    latitude: latitude.present ? latitude.value : this.latitude,
    longitude: longitude.present ? longitude.value : this.longitude,
    showingComponentId: showingComponentId.present
        ? showingComponentId.value
        : this.showingComponentId,
    compulsorySummaryId: compulsorySummaryId.present
        ? compulsorySummaryId.value
        : this.compulsorySummaryId,
    compulsoryAmount: compulsoryAmount.present
        ? compulsoryAmount.value
        : this.compulsoryAmount,
    voluntarySummaryId: voluntarySummaryId.present
        ? voluntarySummaryId.value
        : this.voluntarySummaryId,
    voluntaryAmount: voluntaryAmount.present
        ? voluntaryAmount.value
        : this.voluntaryAmount,
  );
  MemberRow copyWithCompanion(MembersCompanion data) {
    return MemberRow(
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      registerId: data.registerId.present
          ? data.registerId.value
          : this.registerId,
      code: data.code.present ? data.code.value : this.code,
      name: data.name.present ? data.name.value : this.name,
      contactNo: data.contactNo.present ? data.contactNo.value : this.contactNo,
      presentAddress: data.presentAddress.present
          ? data.presentAddress.value
          : this.presentAddress,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      showingComponentId: data.showingComponentId.present
          ? data.showingComponentId.value
          : this.showingComponentId,
      compulsorySummaryId: data.compulsorySummaryId.present
          ? data.compulsorySummaryId.value
          : this.compulsorySummaryId,
      compulsoryAmount: data.compulsoryAmount.present
          ? data.compulsoryAmount.value
          : this.compulsoryAmount,
      voluntarySummaryId: data.voluntarySummaryId.present
          ? data.voluntarySummaryId.value
          : this.voluntarySummaryId,
      voluntaryAmount: data.voluntaryAmount.present
          ? data.voluntaryAmount.value
          : this.voluntaryAmount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MemberRow(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('registerId: $registerId, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('contactNo: $contactNo, ')
          ..write('presentAddress: $presentAddress, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('showingComponentId: $showingComponentId, ')
          ..write('compulsorySummaryId: $compulsorySummaryId, ')
          ..write('compulsoryAmount: $compulsoryAmount, ')
          ..write('voluntarySummaryId: $voluntarySummaryId, ')
          ..write('voluntaryAmount: $voluntaryAmount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    groupId,
    registerId,
    code,
    name,
    contactNo,
    presentAddress,
    latitude,
    longitude,
    showingComponentId,
    compulsorySummaryId,
    compulsoryAmount,
    voluntarySummaryId,
    voluntaryAmount,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MemberRow &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.registerId == this.registerId &&
          other.code == this.code &&
          other.name == this.name &&
          other.contactNo == this.contactNo &&
          other.presentAddress == this.presentAddress &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.showingComponentId == this.showingComponentId &&
          other.compulsorySummaryId == this.compulsorySummaryId &&
          other.compulsoryAmount == this.compulsoryAmount &&
          other.voluntarySummaryId == this.voluntarySummaryId &&
          other.voluntaryAmount == this.voluntaryAmount);
}

class MembersCompanion extends UpdateCompanion<MemberRow> {
  final Value<int> id;
  final Value<int> groupId;
  final Value<int> registerId;
  final Value<String> code;
  final Value<String> name;
  final Value<String?> contactNo;
  final Value<String?> presentAddress;
  final Value<double?> latitude;
  final Value<double?> longitude;
  final Value<int?> showingComponentId;
  final Value<int?> compulsorySummaryId;
  final Value<double?> compulsoryAmount;
  final Value<int?> voluntarySummaryId;
  final Value<double?> voluntaryAmount;
  const MembersCompanion({
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.registerId = const Value.absent(),
    this.code = const Value.absent(),
    this.name = const Value.absent(),
    this.contactNo = const Value.absent(),
    this.presentAddress = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.showingComponentId = const Value.absent(),
    this.compulsorySummaryId = const Value.absent(),
    this.compulsoryAmount = const Value.absent(),
    this.voluntarySummaryId = const Value.absent(),
    this.voluntaryAmount = const Value.absent(),
  });
  MembersCompanion.insert({
    this.id = const Value.absent(),
    required int groupId,
    required int registerId,
    required String code,
    required String name,
    this.contactNo = const Value.absent(),
    this.presentAddress = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.showingComponentId = const Value.absent(),
    this.compulsorySummaryId = const Value.absent(),
    this.compulsoryAmount = const Value.absent(),
    this.voluntarySummaryId = const Value.absent(),
    this.voluntaryAmount = const Value.absent(),
  }) : groupId = Value(groupId),
       registerId = Value(registerId),
       code = Value(code),
       name = Value(name);
  static Insertable<MemberRow> custom({
    Expression<int>? id,
    Expression<int>? groupId,
    Expression<int>? registerId,
    Expression<String>? code,
    Expression<String>? name,
    Expression<String>? contactNo,
    Expression<String>? presentAddress,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<int>? showingComponentId,
    Expression<int>? compulsorySummaryId,
    Expression<double>? compulsoryAmount,
    Expression<int>? voluntarySummaryId,
    Expression<double>? voluntaryAmount,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (registerId != null) 'register_id': registerId,
      if (code != null) 'code': code,
      if (name != null) 'name': name,
      if (contactNo != null) 'contact_no': contactNo,
      if (presentAddress != null) 'present_address': presentAddress,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (showingComponentId != null)
        'showing_component_id': showingComponentId,
      if (compulsorySummaryId != null)
        'compulsory_summary_id': compulsorySummaryId,
      if (compulsoryAmount != null) 'compulsory_amount': compulsoryAmount,
      if (voluntarySummaryId != null)
        'voluntary_summary_id': voluntarySummaryId,
      if (voluntaryAmount != null) 'voluntary_amount': voluntaryAmount,
    });
  }

  MembersCompanion copyWith({
    Value<int>? id,
    Value<int>? groupId,
    Value<int>? registerId,
    Value<String>? code,
    Value<String>? name,
    Value<String?>? contactNo,
    Value<String?>? presentAddress,
    Value<double?>? latitude,
    Value<double?>? longitude,
    Value<int?>? showingComponentId,
    Value<int?>? compulsorySummaryId,
    Value<double?>? compulsoryAmount,
    Value<int?>? voluntarySummaryId,
    Value<double?>? voluntaryAmount,
  }) {
    return MembersCompanion(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      registerId: registerId ?? this.registerId,
      code: code ?? this.code,
      name: name ?? this.name,
      contactNo: contactNo ?? this.contactNo,
      presentAddress: presentAddress ?? this.presentAddress,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      showingComponentId: showingComponentId ?? this.showingComponentId,
      compulsorySummaryId: compulsorySummaryId ?? this.compulsorySummaryId,
      compulsoryAmount: compulsoryAmount ?? this.compulsoryAmount,
      voluntarySummaryId: voluntarySummaryId ?? this.voluntarySummaryId,
      voluntaryAmount: voluntaryAmount ?? this.voluntaryAmount,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<int>(groupId.value);
    }
    if (registerId.present) {
      map['register_id'] = Variable<int>(registerId.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (contactNo.present) {
      map['contact_no'] = Variable<String>(contactNo.value);
    }
    if (presentAddress.present) {
      map['present_address'] = Variable<String>(presentAddress.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (showingComponentId.present) {
      map['showing_component_id'] = Variable<int>(showingComponentId.value);
    }
    if (compulsorySummaryId.present) {
      map['compulsory_summary_id'] = Variable<int>(compulsorySummaryId.value);
    }
    if (compulsoryAmount.present) {
      map['compulsory_amount'] = Variable<double>(compulsoryAmount.value);
    }
    if (voluntarySummaryId.present) {
      map['voluntary_summary_id'] = Variable<int>(voluntarySummaryId.value);
    }
    if (voluntaryAmount.present) {
      map['voluntary_amount'] = Variable<double>(voluntaryAmount.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MembersCompanion(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('registerId: $registerId, ')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('contactNo: $contactNo, ')
          ..write('presentAddress: $presentAddress, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('showingComponentId: $showingComponentId, ')
          ..write('compulsorySummaryId: $compulsorySummaryId, ')
          ..write('compulsoryAmount: $compulsoryAmount, ')
          ..write('voluntarySummaryId: $voluntarySummaryId, ')
          ..write('voluntaryAmount: $voluntaryAmount')
          ..write(')'))
        .toString();
  }
}

class $MemberLoansTable extends MemberLoans
    with TableInfo<$MemberLoansTable, MemberLoanRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MemberLoansTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _summaryIdMeta = const VerificationMeta(
    'summaryId',
  );
  @override
  late final GeneratedColumn<int> summaryId = GeneratedColumn<int>(
    'summary_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _memberIdMeta = const VerificationMeta(
    'memberId',
  );
  @override
  late final GeneratedColumn<int> memberId = GeneratedColumn<int>(
    'member_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _loanComponentIdMeta = const VerificationMeta(
    'loanComponentId',
  );
  @override
  late final GeneratedColumn<int> loanComponentId = GeneratedColumn<int>(
    'loan_component_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _componentMeta = const VerificationMeta(
    'component',
  );
  @override
  late final GeneratedColumn<String> component = GeneratedColumn<String>(
    'component',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dueMeta = const VerificationMeta('due');
  @override
  late final GeneratedColumn<double> due = GeneratedColumn<double>(
    'due',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetMeta = const VerificationMeta('target');
  @override
  late final GeneratedColumn<double> target = GeneratedColumn<double>(
    'target',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _realizableAmountMeta = const VerificationMeta(
    'realizableAmount',
  );
  @override
  late final GeneratedColumn<double> realizableAmount = GeneratedColumn<double>(
    'realizable_amount',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    summaryId,
    memberId,
    loanComponentId,
    component,
    due,
    target,
    realizableAmount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'member_loans';
  @override
  VerificationContext validateIntegrity(
    Insertable<MemberLoanRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('summary_id')) {
      context.handle(
        _summaryIdMeta,
        summaryId.isAcceptableOrUnknown(data['summary_id']!, _summaryIdMeta),
      );
    }
    if (data.containsKey('member_id')) {
      context.handle(
        _memberIdMeta,
        memberId.isAcceptableOrUnknown(data['member_id']!, _memberIdMeta),
      );
    } else if (isInserting) {
      context.missing(_memberIdMeta);
    }
    if (data.containsKey('loan_component_id')) {
      context.handle(
        _loanComponentIdMeta,
        loanComponentId.isAcceptableOrUnknown(
          data['loan_component_id']!,
          _loanComponentIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_loanComponentIdMeta);
    }
    if (data.containsKey('component')) {
      context.handle(
        _componentMeta,
        component.isAcceptableOrUnknown(data['component']!, _componentMeta),
      );
    } else if (isInserting) {
      context.missing(_componentMeta);
    }
    if (data.containsKey('due')) {
      context.handle(
        _dueMeta,
        due.isAcceptableOrUnknown(data['due']!, _dueMeta),
      );
    } else if (isInserting) {
      context.missing(_dueMeta);
    }
    if (data.containsKey('target')) {
      context.handle(
        _targetMeta,
        target.isAcceptableOrUnknown(data['target']!, _targetMeta),
      );
    }
    if (data.containsKey('realizable_amount')) {
      context.handle(
        _realizableAmountMeta,
        realizableAmount.isAcceptableOrUnknown(
          data['realizable_amount']!,
          _realizableAmountMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {summaryId};
  @override
  MemberLoanRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MemberLoanRow(
      summaryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}summary_id'],
      )!,
      memberId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}member_id'],
      )!,
      loanComponentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}loan_component_id'],
      )!,
      component: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}component'],
      )!,
      due: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}due'],
      )!,
      target: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}target'],
      ),
      realizableAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}realizable_amount'],
      ),
    );
  }

  @override
  $MemberLoansTable createAlias(String alias) {
    return $MemberLoansTable(attachedDatabase, alias);
  }
}

class MemberLoanRow extends DataClass implements Insertable<MemberLoanRow> {
  /// `summaryId` is unique across members in the live data, so it serves as the
  /// primary key directly. It is also the id the upload payload references.
  final int summaryId;
  final int memberId;
  final int loanComponentId;

  /// Pre-formatted display label, e.g. `G - 282.1 - Agrosor-TI46I7D`.
  final String component;

  /// The amount owed this cycle. **Always present** in the live data, which is
  /// why the collection sheet pre-fills from this rather than from [target].
  ///
  /// Can be negative: one loan in the sample sits at -2000, meaning the member
  /// has overpaid and holds a credit. The entry UI must not offer to "collect"
  /// a negative amount.
  final double due;

  /// Null for 95% of loans in the live data — not usable as a primary figure.
  final double? target;

  /// Null for 82% of loans.
  final double? realizableAmount;
  const MemberLoanRow({
    required this.summaryId,
    required this.memberId,
    required this.loanComponentId,
    required this.component,
    required this.due,
    this.target,
    this.realizableAmount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['summary_id'] = Variable<int>(summaryId);
    map['member_id'] = Variable<int>(memberId);
    map['loan_component_id'] = Variable<int>(loanComponentId);
    map['component'] = Variable<String>(component);
    map['due'] = Variable<double>(due);
    if (!nullToAbsent || target != null) {
      map['target'] = Variable<double>(target);
    }
    if (!nullToAbsent || realizableAmount != null) {
      map['realizable_amount'] = Variable<double>(realizableAmount);
    }
    return map;
  }

  MemberLoansCompanion toCompanion(bool nullToAbsent) {
    return MemberLoansCompanion(
      summaryId: Value(summaryId),
      memberId: Value(memberId),
      loanComponentId: Value(loanComponentId),
      component: Value(component),
      due: Value(due),
      target: target == null && nullToAbsent
          ? const Value.absent()
          : Value(target),
      realizableAmount: realizableAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(realizableAmount),
    );
  }

  factory MemberLoanRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MemberLoanRow(
      summaryId: serializer.fromJson<int>(json['summaryId']),
      memberId: serializer.fromJson<int>(json['memberId']),
      loanComponentId: serializer.fromJson<int>(json['loanComponentId']),
      component: serializer.fromJson<String>(json['component']),
      due: serializer.fromJson<double>(json['due']),
      target: serializer.fromJson<double?>(json['target']),
      realizableAmount: serializer.fromJson<double?>(json['realizableAmount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'summaryId': serializer.toJson<int>(summaryId),
      'memberId': serializer.toJson<int>(memberId),
      'loanComponentId': serializer.toJson<int>(loanComponentId),
      'component': serializer.toJson<String>(component),
      'due': serializer.toJson<double>(due),
      'target': serializer.toJson<double?>(target),
      'realizableAmount': serializer.toJson<double?>(realizableAmount),
    };
  }

  MemberLoanRow copyWith({
    int? summaryId,
    int? memberId,
    int? loanComponentId,
    String? component,
    double? due,
    Value<double?> target = const Value.absent(),
    Value<double?> realizableAmount = const Value.absent(),
  }) => MemberLoanRow(
    summaryId: summaryId ?? this.summaryId,
    memberId: memberId ?? this.memberId,
    loanComponentId: loanComponentId ?? this.loanComponentId,
    component: component ?? this.component,
    due: due ?? this.due,
    target: target.present ? target.value : this.target,
    realizableAmount: realizableAmount.present
        ? realizableAmount.value
        : this.realizableAmount,
  );
  MemberLoanRow copyWithCompanion(MemberLoansCompanion data) {
    return MemberLoanRow(
      summaryId: data.summaryId.present ? data.summaryId.value : this.summaryId,
      memberId: data.memberId.present ? data.memberId.value : this.memberId,
      loanComponentId: data.loanComponentId.present
          ? data.loanComponentId.value
          : this.loanComponentId,
      component: data.component.present ? data.component.value : this.component,
      due: data.due.present ? data.due.value : this.due,
      target: data.target.present ? data.target.value : this.target,
      realizableAmount: data.realizableAmount.present
          ? data.realizableAmount.value
          : this.realizableAmount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MemberLoanRow(')
          ..write('summaryId: $summaryId, ')
          ..write('memberId: $memberId, ')
          ..write('loanComponentId: $loanComponentId, ')
          ..write('component: $component, ')
          ..write('due: $due, ')
          ..write('target: $target, ')
          ..write('realizableAmount: $realizableAmount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    summaryId,
    memberId,
    loanComponentId,
    component,
    due,
    target,
    realizableAmount,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MemberLoanRow &&
          other.summaryId == this.summaryId &&
          other.memberId == this.memberId &&
          other.loanComponentId == this.loanComponentId &&
          other.component == this.component &&
          other.due == this.due &&
          other.target == this.target &&
          other.realizableAmount == this.realizableAmount);
}

class MemberLoansCompanion extends UpdateCompanion<MemberLoanRow> {
  final Value<int> summaryId;
  final Value<int> memberId;
  final Value<int> loanComponentId;
  final Value<String> component;
  final Value<double> due;
  final Value<double?> target;
  final Value<double?> realizableAmount;
  const MemberLoansCompanion({
    this.summaryId = const Value.absent(),
    this.memberId = const Value.absent(),
    this.loanComponentId = const Value.absent(),
    this.component = const Value.absent(),
    this.due = const Value.absent(),
    this.target = const Value.absent(),
    this.realizableAmount = const Value.absent(),
  });
  MemberLoansCompanion.insert({
    this.summaryId = const Value.absent(),
    required int memberId,
    required int loanComponentId,
    required String component,
    required double due,
    this.target = const Value.absent(),
    this.realizableAmount = const Value.absent(),
  }) : memberId = Value(memberId),
       loanComponentId = Value(loanComponentId),
       component = Value(component),
       due = Value(due);
  static Insertable<MemberLoanRow> custom({
    Expression<int>? summaryId,
    Expression<int>? memberId,
    Expression<int>? loanComponentId,
    Expression<String>? component,
    Expression<double>? due,
    Expression<double>? target,
    Expression<double>? realizableAmount,
  }) {
    return RawValuesInsertable({
      if (summaryId != null) 'summary_id': summaryId,
      if (memberId != null) 'member_id': memberId,
      if (loanComponentId != null) 'loan_component_id': loanComponentId,
      if (component != null) 'component': component,
      if (due != null) 'due': due,
      if (target != null) 'target': target,
      if (realizableAmount != null) 'realizable_amount': realizableAmount,
    });
  }

  MemberLoansCompanion copyWith({
    Value<int>? summaryId,
    Value<int>? memberId,
    Value<int>? loanComponentId,
    Value<String>? component,
    Value<double>? due,
    Value<double?>? target,
    Value<double?>? realizableAmount,
  }) {
    return MemberLoansCompanion(
      summaryId: summaryId ?? this.summaryId,
      memberId: memberId ?? this.memberId,
      loanComponentId: loanComponentId ?? this.loanComponentId,
      component: component ?? this.component,
      due: due ?? this.due,
      target: target ?? this.target,
      realizableAmount: realizableAmount ?? this.realizableAmount,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (summaryId.present) {
      map['summary_id'] = Variable<int>(summaryId.value);
    }
    if (memberId.present) {
      map['member_id'] = Variable<int>(memberId.value);
    }
    if (loanComponentId.present) {
      map['loan_component_id'] = Variable<int>(loanComponentId.value);
    }
    if (component.present) {
      map['component'] = Variable<String>(component.value);
    }
    if (due.present) {
      map['due'] = Variable<double>(due.value);
    }
    if (target.present) {
      map['target'] = Variable<double>(target.value);
    }
    if (realizableAmount.present) {
      map['realizable_amount'] = Variable<double>(realizableAmount.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MemberLoansCompanion(')
          ..write('summaryId: $summaryId, ')
          ..write('memberId: $memberId, ')
          ..write('loanComponentId: $loanComponentId, ')
          ..write('component: $component, ')
          ..write('due: $due, ')
          ..write('target: $target, ')
          ..write('realizableAmount: $realizableAmount')
          ..write(')'))
        .toString();
  }
}

class $TermSavingsTable extends TermSavings
    with TableInfo<$TermSavingsTable, TermSavingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TermSavingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _memberIdMeta = const VerificationMeta(
    'memberId',
  );
  @override
  late final GeneratedColumn<int> memberId = GeneratedColumn<int>(
    'member_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rawJsonMeta = const VerificationMeta(
    'rawJson',
  );
  @override
  late final GeneratedColumn<String> rawJson = GeneratedColumn<String>(
    'raw_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, memberId, rawJson];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'term_savings';
  @override
  VerificationContext validateIntegrity(
    Insertable<TermSavingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('member_id')) {
      context.handle(
        _memberIdMeta,
        memberId.isAcceptableOrUnknown(data['member_id']!, _memberIdMeta),
      );
    } else if (isInserting) {
      context.missing(_memberIdMeta);
    }
    if (data.containsKey('raw_json')) {
      context.handle(
        _rawJsonMeta,
        rawJson.isAcceptableOrUnknown(data['raw_json']!, _rawJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_rawJsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TermSavingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TermSavingRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      memberId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}member_id'],
      )!,
      rawJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raw_json'],
      )!,
    );
  }

  @override
  $TermSavingsTable createAlias(String alias) {
    return $TermSavingsTable(attachedDatabase, alias);
  }
}

class TermSavingRow extends DataClass implements Insertable<TermSavingRow> {
  final int id;
  final int memberId;
  final String rawJson;
  const TermSavingRow({
    required this.id,
    required this.memberId,
    required this.rawJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['member_id'] = Variable<int>(memberId);
    map['raw_json'] = Variable<String>(rawJson);
    return map;
  }

  TermSavingsCompanion toCompanion(bool nullToAbsent) {
    return TermSavingsCompanion(
      id: Value(id),
      memberId: Value(memberId),
      rawJson: Value(rawJson),
    );
  }

  factory TermSavingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TermSavingRow(
      id: serializer.fromJson<int>(json['id']),
      memberId: serializer.fromJson<int>(json['memberId']),
      rawJson: serializer.fromJson<String>(json['rawJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'memberId': serializer.toJson<int>(memberId),
      'rawJson': serializer.toJson<String>(rawJson),
    };
  }

  TermSavingRow copyWith({int? id, int? memberId, String? rawJson}) =>
      TermSavingRow(
        id: id ?? this.id,
        memberId: memberId ?? this.memberId,
        rawJson: rawJson ?? this.rawJson,
      );
  TermSavingRow copyWithCompanion(TermSavingsCompanion data) {
    return TermSavingRow(
      id: data.id.present ? data.id.value : this.id,
      memberId: data.memberId.present ? data.memberId.value : this.memberId,
      rawJson: data.rawJson.present ? data.rawJson.value : this.rawJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TermSavingRow(')
          ..write('id: $id, ')
          ..write('memberId: $memberId, ')
          ..write('rawJson: $rawJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, memberId, rawJson);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TermSavingRow &&
          other.id == this.id &&
          other.memberId == this.memberId &&
          other.rawJson == this.rawJson);
}

class TermSavingsCompanion extends UpdateCompanion<TermSavingRow> {
  final Value<int> id;
  final Value<int> memberId;
  final Value<String> rawJson;
  const TermSavingsCompanion({
    this.id = const Value.absent(),
    this.memberId = const Value.absent(),
    this.rawJson = const Value.absent(),
  });
  TermSavingsCompanion.insert({
    this.id = const Value.absent(),
    required int memberId,
    required String rawJson,
  }) : memberId = Value(memberId),
       rawJson = Value(rawJson);
  static Insertable<TermSavingRow> custom({
    Expression<int>? id,
    Expression<int>? memberId,
    Expression<String>? rawJson,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (memberId != null) 'member_id': memberId,
      if (rawJson != null) 'raw_json': rawJson,
    });
  }

  TermSavingsCompanion copyWith({
    Value<int>? id,
    Value<int>? memberId,
    Value<String>? rawJson,
  }) {
    return TermSavingsCompanion(
      id: id ?? this.id,
      memberId: memberId ?? this.memberId,
      rawJson: rawJson ?? this.rawJson,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (memberId.present) {
      map['member_id'] = Variable<int>(memberId.value);
    }
    if (rawJson.present) {
      map['raw_json'] = Variable<String>(rawJson.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TermSavingsCompanion(')
          ..write('id: $id, ')
          ..write('memberId: $memberId, ')
          ..write('rawJson: $rawJson')
          ..write(')'))
        .toString();
  }
}

class $MemberReportsTable extends MemberReports
    with TableInfo<$MemberReportsTable, MemberReportRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MemberReportsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _memberIdMeta = const VerificationMeta(
    'memberId',
  );
  @override
  late final GeneratedColumn<int> memberId = GeneratedColumn<int>(
    'member_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _receiptMeta = const VerificationMeta(
    'receipt',
  );
  @override
  late final GeneratedColumn<double> receipt = GeneratedColumn<double>(
    'receipt',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _paymentMeta = const VerificationMeta(
    'payment',
  );
  @override
  late final GeneratedColumn<double> payment = GeneratedColumn<double>(
    'payment',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _loanNoMeta = const VerificationMeta('loanNo');
  @override
  late final GeneratedColumn<String> loanNo = GeneratedColumn<String>(
    'loan_no',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _disburseDateMeta = const VerificationMeta(
    'disburseDate',
  );
  @override
  late final GeneratedColumn<DateTime> disburseDate = GeneratedColumn<DateTime>(
    'disburse_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _disbursePrincipleMeta = const VerificationMeta(
    'disbursePrinciple',
  );
  @override
  late final GeneratedColumn<double> disbursePrinciple =
      GeneratedColumn<double>(
        'disburse_principle',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _disburseServiceChargeMeta =
      const VerificationMeta('disburseServiceCharge');
  @override
  late final GeneratedColumn<double> disburseServiceCharge =
      GeneratedColumn<double>(
        'disburse_service_charge',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _principalRepaymentMeta =
      const VerificationMeta('principalRepayment');
  @override
  late final GeneratedColumn<double> principalRepayment =
      GeneratedColumn<double>(
        'principal_repayment',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _serviceChargeRepaymentMeta =
      const VerificationMeta('serviceChargeRepayment');
  @override
  late final GeneratedColumn<double> serviceChargeRepayment =
      GeneratedColumn<double>(
        'service_charge_repayment',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _installmentMeta = const VerificationMeta(
    'installment',
  );
  @override
  late final GeneratedColumn<double> installment = GeneratedColumn<double>(
    'installment',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _principalAmountMeta = const VerificationMeta(
    'principalAmount',
  );
  @override
  late final GeneratedColumn<double> principalAmount = GeneratedColumn<double>(
    'principal_amount',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serviceChargeMeta = const VerificationMeta(
    'serviceCharge',
  );
  @override
  late final GeneratedColumn<double> serviceCharge = GeneratedColumn<double>(
    'service_charge',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    memberId,
    date,
    receipt,
    payment,
    loanNo,
    disburseDate,
    disbursePrinciple,
    disburseServiceCharge,
    principalRepayment,
    serviceChargeRepayment,
    installment,
    principalAmount,
    serviceCharge,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'member_reports';
  @override
  VerificationContext validateIntegrity(
    Insertable<MemberReportRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('member_id')) {
      context.handle(
        _memberIdMeta,
        memberId.isAcceptableOrUnknown(data['member_id']!, _memberIdMeta),
      );
    } else if (isInserting) {
      context.missing(_memberIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    }
    if (data.containsKey('receipt')) {
      context.handle(
        _receiptMeta,
        receipt.isAcceptableOrUnknown(data['receipt']!, _receiptMeta),
      );
    }
    if (data.containsKey('payment')) {
      context.handle(
        _paymentMeta,
        payment.isAcceptableOrUnknown(data['payment']!, _paymentMeta),
      );
    }
    if (data.containsKey('loan_no')) {
      context.handle(
        _loanNoMeta,
        loanNo.isAcceptableOrUnknown(data['loan_no']!, _loanNoMeta),
      );
    }
    if (data.containsKey('disburse_date')) {
      context.handle(
        _disburseDateMeta,
        disburseDate.isAcceptableOrUnknown(
          data['disburse_date']!,
          _disburseDateMeta,
        ),
      );
    }
    if (data.containsKey('disburse_principle')) {
      context.handle(
        _disbursePrincipleMeta,
        disbursePrinciple.isAcceptableOrUnknown(
          data['disburse_principle']!,
          _disbursePrincipleMeta,
        ),
      );
    }
    if (data.containsKey('disburse_service_charge')) {
      context.handle(
        _disburseServiceChargeMeta,
        disburseServiceCharge.isAcceptableOrUnknown(
          data['disburse_service_charge']!,
          _disburseServiceChargeMeta,
        ),
      );
    }
    if (data.containsKey('principal_repayment')) {
      context.handle(
        _principalRepaymentMeta,
        principalRepayment.isAcceptableOrUnknown(
          data['principal_repayment']!,
          _principalRepaymentMeta,
        ),
      );
    }
    if (data.containsKey('service_charge_repayment')) {
      context.handle(
        _serviceChargeRepaymentMeta,
        serviceChargeRepayment.isAcceptableOrUnknown(
          data['service_charge_repayment']!,
          _serviceChargeRepaymentMeta,
        ),
      );
    }
    if (data.containsKey('installment')) {
      context.handle(
        _installmentMeta,
        installment.isAcceptableOrUnknown(
          data['installment']!,
          _installmentMeta,
        ),
      );
    }
    if (data.containsKey('principal_amount')) {
      context.handle(
        _principalAmountMeta,
        principalAmount.isAcceptableOrUnknown(
          data['principal_amount']!,
          _principalAmountMeta,
        ),
      );
    }
    if (data.containsKey('service_charge')) {
      context.handle(
        _serviceChargeMeta,
        serviceCharge.isAcceptableOrUnknown(
          data['service_charge']!,
          _serviceChargeMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MemberReportRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MemberReportRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      memberId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}member_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      ),
      receipt: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}receipt'],
      ),
      payment: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}payment'],
      ),
      loanNo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}loan_no'],
      ),
      disburseDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}disburse_date'],
      ),
      disbursePrinciple: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}disburse_principle'],
      ),
      disburseServiceCharge: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}disburse_service_charge'],
      ),
      principalRepayment: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}principal_repayment'],
      ),
      serviceChargeRepayment: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}service_charge_repayment'],
      ),
      installment: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}installment'],
      ),
      principalAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}principal_amount'],
      ),
      serviceCharge: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}service_charge'],
      ),
    );
  }

  @override
  $MemberReportsTable createAlias(String alias) {
    return $MemberReportsTable(attachedDatabase, alias);
  }
}

class MemberReportRow extends DataClass implements Insertable<MemberReportRow> {
  final int id;
  final int memberId;
  final DateTime? date;
  final double? receipt;
  final double? payment;
  final String? loanNo;
  final DateTime? disburseDate;
  final double? disbursePrinciple;
  final double? disburseServiceCharge;
  final double? principalRepayment;
  final double? serviceChargeRepayment;
  final double? installment;
  final double? principalAmount;
  final double? serviceCharge;
  const MemberReportRow({
    required this.id,
    required this.memberId,
    this.date,
    this.receipt,
    this.payment,
    this.loanNo,
    this.disburseDate,
    this.disbursePrinciple,
    this.disburseServiceCharge,
    this.principalRepayment,
    this.serviceChargeRepayment,
    this.installment,
    this.principalAmount,
    this.serviceCharge,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['member_id'] = Variable<int>(memberId);
    if (!nullToAbsent || date != null) {
      map['date'] = Variable<DateTime>(date);
    }
    if (!nullToAbsent || receipt != null) {
      map['receipt'] = Variable<double>(receipt);
    }
    if (!nullToAbsent || payment != null) {
      map['payment'] = Variable<double>(payment);
    }
    if (!nullToAbsent || loanNo != null) {
      map['loan_no'] = Variable<String>(loanNo);
    }
    if (!nullToAbsent || disburseDate != null) {
      map['disburse_date'] = Variable<DateTime>(disburseDate);
    }
    if (!nullToAbsent || disbursePrinciple != null) {
      map['disburse_principle'] = Variable<double>(disbursePrinciple);
    }
    if (!nullToAbsent || disburseServiceCharge != null) {
      map['disburse_service_charge'] = Variable<double>(disburseServiceCharge);
    }
    if (!nullToAbsent || principalRepayment != null) {
      map['principal_repayment'] = Variable<double>(principalRepayment);
    }
    if (!nullToAbsent || serviceChargeRepayment != null) {
      map['service_charge_repayment'] = Variable<double>(
        serviceChargeRepayment,
      );
    }
    if (!nullToAbsent || installment != null) {
      map['installment'] = Variable<double>(installment);
    }
    if (!nullToAbsent || principalAmount != null) {
      map['principal_amount'] = Variable<double>(principalAmount);
    }
    if (!nullToAbsent || serviceCharge != null) {
      map['service_charge'] = Variable<double>(serviceCharge);
    }
    return map;
  }

  MemberReportsCompanion toCompanion(bool nullToAbsent) {
    return MemberReportsCompanion(
      id: Value(id),
      memberId: Value(memberId),
      date: date == null && nullToAbsent ? const Value.absent() : Value(date),
      receipt: receipt == null && nullToAbsent
          ? const Value.absent()
          : Value(receipt),
      payment: payment == null && nullToAbsent
          ? const Value.absent()
          : Value(payment),
      loanNo: loanNo == null && nullToAbsent
          ? const Value.absent()
          : Value(loanNo),
      disburseDate: disburseDate == null && nullToAbsent
          ? const Value.absent()
          : Value(disburseDate),
      disbursePrinciple: disbursePrinciple == null && nullToAbsent
          ? const Value.absent()
          : Value(disbursePrinciple),
      disburseServiceCharge: disburseServiceCharge == null && nullToAbsent
          ? const Value.absent()
          : Value(disburseServiceCharge),
      principalRepayment: principalRepayment == null && nullToAbsent
          ? const Value.absent()
          : Value(principalRepayment),
      serviceChargeRepayment: serviceChargeRepayment == null && nullToAbsent
          ? const Value.absent()
          : Value(serviceChargeRepayment),
      installment: installment == null && nullToAbsent
          ? const Value.absent()
          : Value(installment),
      principalAmount: principalAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(principalAmount),
      serviceCharge: serviceCharge == null && nullToAbsent
          ? const Value.absent()
          : Value(serviceCharge),
    );
  }

  factory MemberReportRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MemberReportRow(
      id: serializer.fromJson<int>(json['id']),
      memberId: serializer.fromJson<int>(json['memberId']),
      date: serializer.fromJson<DateTime?>(json['date']),
      receipt: serializer.fromJson<double?>(json['receipt']),
      payment: serializer.fromJson<double?>(json['payment']),
      loanNo: serializer.fromJson<String?>(json['loanNo']),
      disburseDate: serializer.fromJson<DateTime?>(json['disburseDate']),
      disbursePrinciple: serializer.fromJson<double?>(
        json['disbursePrinciple'],
      ),
      disburseServiceCharge: serializer.fromJson<double?>(
        json['disburseServiceCharge'],
      ),
      principalRepayment: serializer.fromJson<double?>(
        json['principalRepayment'],
      ),
      serviceChargeRepayment: serializer.fromJson<double?>(
        json['serviceChargeRepayment'],
      ),
      installment: serializer.fromJson<double?>(json['installment']),
      principalAmount: serializer.fromJson<double?>(json['principalAmount']),
      serviceCharge: serializer.fromJson<double?>(json['serviceCharge']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'memberId': serializer.toJson<int>(memberId),
      'date': serializer.toJson<DateTime?>(date),
      'receipt': serializer.toJson<double?>(receipt),
      'payment': serializer.toJson<double?>(payment),
      'loanNo': serializer.toJson<String?>(loanNo),
      'disburseDate': serializer.toJson<DateTime?>(disburseDate),
      'disbursePrinciple': serializer.toJson<double?>(disbursePrinciple),
      'disburseServiceCharge': serializer.toJson<double?>(
        disburseServiceCharge,
      ),
      'principalRepayment': serializer.toJson<double?>(principalRepayment),
      'serviceChargeRepayment': serializer.toJson<double?>(
        serviceChargeRepayment,
      ),
      'installment': serializer.toJson<double?>(installment),
      'principalAmount': serializer.toJson<double?>(principalAmount),
      'serviceCharge': serializer.toJson<double?>(serviceCharge),
    };
  }

  MemberReportRow copyWith({
    int? id,
    int? memberId,
    Value<DateTime?> date = const Value.absent(),
    Value<double?> receipt = const Value.absent(),
    Value<double?> payment = const Value.absent(),
    Value<String?> loanNo = const Value.absent(),
    Value<DateTime?> disburseDate = const Value.absent(),
    Value<double?> disbursePrinciple = const Value.absent(),
    Value<double?> disburseServiceCharge = const Value.absent(),
    Value<double?> principalRepayment = const Value.absent(),
    Value<double?> serviceChargeRepayment = const Value.absent(),
    Value<double?> installment = const Value.absent(),
    Value<double?> principalAmount = const Value.absent(),
    Value<double?> serviceCharge = const Value.absent(),
  }) => MemberReportRow(
    id: id ?? this.id,
    memberId: memberId ?? this.memberId,
    date: date.present ? date.value : this.date,
    receipt: receipt.present ? receipt.value : this.receipt,
    payment: payment.present ? payment.value : this.payment,
    loanNo: loanNo.present ? loanNo.value : this.loanNo,
    disburseDate: disburseDate.present ? disburseDate.value : this.disburseDate,
    disbursePrinciple: disbursePrinciple.present
        ? disbursePrinciple.value
        : this.disbursePrinciple,
    disburseServiceCharge: disburseServiceCharge.present
        ? disburseServiceCharge.value
        : this.disburseServiceCharge,
    principalRepayment: principalRepayment.present
        ? principalRepayment.value
        : this.principalRepayment,
    serviceChargeRepayment: serviceChargeRepayment.present
        ? serviceChargeRepayment.value
        : this.serviceChargeRepayment,
    installment: installment.present ? installment.value : this.installment,
    principalAmount: principalAmount.present
        ? principalAmount.value
        : this.principalAmount,
    serviceCharge: serviceCharge.present
        ? serviceCharge.value
        : this.serviceCharge,
  );
  MemberReportRow copyWithCompanion(MemberReportsCompanion data) {
    return MemberReportRow(
      id: data.id.present ? data.id.value : this.id,
      memberId: data.memberId.present ? data.memberId.value : this.memberId,
      date: data.date.present ? data.date.value : this.date,
      receipt: data.receipt.present ? data.receipt.value : this.receipt,
      payment: data.payment.present ? data.payment.value : this.payment,
      loanNo: data.loanNo.present ? data.loanNo.value : this.loanNo,
      disburseDate: data.disburseDate.present
          ? data.disburseDate.value
          : this.disburseDate,
      disbursePrinciple: data.disbursePrinciple.present
          ? data.disbursePrinciple.value
          : this.disbursePrinciple,
      disburseServiceCharge: data.disburseServiceCharge.present
          ? data.disburseServiceCharge.value
          : this.disburseServiceCharge,
      principalRepayment: data.principalRepayment.present
          ? data.principalRepayment.value
          : this.principalRepayment,
      serviceChargeRepayment: data.serviceChargeRepayment.present
          ? data.serviceChargeRepayment.value
          : this.serviceChargeRepayment,
      installment: data.installment.present
          ? data.installment.value
          : this.installment,
      principalAmount: data.principalAmount.present
          ? data.principalAmount.value
          : this.principalAmount,
      serviceCharge: data.serviceCharge.present
          ? data.serviceCharge.value
          : this.serviceCharge,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MemberReportRow(')
          ..write('id: $id, ')
          ..write('memberId: $memberId, ')
          ..write('date: $date, ')
          ..write('receipt: $receipt, ')
          ..write('payment: $payment, ')
          ..write('loanNo: $loanNo, ')
          ..write('disburseDate: $disburseDate, ')
          ..write('disbursePrinciple: $disbursePrinciple, ')
          ..write('disburseServiceCharge: $disburseServiceCharge, ')
          ..write('principalRepayment: $principalRepayment, ')
          ..write('serviceChargeRepayment: $serviceChargeRepayment, ')
          ..write('installment: $installment, ')
          ..write('principalAmount: $principalAmount, ')
          ..write('serviceCharge: $serviceCharge')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    memberId,
    date,
    receipt,
    payment,
    loanNo,
    disburseDate,
    disbursePrinciple,
    disburseServiceCharge,
    principalRepayment,
    serviceChargeRepayment,
    installment,
    principalAmount,
    serviceCharge,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MemberReportRow &&
          other.id == this.id &&
          other.memberId == this.memberId &&
          other.date == this.date &&
          other.receipt == this.receipt &&
          other.payment == this.payment &&
          other.loanNo == this.loanNo &&
          other.disburseDate == this.disburseDate &&
          other.disbursePrinciple == this.disbursePrinciple &&
          other.disburseServiceCharge == this.disburseServiceCharge &&
          other.principalRepayment == this.principalRepayment &&
          other.serviceChargeRepayment == this.serviceChargeRepayment &&
          other.installment == this.installment &&
          other.principalAmount == this.principalAmount &&
          other.serviceCharge == this.serviceCharge);
}

class MemberReportsCompanion extends UpdateCompanion<MemberReportRow> {
  final Value<int> id;
  final Value<int> memberId;
  final Value<DateTime?> date;
  final Value<double?> receipt;
  final Value<double?> payment;
  final Value<String?> loanNo;
  final Value<DateTime?> disburseDate;
  final Value<double?> disbursePrinciple;
  final Value<double?> disburseServiceCharge;
  final Value<double?> principalRepayment;
  final Value<double?> serviceChargeRepayment;
  final Value<double?> installment;
  final Value<double?> principalAmount;
  final Value<double?> serviceCharge;
  const MemberReportsCompanion({
    this.id = const Value.absent(),
    this.memberId = const Value.absent(),
    this.date = const Value.absent(),
    this.receipt = const Value.absent(),
    this.payment = const Value.absent(),
    this.loanNo = const Value.absent(),
    this.disburseDate = const Value.absent(),
    this.disbursePrinciple = const Value.absent(),
    this.disburseServiceCharge = const Value.absent(),
    this.principalRepayment = const Value.absent(),
    this.serviceChargeRepayment = const Value.absent(),
    this.installment = const Value.absent(),
    this.principalAmount = const Value.absent(),
    this.serviceCharge = const Value.absent(),
  });
  MemberReportsCompanion.insert({
    this.id = const Value.absent(),
    required int memberId,
    this.date = const Value.absent(),
    this.receipt = const Value.absent(),
    this.payment = const Value.absent(),
    this.loanNo = const Value.absent(),
    this.disburseDate = const Value.absent(),
    this.disbursePrinciple = const Value.absent(),
    this.disburseServiceCharge = const Value.absent(),
    this.principalRepayment = const Value.absent(),
    this.serviceChargeRepayment = const Value.absent(),
    this.installment = const Value.absent(),
    this.principalAmount = const Value.absent(),
    this.serviceCharge = const Value.absent(),
  }) : memberId = Value(memberId);
  static Insertable<MemberReportRow> custom({
    Expression<int>? id,
    Expression<int>? memberId,
    Expression<DateTime>? date,
    Expression<double>? receipt,
    Expression<double>? payment,
    Expression<String>? loanNo,
    Expression<DateTime>? disburseDate,
    Expression<double>? disbursePrinciple,
    Expression<double>? disburseServiceCharge,
    Expression<double>? principalRepayment,
    Expression<double>? serviceChargeRepayment,
    Expression<double>? installment,
    Expression<double>? principalAmount,
    Expression<double>? serviceCharge,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (memberId != null) 'member_id': memberId,
      if (date != null) 'date': date,
      if (receipt != null) 'receipt': receipt,
      if (payment != null) 'payment': payment,
      if (loanNo != null) 'loan_no': loanNo,
      if (disburseDate != null) 'disburse_date': disburseDate,
      if (disbursePrinciple != null) 'disburse_principle': disbursePrinciple,
      if (disburseServiceCharge != null)
        'disburse_service_charge': disburseServiceCharge,
      if (principalRepayment != null) 'principal_repayment': principalRepayment,
      if (serviceChargeRepayment != null)
        'service_charge_repayment': serviceChargeRepayment,
      if (installment != null) 'installment': installment,
      if (principalAmount != null) 'principal_amount': principalAmount,
      if (serviceCharge != null) 'service_charge': serviceCharge,
    });
  }

  MemberReportsCompanion copyWith({
    Value<int>? id,
    Value<int>? memberId,
    Value<DateTime?>? date,
    Value<double?>? receipt,
    Value<double?>? payment,
    Value<String?>? loanNo,
    Value<DateTime?>? disburseDate,
    Value<double?>? disbursePrinciple,
    Value<double?>? disburseServiceCharge,
    Value<double?>? principalRepayment,
    Value<double?>? serviceChargeRepayment,
    Value<double?>? installment,
    Value<double?>? principalAmount,
    Value<double?>? serviceCharge,
  }) {
    return MemberReportsCompanion(
      id: id ?? this.id,
      memberId: memberId ?? this.memberId,
      date: date ?? this.date,
      receipt: receipt ?? this.receipt,
      payment: payment ?? this.payment,
      loanNo: loanNo ?? this.loanNo,
      disburseDate: disburseDate ?? this.disburseDate,
      disbursePrinciple: disbursePrinciple ?? this.disbursePrinciple,
      disburseServiceCharge:
          disburseServiceCharge ?? this.disburseServiceCharge,
      principalRepayment: principalRepayment ?? this.principalRepayment,
      serviceChargeRepayment:
          serviceChargeRepayment ?? this.serviceChargeRepayment,
      installment: installment ?? this.installment,
      principalAmount: principalAmount ?? this.principalAmount,
      serviceCharge: serviceCharge ?? this.serviceCharge,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (memberId.present) {
      map['member_id'] = Variable<int>(memberId.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (receipt.present) {
      map['receipt'] = Variable<double>(receipt.value);
    }
    if (payment.present) {
      map['payment'] = Variable<double>(payment.value);
    }
    if (loanNo.present) {
      map['loan_no'] = Variable<String>(loanNo.value);
    }
    if (disburseDate.present) {
      map['disburse_date'] = Variable<DateTime>(disburseDate.value);
    }
    if (disbursePrinciple.present) {
      map['disburse_principle'] = Variable<double>(disbursePrinciple.value);
    }
    if (disburseServiceCharge.present) {
      map['disburse_service_charge'] = Variable<double>(
        disburseServiceCharge.value,
      );
    }
    if (principalRepayment.present) {
      map['principal_repayment'] = Variable<double>(principalRepayment.value);
    }
    if (serviceChargeRepayment.present) {
      map['service_charge_repayment'] = Variable<double>(
        serviceChargeRepayment.value,
      );
    }
    if (installment.present) {
      map['installment'] = Variable<double>(installment.value);
    }
    if (principalAmount.present) {
      map['principal_amount'] = Variable<double>(principalAmount.value);
    }
    if (serviceCharge.present) {
      map['service_charge'] = Variable<double>(serviceCharge.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MemberReportsCompanion(')
          ..write('id: $id, ')
          ..write('memberId: $memberId, ')
          ..write('date: $date, ')
          ..write('receipt: $receipt, ')
          ..write('payment: $payment, ')
          ..write('loanNo: $loanNo, ')
          ..write('disburseDate: $disburseDate, ')
          ..write('disbursePrinciple: $disbursePrinciple, ')
          ..write('disburseServiceCharge: $disburseServiceCharge, ')
          ..write('principalRepayment: $principalRepayment, ')
          ..write('serviceChargeRepayment: $serviceChargeRepayment, ')
          ..write('installment: $installment, ')
          ..write('principalAmount: $principalAmount, ')
          ..write('serviceCharge: $serviceCharge')
          ..write(')'))
        .toString();
  }
}

class $LoanComponentsTable extends LoanComponents
    with TableInfo<$LoanComponentsTable, LoanComponentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LoanComponentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _paymentFrequencyMeta = const VerificationMeta(
    'paymentFrequency',
  );
  @override
  late final GeneratedColumn<String> paymentFrequency = GeneratedColumn<String>(
    'payment_frequency',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _minimumLimitMeta = const VerificationMeta(
    'minimumLimit',
  );
  @override
  late final GeneratedColumn<double> minimumLimit = GeneratedColumn<double>(
    'minimum_limit',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _maximumLimitMeta = const VerificationMeta(
    'maximumLimit',
  );
  @override
  late final GeneratedColumn<double> maximumLimit = GeneratedColumn<double>(
    'maximum_limit',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _loanTypeMeta = const VerificationMeta(
    'loanType',
  );
  @override
  late final GeneratedColumn<String> loanType = GeneratedColumn<String>(
    'loan_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    paymentFrequency,
    minimumLimit,
    maximumLimit,
    loanType,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'loan_components';
  @override
  VerificationContext validateIntegrity(
    Insertable<LoanComponentRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('payment_frequency')) {
      context.handle(
        _paymentFrequencyMeta,
        paymentFrequency.isAcceptableOrUnknown(
          data['payment_frequency']!,
          _paymentFrequencyMeta,
        ),
      );
    }
    if (data.containsKey('minimum_limit')) {
      context.handle(
        _minimumLimitMeta,
        minimumLimit.isAcceptableOrUnknown(
          data['minimum_limit']!,
          _minimumLimitMeta,
        ),
      );
    }
    if (data.containsKey('maximum_limit')) {
      context.handle(
        _maximumLimitMeta,
        maximumLimit.isAcceptableOrUnknown(
          data['maximum_limit']!,
          _maximumLimitMeta,
        ),
      );
    }
    if (data.containsKey('loan_type')) {
      context.handle(
        _loanTypeMeta,
        loanType.isAcceptableOrUnknown(data['loan_type']!, _loanTypeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LoanComponentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LoanComponentRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      paymentFrequency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payment_frequency'],
      ),
      minimumLimit: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}minimum_limit'],
      ),
      maximumLimit: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}maximum_limit'],
      ),
      loanType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}loan_type'],
      ),
    );
  }

  @override
  $LoanComponentsTable createAlias(String alias) {
    return $LoanComponentsTable(attachedDatabase, alias);
  }
}

class LoanComponentRow extends DataClass
    implements Insertable<LoanComponentRow> {
  final int id;
  final String name;

  /// Observed values: W (weekly), M (monthly), B, S.
  final String? paymentFrequency;

  /// The proposal amount band enforced by the loan-proposal form. Both are
  /// always present in the live data.
  final double? minimumLimit;
  final double? maximumLimit;

  /// Observed values: G (group), P (personal).
  final String? loanType;
  const LoanComponentRow({
    required this.id,
    required this.name,
    this.paymentFrequency,
    this.minimumLimit,
    this.maximumLimit,
    this.loanType,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || paymentFrequency != null) {
      map['payment_frequency'] = Variable<String>(paymentFrequency);
    }
    if (!nullToAbsent || minimumLimit != null) {
      map['minimum_limit'] = Variable<double>(minimumLimit);
    }
    if (!nullToAbsent || maximumLimit != null) {
      map['maximum_limit'] = Variable<double>(maximumLimit);
    }
    if (!nullToAbsent || loanType != null) {
      map['loan_type'] = Variable<String>(loanType);
    }
    return map;
  }

  LoanComponentsCompanion toCompanion(bool nullToAbsent) {
    return LoanComponentsCompanion(
      id: Value(id),
      name: Value(name),
      paymentFrequency: paymentFrequency == null && nullToAbsent
          ? const Value.absent()
          : Value(paymentFrequency),
      minimumLimit: minimumLimit == null && nullToAbsent
          ? const Value.absent()
          : Value(minimumLimit),
      maximumLimit: maximumLimit == null && nullToAbsent
          ? const Value.absent()
          : Value(maximumLimit),
      loanType: loanType == null && nullToAbsent
          ? const Value.absent()
          : Value(loanType),
    );
  }

  factory LoanComponentRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LoanComponentRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      paymentFrequency: serializer.fromJson<String?>(json['paymentFrequency']),
      minimumLimit: serializer.fromJson<double?>(json['minimumLimit']),
      maximumLimit: serializer.fromJson<double?>(json['maximumLimit']),
      loanType: serializer.fromJson<String?>(json['loanType']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'paymentFrequency': serializer.toJson<String?>(paymentFrequency),
      'minimumLimit': serializer.toJson<double?>(minimumLimit),
      'maximumLimit': serializer.toJson<double?>(maximumLimit),
      'loanType': serializer.toJson<String?>(loanType),
    };
  }

  LoanComponentRow copyWith({
    int? id,
    String? name,
    Value<String?> paymentFrequency = const Value.absent(),
    Value<double?> minimumLimit = const Value.absent(),
    Value<double?> maximumLimit = const Value.absent(),
    Value<String?> loanType = const Value.absent(),
  }) => LoanComponentRow(
    id: id ?? this.id,
    name: name ?? this.name,
    paymentFrequency: paymentFrequency.present
        ? paymentFrequency.value
        : this.paymentFrequency,
    minimumLimit: minimumLimit.present ? minimumLimit.value : this.minimumLimit,
    maximumLimit: maximumLimit.present ? maximumLimit.value : this.maximumLimit,
    loanType: loanType.present ? loanType.value : this.loanType,
  );
  LoanComponentRow copyWithCompanion(LoanComponentsCompanion data) {
    return LoanComponentRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      paymentFrequency: data.paymentFrequency.present
          ? data.paymentFrequency.value
          : this.paymentFrequency,
      minimumLimit: data.minimumLimit.present
          ? data.minimumLimit.value
          : this.minimumLimit,
      maximumLimit: data.maximumLimit.present
          ? data.maximumLimit.value
          : this.maximumLimit,
      loanType: data.loanType.present ? data.loanType.value : this.loanType,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LoanComponentRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('paymentFrequency: $paymentFrequency, ')
          ..write('minimumLimit: $minimumLimit, ')
          ..write('maximumLimit: $maximumLimit, ')
          ..write('loanType: $loanType')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    paymentFrequency,
    minimumLimit,
    maximumLimit,
    loanType,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LoanComponentRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.paymentFrequency == this.paymentFrequency &&
          other.minimumLimit == this.minimumLimit &&
          other.maximumLimit == this.maximumLimit &&
          other.loanType == this.loanType);
}

class LoanComponentsCompanion extends UpdateCompanion<LoanComponentRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<String?> paymentFrequency;
  final Value<double?> minimumLimit;
  final Value<double?> maximumLimit;
  final Value<String?> loanType;
  const LoanComponentsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.paymentFrequency = const Value.absent(),
    this.minimumLimit = const Value.absent(),
    this.maximumLimit = const Value.absent(),
    this.loanType = const Value.absent(),
  });
  LoanComponentsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.paymentFrequency = const Value.absent(),
    this.minimumLimit = const Value.absent(),
    this.maximumLimit = const Value.absent(),
    this.loanType = const Value.absent(),
  }) : name = Value(name);
  static Insertable<LoanComponentRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? paymentFrequency,
    Expression<double>? minimumLimit,
    Expression<double>? maximumLimit,
    Expression<String>? loanType,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (paymentFrequency != null) 'payment_frequency': paymentFrequency,
      if (minimumLimit != null) 'minimum_limit': minimumLimit,
      if (maximumLimit != null) 'maximum_limit': maximumLimit,
      if (loanType != null) 'loan_type': loanType,
    });
  }

  LoanComponentsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String?>? paymentFrequency,
    Value<double?>? minimumLimit,
    Value<double?>? maximumLimit,
    Value<String?>? loanType,
  }) {
    return LoanComponentsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      paymentFrequency: paymentFrequency ?? this.paymentFrequency,
      minimumLimit: minimumLimit ?? this.minimumLimit,
      maximumLimit: maximumLimit ?? this.maximumLimit,
      loanType: loanType ?? this.loanType,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (paymentFrequency.present) {
      map['payment_frequency'] = Variable<String>(paymentFrequency.value);
    }
    if (minimumLimit.present) {
      map['minimum_limit'] = Variable<double>(minimumLimit.value);
    }
    if (maximumLimit.present) {
      map['maximum_limit'] = Variable<double>(maximumLimit.value);
    }
    if (loanType.present) {
      map['loan_type'] = Variable<String>(loanType.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LoanComponentsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('paymentFrequency: $paymentFrequency, ')
          ..write('minimumLimit: $minimumLimit, ')
          ..write('maximumLimit: $maximumLimit, ')
          ..write('loanType: $loanType')
          ..write(')'))
        .toString();
  }
}

class $LoanPurposesTable extends LoanPurposes
    with TableInfo<$LoanPurposesTable, LoanPurposeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LoanPurposesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'loan_purposes';
  @override
  VerificationContext validateIntegrity(
    Insertable<LoanPurposeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LoanPurposeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LoanPurposeRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
    );
  }

  @override
  $LoanPurposesTable createAlias(String alias) {
    return $LoanPurposesTable(attachedDatabase, alias);
  }
}

class LoanPurposeRow extends DataClass implements Insertable<LoanPurposeRow> {
  final int id;
  final String name;
  const LoanPurposeRow({required this.id, required this.name});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    return map;
  }

  LoanPurposesCompanion toCompanion(bool nullToAbsent) {
    return LoanPurposesCompanion(id: Value(id), name: Value(name));
  }

  factory LoanPurposeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LoanPurposeRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
    };
  }

  LoanPurposeRow copyWith({int? id, String? name}) =>
      LoanPurposeRow(id: id ?? this.id, name: name ?? this.name);
  LoanPurposeRow copyWithCompanion(LoanPurposesCompanion data) {
    return LoanPurposeRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LoanPurposeRow(')
          ..write('id: $id, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LoanPurposeRow &&
          other.id == this.id &&
          other.name == this.name);
}

class LoanPurposesCompanion extends UpdateCompanion<LoanPurposeRow> {
  final Value<int> id;
  final Value<String> name;
  const LoanPurposesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
  });
  LoanPurposesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
  }) : name = Value(name);
  static Insertable<LoanPurposeRow> custom({
    Expression<int>? id,
    Expression<String>? name,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
    });
  }

  LoanPurposesCompanion copyWith({Value<int>? id, Value<String>? name}) {
    return LoanPurposesCompanion(id: id ?? this.id, name: name ?? this.name);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LoanPurposesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }
}

class $OutboxEntriesTable extends OutboxEntries
    with TableInfo<$OutboxEntriesTable, OutboxRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<OutboxType, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<OutboxType>($OutboxEntriesTable.$convertertype);
  @override
  late final GeneratedColumnWithTypeConverter<OutboxStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('pending'),
      ).withConverter<OutboxStatus>($OutboxEntriesTable.$converterstatus);
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idempotencyKeyMeta = const VerificationMeta(
    'idempotencyKey',
  );
  @override
  late final GeneratedColumn<String> idempotencyKey = GeneratedColumn<String>(
    'idempotency_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _workingDateMeta = const VerificationMeta(
    'workingDate',
  );
  @override
  late final GeneratedColumn<DateTime> workingDate = GeneratedColumn<DateTime>(
    'working_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    type,
    status,
    payloadJson,
    idempotencyKey,
    attempts,
    lastError,
    createdAt,
    workingDate,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutboxRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('idempotency_key')) {
      context.handle(
        _idempotencyKeyMeta,
        idempotencyKey.isAcceptableOrUnknown(
          data['idempotency_key']!,
          _idempotencyKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_idempotencyKeyMeta);
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('working_date')) {
      context.handle(
        _workingDateMeta,
        workingDate.isAcceptableOrUnknown(
          data['working_date']!,
          _workingDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workingDateMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OutboxRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      type: $OutboxEntriesTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      status: $OutboxEntriesTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      idempotencyKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}idempotency_key'],
      )!,
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      workingDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}working_date'],
      )!,
    );
  }

  @override
  $OutboxEntriesTable createAlias(String alias) {
    return $OutboxEntriesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<OutboxType, String, String> $convertertype =
      const EnumNameConverter<OutboxType>(OutboxType.values);
  static JsonTypeConverter2<OutboxStatus, String, String> $converterstatus =
      const EnumNameConverter<OutboxStatus>(OutboxStatus.values);
}

class OutboxRow extends DataClass implements Insertable<OutboxRow> {
  final int id;
  final OutboxType type;
  final OutboxStatus status;

  /// The exact request body, built at save time.
  ///
  /// Serialised up front rather than rebuilt at upload time so that a payload
  /// always reflects the data as it was when the officer recorded it — a later
  /// sync must not silently pick up a changed due amount.
  final String payloadJson;

  /// Stable per entry and preserved across retries, so a request that timed out
  /// after the server committed it cannot be applied twice.
  ///
  /// The API has no documented idempotency support, so this is currently
  /// client-side bookkeeping — raise it with the vendor alongside the missing
  /// upload route.
  final String idempotencyKey;
  final int attempts;
  final String? lastError;
  final DateTime createdAt;

  /// The working date the officer had set — not the device clock at save time.
  final DateTime workingDate;
  const OutboxRow({
    required this.id,
    required this.type,
    required this.status,
    required this.payloadJson,
    required this.idempotencyKey,
    required this.attempts,
    this.lastError,
    required this.createdAt,
    required this.workingDate,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    {
      map['type'] = Variable<String>(
        $OutboxEntriesTable.$convertertype.toSql(type),
      );
    }
    {
      map['status'] = Variable<String>(
        $OutboxEntriesTable.$converterstatus.toSql(status),
      );
    }
    map['payload_json'] = Variable<String>(payloadJson);
    map['idempotency_key'] = Variable<String>(idempotencyKey);
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['working_date'] = Variable<DateTime>(workingDate);
    return map;
  }

  OutboxEntriesCompanion toCompanion(bool nullToAbsent) {
    return OutboxEntriesCompanion(
      id: Value(id),
      type: Value(type),
      status: Value(status),
      payloadJson: Value(payloadJson),
      idempotencyKey: Value(idempotencyKey),
      attempts: Value(attempts),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      createdAt: Value(createdAt),
      workingDate: Value(workingDate),
    );
  }

  factory OutboxRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxRow(
      id: serializer.fromJson<int>(json['id']),
      type: $OutboxEntriesTable.$convertertype.fromJson(
        serializer.fromJson<String>(json['type']),
      ),
      status: $OutboxEntriesTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      idempotencyKey: serializer.fromJson<String>(json['idempotencyKey']),
      attempts: serializer.fromJson<int>(json['attempts']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      workingDate: serializer.fromJson<DateTime>(json['workingDate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'type': serializer.toJson<String>(
        $OutboxEntriesTable.$convertertype.toJson(type),
      ),
      'status': serializer.toJson<String>(
        $OutboxEntriesTable.$converterstatus.toJson(status),
      ),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'idempotencyKey': serializer.toJson<String>(idempotencyKey),
      'attempts': serializer.toJson<int>(attempts),
      'lastError': serializer.toJson<String?>(lastError),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'workingDate': serializer.toJson<DateTime>(workingDate),
    };
  }

  OutboxRow copyWith({
    int? id,
    OutboxType? type,
    OutboxStatus? status,
    String? payloadJson,
    String? idempotencyKey,
    int? attempts,
    Value<String?> lastError = const Value.absent(),
    DateTime? createdAt,
    DateTime? workingDate,
  }) => OutboxRow(
    id: id ?? this.id,
    type: type ?? this.type,
    status: status ?? this.status,
    payloadJson: payloadJson ?? this.payloadJson,
    idempotencyKey: idempotencyKey ?? this.idempotencyKey,
    attempts: attempts ?? this.attempts,
    lastError: lastError.present ? lastError.value : this.lastError,
    createdAt: createdAt ?? this.createdAt,
    workingDate: workingDate ?? this.workingDate,
  );
  OutboxRow copyWithCompanion(OutboxEntriesCompanion data) {
    return OutboxRow(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      status: data.status.present ? data.status.value : this.status,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      idempotencyKey: data.idempotencyKey.present
          ? data.idempotencyKey.value
          : this.idempotencyKey,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      workingDate: data.workingDate.present
          ? data.workingDate.value
          : this.workingDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxRow(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('status: $status, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError, ')
          ..write('createdAt: $createdAt, ')
          ..write('workingDate: $workingDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    type,
    status,
    payloadJson,
    idempotencyKey,
    attempts,
    lastError,
    createdAt,
    workingDate,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxRow &&
          other.id == this.id &&
          other.type == this.type &&
          other.status == this.status &&
          other.payloadJson == this.payloadJson &&
          other.idempotencyKey == this.idempotencyKey &&
          other.attempts == this.attempts &&
          other.lastError == this.lastError &&
          other.createdAt == this.createdAt &&
          other.workingDate == this.workingDate);
}

class OutboxEntriesCompanion extends UpdateCompanion<OutboxRow> {
  final Value<int> id;
  final Value<OutboxType> type;
  final Value<OutboxStatus> status;
  final Value<String> payloadJson;
  final Value<String> idempotencyKey;
  final Value<int> attempts;
  final Value<String?> lastError;
  final Value<DateTime> createdAt;
  final Value<DateTime> workingDate;
  const OutboxEntriesCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.status = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.idempotencyKey = const Value.absent(),
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.workingDate = const Value.absent(),
  });
  OutboxEntriesCompanion.insert({
    this.id = const Value.absent(),
    required OutboxType type,
    this.status = const Value.absent(),
    required String payloadJson,
    required String idempotencyKey,
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
    required DateTime createdAt,
    required DateTime workingDate,
  }) : type = Value(type),
       payloadJson = Value(payloadJson),
       idempotencyKey = Value(idempotencyKey),
       createdAt = Value(createdAt),
       workingDate = Value(workingDate);
  static Insertable<OutboxRow> custom({
    Expression<int>? id,
    Expression<String>? type,
    Expression<String>? status,
    Expression<String>? payloadJson,
    Expression<String>? idempotencyKey,
    Expression<int>? attempts,
    Expression<String>? lastError,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? workingDate,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (status != null) 'status': status,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (idempotencyKey != null) 'idempotency_key': idempotencyKey,
      if (attempts != null) 'attempts': attempts,
      if (lastError != null) 'last_error': lastError,
      if (createdAt != null) 'created_at': createdAt,
      if (workingDate != null) 'working_date': workingDate,
    });
  }

  OutboxEntriesCompanion copyWith({
    Value<int>? id,
    Value<OutboxType>? type,
    Value<OutboxStatus>? status,
    Value<String>? payloadJson,
    Value<String>? idempotencyKey,
    Value<int>? attempts,
    Value<String?>? lastError,
    Value<DateTime>? createdAt,
    Value<DateTime>? workingDate,
  }) {
    return OutboxEntriesCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      status: status ?? this.status,
      payloadJson: payloadJson ?? this.payloadJson,
      idempotencyKey: idempotencyKey ?? this.idempotencyKey,
      attempts: attempts ?? this.attempts,
      lastError: lastError ?? this.lastError,
      createdAt: createdAt ?? this.createdAt,
      workingDate: workingDate ?? this.workingDate,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(
        $OutboxEntriesTable.$convertertype.toSql(type.value),
      );
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $OutboxEntriesTable.$converterstatus.toSql(status.value),
      );
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (idempotencyKey.present) {
      map['idempotency_key'] = Variable<String>(idempotencyKey.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (workingDate.present) {
      map['working_date'] = Variable<DateTime>(workingDate.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxEntriesCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('status: $status, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError, ')
          ..write('createdAt: $createdAt, ')
          ..write('workingDate: $workingDate')
          ..write(')'))
        .toString();
  }
}

class $CollectionRecordsTable extends CollectionRecords
    with TableInfo<$CollectionRecordsTable, CollectionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CollectionRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _outboxIdMeta = const VerificationMeta(
    'outboxId',
  );
  @override
  late final GeneratedColumn<int> outboxId = GeneratedColumn<int>(
    'outbox_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _memberIdMeta = const VerificationMeta(
    'memberId',
  );
  @override
  late final GeneratedColumn<int> memberId = GeneratedColumn<int>(
    'member_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<int> groupId = GeneratedColumn<int>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _registerIdMeta = const VerificationMeta(
    'registerId',
  );
  @override
  late final GeneratedColumn<int> registerId = GeneratedColumn<int>(
    'register_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _officeIdMeta = const VerificationMeta(
    'officeId',
  );
  @override
  late final GeneratedColumn<int> officeId = GeneratedColumn<int>(
    'office_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _workingDateMeta = const VerificationMeta(
    'workingDate',
  );
  @override
  late final GeneratedColumn<DateTime> workingDate = GeneratedColumn<DateTime>(
    'working_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _compulsorySavingMeta = const VerificationMeta(
    'compulsorySaving',
  );
  @override
  late final GeneratedColumn<double> compulsorySaving = GeneratedColumn<double>(
    'compulsory_saving',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _voluntarySavingMeta = const VerificationMeta(
    'voluntarySaving',
  );
  @override
  late final GeneratedColumn<double> voluntarySaving = GeneratedColumn<double>(
    'voluntary_saving',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _loanAmountMeta = const VerificationMeta(
    'loanAmount',
  );
  @override
  late final GeneratedColumn<double> loanAmount = GeneratedColumn<double>(
    'loan_amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _termSavingAmountMeta = const VerificationMeta(
    'termSavingAmount',
  );
  @override
  late final GeneratedColumn<double> termSavingAmount = GeneratedColumn<double>(
    'term_saving_amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _compulsorySavingRefundMeta =
      const VerificationMeta('compulsorySavingRefund');
  @override
  late final GeneratedColumn<double> compulsorySavingRefund =
      GeneratedColumn<double>(
        'compulsory_saving_refund',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      );
  static const VerificationMeta _voluntarySavingRefundMeta =
      const VerificationMeta('voluntarySavingRefund');
  @override
  late final GeneratedColumn<double> voluntarySavingRefund =
      GeneratedColumn<double>(
        'voluntary_saving_refund',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      );
  static const VerificationMeta _totalAmountMeta = const VerificationMeta(
    'totalAmount',
  );
  @override
  late final GeneratedColumn<double> totalAmount = GeneratedColumn<double>(
    'total_amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    outboxId,
    memberId,
    groupId,
    registerId,
    officeId,
    workingDate,
    compulsorySaving,
    voluntarySaving,
    loanAmount,
    termSavingAmount,
    compulsorySavingRefund,
    voluntarySavingRefund,
    totalAmount,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'collection_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<CollectionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('outbox_id')) {
      context.handle(
        _outboxIdMeta,
        outboxId.isAcceptableOrUnknown(data['outbox_id']!, _outboxIdMeta),
      );
    }
    if (data.containsKey('member_id')) {
      context.handle(
        _memberIdMeta,
        memberId.isAcceptableOrUnknown(data['member_id']!, _memberIdMeta),
      );
    } else if (isInserting) {
      context.missing(_memberIdMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('register_id')) {
      context.handle(
        _registerIdMeta,
        registerId.isAcceptableOrUnknown(data['register_id']!, _registerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_registerIdMeta);
    }
    if (data.containsKey('office_id')) {
      context.handle(
        _officeIdMeta,
        officeId.isAcceptableOrUnknown(data['office_id']!, _officeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_officeIdMeta);
    }
    if (data.containsKey('working_date')) {
      context.handle(
        _workingDateMeta,
        workingDate.isAcceptableOrUnknown(
          data['working_date']!,
          _workingDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workingDateMeta);
    }
    if (data.containsKey('compulsory_saving')) {
      context.handle(
        _compulsorySavingMeta,
        compulsorySaving.isAcceptableOrUnknown(
          data['compulsory_saving']!,
          _compulsorySavingMeta,
        ),
      );
    }
    if (data.containsKey('voluntary_saving')) {
      context.handle(
        _voluntarySavingMeta,
        voluntarySaving.isAcceptableOrUnknown(
          data['voluntary_saving']!,
          _voluntarySavingMeta,
        ),
      );
    }
    if (data.containsKey('loan_amount')) {
      context.handle(
        _loanAmountMeta,
        loanAmount.isAcceptableOrUnknown(data['loan_amount']!, _loanAmountMeta),
      );
    }
    if (data.containsKey('term_saving_amount')) {
      context.handle(
        _termSavingAmountMeta,
        termSavingAmount.isAcceptableOrUnknown(
          data['term_saving_amount']!,
          _termSavingAmountMeta,
        ),
      );
    }
    if (data.containsKey('compulsory_saving_refund')) {
      context.handle(
        _compulsorySavingRefundMeta,
        compulsorySavingRefund.isAcceptableOrUnknown(
          data['compulsory_saving_refund']!,
          _compulsorySavingRefundMeta,
        ),
      );
    }
    if (data.containsKey('voluntary_saving_refund')) {
      context.handle(
        _voluntarySavingRefundMeta,
        voluntarySavingRefund.isAcceptableOrUnknown(
          data['voluntary_saving_refund']!,
          _voluntarySavingRefundMeta,
        ),
      );
    }
    if (data.containsKey('total_amount')) {
      context.handle(
        _totalAmountMeta,
        totalAmount.isAcceptableOrUnknown(
          data['total_amount']!,
          _totalAmountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalAmountMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CollectionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CollectionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      outboxId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}outbox_id'],
      ),
      memberId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}member_id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}group_id'],
      )!,
      registerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}register_id'],
      )!,
      officeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}office_id'],
      )!,
      workingDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}working_date'],
      )!,
      compulsorySaving: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}compulsory_saving'],
      )!,
      voluntarySaving: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}voluntary_saving'],
      )!,
      loanAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}loan_amount'],
      )!,
      termSavingAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}term_saving_amount'],
      )!,
      compulsorySavingRefund: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}compulsory_saving_refund'],
      )!,
      voluntarySavingRefund: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}voluntary_saving_refund'],
      )!,
      totalAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total_amount'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $CollectionRecordsTable createAlias(String alias) {
    return $CollectionRecordsTable(attachedDatabase, alias);
  }
}

class CollectionRow extends DataClass implements Insertable<CollectionRow> {
  final int id;

  /// Null only if the outbox row were ever deleted; normally set.
  final int? outboxId;
  final int memberId;
  final int groupId;
  final int registerId;

  /// Stamped from the officer's profile, since the upload payload requires it.
  final int officeId;
  final DateTime workingDate;
  final double compulsorySaving;
  final double voluntarySaving;
  final double loanAmount;
  final double termSavingAmount;

  /// Money handed back to the member out of what was collected.
  ///
  /// A refund is money taken in this visit and given straight back, so it pulls
  /// both ways: it is part of [totalAmount] (the officer physically has the
  /// difference) and it is what the daily sheet's "cash out" figure adds up. A
  /// member's refund cannot exceed min(1,000, their available balance) — that
  /// limit is a client rule, enforced at save, not a database constraint.
  final double compulsorySavingRefund;
  final double voluntarySavingRefund;

  /// Sum of the parts, stored rather than recomputed so the daily sheet can
  /// total a group without unpacking every payload.
  final double totalAmount;
  final DateTime createdAt;
  const CollectionRow({
    required this.id,
    this.outboxId,
    required this.memberId,
    required this.groupId,
    required this.registerId,
    required this.officeId,
    required this.workingDate,
    required this.compulsorySaving,
    required this.voluntarySaving,
    required this.loanAmount,
    required this.termSavingAmount,
    required this.compulsorySavingRefund,
    required this.voluntarySavingRefund,
    required this.totalAmount,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || outboxId != null) {
      map['outbox_id'] = Variable<int>(outboxId);
    }
    map['member_id'] = Variable<int>(memberId);
    map['group_id'] = Variable<int>(groupId);
    map['register_id'] = Variable<int>(registerId);
    map['office_id'] = Variable<int>(officeId);
    map['working_date'] = Variable<DateTime>(workingDate);
    map['compulsory_saving'] = Variable<double>(compulsorySaving);
    map['voluntary_saving'] = Variable<double>(voluntarySaving);
    map['loan_amount'] = Variable<double>(loanAmount);
    map['term_saving_amount'] = Variable<double>(termSavingAmount);
    map['compulsory_saving_refund'] = Variable<double>(compulsorySavingRefund);
    map['voluntary_saving_refund'] = Variable<double>(voluntarySavingRefund);
    map['total_amount'] = Variable<double>(totalAmount);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  CollectionRecordsCompanion toCompanion(bool nullToAbsent) {
    return CollectionRecordsCompanion(
      id: Value(id),
      outboxId: outboxId == null && nullToAbsent
          ? const Value.absent()
          : Value(outboxId),
      memberId: Value(memberId),
      groupId: Value(groupId),
      registerId: Value(registerId),
      officeId: Value(officeId),
      workingDate: Value(workingDate),
      compulsorySaving: Value(compulsorySaving),
      voluntarySaving: Value(voluntarySaving),
      loanAmount: Value(loanAmount),
      termSavingAmount: Value(termSavingAmount),
      compulsorySavingRefund: Value(compulsorySavingRefund),
      voluntarySavingRefund: Value(voluntarySavingRefund),
      totalAmount: Value(totalAmount),
      createdAt: Value(createdAt),
    );
  }

  factory CollectionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CollectionRow(
      id: serializer.fromJson<int>(json['id']),
      outboxId: serializer.fromJson<int?>(json['outboxId']),
      memberId: serializer.fromJson<int>(json['memberId']),
      groupId: serializer.fromJson<int>(json['groupId']),
      registerId: serializer.fromJson<int>(json['registerId']),
      officeId: serializer.fromJson<int>(json['officeId']),
      workingDate: serializer.fromJson<DateTime>(json['workingDate']),
      compulsorySaving: serializer.fromJson<double>(json['compulsorySaving']),
      voluntarySaving: serializer.fromJson<double>(json['voluntarySaving']),
      loanAmount: serializer.fromJson<double>(json['loanAmount']),
      termSavingAmount: serializer.fromJson<double>(json['termSavingAmount']),
      compulsorySavingRefund: serializer.fromJson<double>(
        json['compulsorySavingRefund'],
      ),
      voluntarySavingRefund: serializer.fromJson<double>(
        json['voluntarySavingRefund'],
      ),
      totalAmount: serializer.fromJson<double>(json['totalAmount']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'outboxId': serializer.toJson<int?>(outboxId),
      'memberId': serializer.toJson<int>(memberId),
      'groupId': serializer.toJson<int>(groupId),
      'registerId': serializer.toJson<int>(registerId),
      'officeId': serializer.toJson<int>(officeId),
      'workingDate': serializer.toJson<DateTime>(workingDate),
      'compulsorySaving': serializer.toJson<double>(compulsorySaving),
      'voluntarySaving': serializer.toJson<double>(voluntarySaving),
      'loanAmount': serializer.toJson<double>(loanAmount),
      'termSavingAmount': serializer.toJson<double>(termSavingAmount),
      'compulsorySavingRefund': serializer.toJson<double>(
        compulsorySavingRefund,
      ),
      'voluntarySavingRefund': serializer.toJson<double>(voluntarySavingRefund),
      'totalAmount': serializer.toJson<double>(totalAmount),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  CollectionRow copyWith({
    int? id,
    Value<int?> outboxId = const Value.absent(),
    int? memberId,
    int? groupId,
    int? registerId,
    int? officeId,
    DateTime? workingDate,
    double? compulsorySaving,
    double? voluntarySaving,
    double? loanAmount,
    double? termSavingAmount,
    double? compulsorySavingRefund,
    double? voluntarySavingRefund,
    double? totalAmount,
    DateTime? createdAt,
  }) => CollectionRow(
    id: id ?? this.id,
    outboxId: outboxId.present ? outboxId.value : this.outboxId,
    memberId: memberId ?? this.memberId,
    groupId: groupId ?? this.groupId,
    registerId: registerId ?? this.registerId,
    officeId: officeId ?? this.officeId,
    workingDate: workingDate ?? this.workingDate,
    compulsorySaving: compulsorySaving ?? this.compulsorySaving,
    voluntarySaving: voluntarySaving ?? this.voluntarySaving,
    loanAmount: loanAmount ?? this.loanAmount,
    termSavingAmount: termSavingAmount ?? this.termSavingAmount,
    compulsorySavingRefund:
        compulsorySavingRefund ?? this.compulsorySavingRefund,
    voluntarySavingRefund: voluntarySavingRefund ?? this.voluntarySavingRefund,
    totalAmount: totalAmount ?? this.totalAmount,
    createdAt: createdAt ?? this.createdAt,
  );
  CollectionRow copyWithCompanion(CollectionRecordsCompanion data) {
    return CollectionRow(
      id: data.id.present ? data.id.value : this.id,
      outboxId: data.outboxId.present ? data.outboxId.value : this.outboxId,
      memberId: data.memberId.present ? data.memberId.value : this.memberId,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      registerId: data.registerId.present
          ? data.registerId.value
          : this.registerId,
      officeId: data.officeId.present ? data.officeId.value : this.officeId,
      workingDate: data.workingDate.present
          ? data.workingDate.value
          : this.workingDate,
      compulsorySaving: data.compulsorySaving.present
          ? data.compulsorySaving.value
          : this.compulsorySaving,
      voluntarySaving: data.voluntarySaving.present
          ? data.voluntarySaving.value
          : this.voluntarySaving,
      loanAmount: data.loanAmount.present
          ? data.loanAmount.value
          : this.loanAmount,
      termSavingAmount: data.termSavingAmount.present
          ? data.termSavingAmount.value
          : this.termSavingAmount,
      compulsorySavingRefund: data.compulsorySavingRefund.present
          ? data.compulsorySavingRefund.value
          : this.compulsorySavingRefund,
      voluntarySavingRefund: data.voluntarySavingRefund.present
          ? data.voluntarySavingRefund.value
          : this.voluntarySavingRefund,
      totalAmount: data.totalAmount.present
          ? data.totalAmount.value
          : this.totalAmount,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CollectionRow(')
          ..write('id: $id, ')
          ..write('outboxId: $outboxId, ')
          ..write('memberId: $memberId, ')
          ..write('groupId: $groupId, ')
          ..write('registerId: $registerId, ')
          ..write('officeId: $officeId, ')
          ..write('workingDate: $workingDate, ')
          ..write('compulsorySaving: $compulsorySaving, ')
          ..write('voluntarySaving: $voluntarySaving, ')
          ..write('loanAmount: $loanAmount, ')
          ..write('termSavingAmount: $termSavingAmount, ')
          ..write('compulsorySavingRefund: $compulsorySavingRefund, ')
          ..write('voluntarySavingRefund: $voluntarySavingRefund, ')
          ..write('totalAmount: $totalAmount, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    outboxId,
    memberId,
    groupId,
    registerId,
    officeId,
    workingDate,
    compulsorySaving,
    voluntarySaving,
    loanAmount,
    termSavingAmount,
    compulsorySavingRefund,
    voluntarySavingRefund,
    totalAmount,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CollectionRow &&
          other.id == this.id &&
          other.outboxId == this.outboxId &&
          other.memberId == this.memberId &&
          other.groupId == this.groupId &&
          other.registerId == this.registerId &&
          other.officeId == this.officeId &&
          other.workingDate == this.workingDate &&
          other.compulsorySaving == this.compulsorySaving &&
          other.voluntarySaving == this.voluntarySaving &&
          other.loanAmount == this.loanAmount &&
          other.termSavingAmount == this.termSavingAmount &&
          other.compulsorySavingRefund == this.compulsorySavingRefund &&
          other.voluntarySavingRefund == this.voluntarySavingRefund &&
          other.totalAmount == this.totalAmount &&
          other.createdAt == this.createdAt);
}

class CollectionRecordsCompanion extends UpdateCompanion<CollectionRow> {
  final Value<int> id;
  final Value<int?> outboxId;
  final Value<int> memberId;
  final Value<int> groupId;
  final Value<int> registerId;
  final Value<int> officeId;
  final Value<DateTime> workingDate;
  final Value<double> compulsorySaving;
  final Value<double> voluntarySaving;
  final Value<double> loanAmount;
  final Value<double> termSavingAmount;
  final Value<double> compulsorySavingRefund;
  final Value<double> voluntarySavingRefund;
  final Value<double> totalAmount;
  final Value<DateTime> createdAt;
  const CollectionRecordsCompanion({
    this.id = const Value.absent(),
    this.outboxId = const Value.absent(),
    this.memberId = const Value.absent(),
    this.groupId = const Value.absent(),
    this.registerId = const Value.absent(),
    this.officeId = const Value.absent(),
    this.workingDate = const Value.absent(),
    this.compulsorySaving = const Value.absent(),
    this.voluntarySaving = const Value.absent(),
    this.loanAmount = const Value.absent(),
    this.termSavingAmount = const Value.absent(),
    this.compulsorySavingRefund = const Value.absent(),
    this.voluntarySavingRefund = const Value.absent(),
    this.totalAmount = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  CollectionRecordsCompanion.insert({
    this.id = const Value.absent(),
    this.outboxId = const Value.absent(),
    required int memberId,
    required int groupId,
    required int registerId,
    required int officeId,
    required DateTime workingDate,
    this.compulsorySaving = const Value.absent(),
    this.voluntarySaving = const Value.absent(),
    this.loanAmount = const Value.absent(),
    this.termSavingAmount = const Value.absent(),
    this.compulsorySavingRefund = const Value.absent(),
    this.voluntarySavingRefund = const Value.absent(),
    required double totalAmount,
    required DateTime createdAt,
  }) : memberId = Value(memberId),
       groupId = Value(groupId),
       registerId = Value(registerId),
       officeId = Value(officeId),
       workingDate = Value(workingDate),
       totalAmount = Value(totalAmount),
       createdAt = Value(createdAt);
  static Insertable<CollectionRow> custom({
    Expression<int>? id,
    Expression<int>? outboxId,
    Expression<int>? memberId,
    Expression<int>? groupId,
    Expression<int>? registerId,
    Expression<int>? officeId,
    Expression<DateTime>? workingDate,
    Expression<double>? compulsorySaving,
    Expression<double>? voluntarySaving,
    Expression<double>? loanAmount,
    Expression<double>? termSavingAmount,
    Expression<double>? compulsorySavingRefund,
    Expression<double>? voluntarySavingRefund,
    Expression<double>? totalAmount,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (outboxId != null) 'outbox_id': outboxId,
      if (memberId != null) 'member_id': memberId,
      if (groupId != null) 'group_id': groupId,
      if (registerId != null) 'register_id': registerId,
      if (officeId != null) 'office_id': officeId,
      if (workingDate != null) 'working_date': workingDate,
      if (compulsorySaving != null) 'compulsory_saving': compulsorySaving,
      if (voluntarySaving != null) 'voluntary_saving': voluntarySaving,
      if (loanAmount != null) 'loan_amount': loanAmount,
      if (termSavingAmount != null) 'term_saving_amount': termSavingAmount,
      if (compulsorySavingRefund != null)
        'compulsory_saving_refund': compulsorySavingRefund,
      if (voluntarySavingRefund != null)
        'voluntary_saving_refund': voluntarySavingRefund,
      if (totalAmount != null) 'total_amount': totalAmount,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  CollectionRecordsCompanion copyWith({
    Value<int>? id,
    Value<int?>? outboxId,
    Value<int>? memberId,
    Value<int>? groupId,
    Value<int>? registerId,
    Value<int>? officeId,
    Value<DateTime>? workingDate,
    Value<double>? compulsorySaving,
    Value<double>? voluntarySaving,
    Value<double>? loanAmount,
    Value<double>? termSavingAmount,
    Value<double>? compulsorySavingRefund,
    Value<double>? voluntarySavingRefund,
    Value<double>? totalAmount,
    Value<DateTime>? createdAt,
  }) {
    return CollectionRecordsCompanion(
      id: id ?? this.id,
      outboxId: outboxId ?? this.outboxId,
      memberId: memberId ?? this.memberId,
      groupId: groupId ?? this.groupId,
      registerId: registerId ?? this.registerId,
      officeId: officeId ?? this.officeId,
      workingDate: workingDate ?? this.workingDate,
      compulsorySaving: compulsorySaving ?? this.compulsorySaving,
      voluntarySaving: voluntarySaving ?? this.voluntarySaving,
      loanAmount: loanAmount ?? this.loanAmount,
      termSavingAmount: termSavingAmount ?? this.termSavingAmount,
      compulsorySavingRefund:
          compulsorySavingRefund ?? this.compulsorySavingRefund,
      voluntarySavingRefund:
          voluntarySavingRefund ?? this.voluntarySavingRefund,
      totalAmount: totalAmount ?? this.totalAmount,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (outboxId.present) {
      map['outbox_id'] = Variable<int>(outboxId.value);
    }
    if (memberId.present) {
      map['member_id'] = Variable<int>(memberId.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<int>(groupId.value);
    }
    if (registerId.present) {
      map['register_id'] = Variable<int>(registerId.value);
    }
    if (officeId.present) {
      map['office_id'] = Variable<int>(officeId.value);
    }
    if (workingDate.present) {
      map['working_date'] = Variable<DateTime>(workingDate.value);
    }
    if (compulsorySaving.present) {
      map['compulsory_saving'] = Variable<double>(compulsorySaving.value);
    }
    if (voluntarySaving.present) {
      map['voluntary_saving'] = Variable<double>(voluntarySaving.value);
    }
    if (loanAmount.present) {
      map['loan_amount'] = Variable<double>(loanAmount.value);
    }
    if (termSavingAmount.present) {
      map['term_saving_amount'] = Variable<double>(termSavingAmount.value);
    }
    if (compulsorySavingRefund.present) {
      map['compulsory_saving_refund'] = Variable<double>(
        compulsorySavingRefund.value,
      );
    }
    if (voluntarySavingRefund.present) {
      map['voluntary_saving_refund'] = Variable<double>(
        voluntarySavingRefund.value,
      );
    }
    if (totalAmount.present) {
      map['total_amount'] = Variable<double>(totalAmount.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CollectionRecordsCompanion(')
          ..write('id: $id, ')
          ..write('outboxId: $outboxId, ')
          ..write('memberId: $memberId, ')
          ..write('groupId: $groupId, ')
          ..write('registerId: $registerId, ')
          ..write('officeId: $officeId, ')
          ..write('workingDate: $workingDate, ')
          ..write('compulsorySaving: $compulsorySaving, ')
          ..write('voluntarySaving: $voluntarySaving, ')
          ..write('loanAmount: $loanAmount, ')
          ..write('termSavingAmount: $termSavingAmount, ')
          ..write('compulsorySavingRefund: $compulsorySavingRefund, ')
          ..write('voluntarySavingRefund: $voluntarySavingRefund, ')
          ..write('totalAmount: $totalAmount, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $MemberLookupsTable extends MemberLookups
    with TableInfo<$MemberLookupsTable, MemberLookupRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MemberLookupsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dataJsonMeta = const VerificationMeta(
    'dataJson',
  );
  @override
  late final GeneratedColumn<String> dataJson = GeneratedColumn<String>(
    'data_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, dataJson, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'member_lookups';
  @override
  VerificationContext validateIntegrity(
    Insertable<MemberLookupRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('data_json')) {
      context.handle(
        _dataJsonMeta,
        dataJson.isAcceptableOrUnknown(data['data_json']!, _dataJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_dataJsonMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  MemberLookupRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MemberLookupRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      dataJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}data_json'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $MemberLookupsTable createAlias(String alias) {
    return $MemberLookupsTable(attachedDatabase, alias);
  }
}

class MemberLookupRow extends DataClass implements Insertable<MemberLookupRow> {
  final String key;
  final String dataJson;
  final DateTime updatedAt;
  const MemberLookupRow({
    required this.key,
    required this.dataJson,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['data_json'] = Variable<String>(dataJson);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  MemberLookupsCompanion toCompanion(bool nullToAbsent) {
    return MemberLookupsCompanion(
      key: Value(key),
      dataJson: Value(dataJson),
      updatedAt: Value(updatedAt),
    );
  }

  factory MemberLookupRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MemberLookupRow(
      key: serializer.fromJson<String>(json['key']),
      dataJson: serializer.fromJson<String>(json['dataJson']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'dataJson': serializer.toJson<String>(dataJson),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  MemberLookupRow copyWith({
    String? key,
    String? dataJson,
    DateTime? updatedAt,
  }) => MemberLookupRow(
    key: key ?? this.key,
    dataJson: dataJson ?? this.dataJson,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  MemberLookupRow copyWithCompanion(MemberLookupsCompanion data) {
    return MemberLookupRow(
      key: data.key.present ? data.key.value : this.key,
      dataJson: data.dataJson.present ? data.dataJson.value : this.dataJson,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MemberLookupRow(')
          ..write('key: $key, ')
          ..write('dataJson: $dataJson, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, dataJson, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MemberLookupRow &&
          other.key == this.key &&
          other.dataJson == this.dataJson &&
          other.updatedAt == this.updatedAt);
}

class MemberLookupsCompanion extends UpdateCompanion<MemberLookupRow> {
  final Value<String> key;
  final Value<String> dataJson;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const MemberLookupsCompanion({
    this.key = const Value.absent(),
    this.dataJson = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MemberLookupsCompanion.insert({
    required String key,
    required String dataJson,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       dataJson = Value(dataJson),
       updatedAt = Value(updatedAt);
  static Insertable<MemberLookupRow> custom({
    Expression<String>? key,
    Expression<String>? dataJson,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (dataJson != null) 'data_json': dataJson,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MemberLookupsCompanion copyWith({
    Value<String>? key,
    Value<String>? dataJson,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return MemberLookupsCompanion(
      key: key ?? this.key,
      dataJson: dataJson ?? this.dataJson,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (dataJson.present) {
      map['data_json'] = Variable<String>(dataJson.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MemberLookupsCompanion(')
          ..write('key: $key, ')
          ..write('dataJson: $dataJson, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $RegistersTable registers = $RegistersTable(this);
  late final $GroupsTable groups = $GroupsTable(this);
  late final $MembersTable members = $MembersTable(this);
  late final $MemberLoansTable memberLoans = $MemberLoansTable(this);
  late final $TermSavingsTable termSavings = $TermSavingsTable(this);
  late final $MemberReportsTable memberReports = $MemberReportsTable(this);
  late final $LoanComponentsTable loanComponents = $LoanComponentsTable(this);
  late final $LoanPurposesTable loanPurposes = $LoanPurposesTable(this);
  late final $OutboxEntriesTable outboxEntries = $OutboxEntriesTable(this);
  late final $CollectionRecordsTable collectionRecords =
      $CollectionRecordsTable(this);
  late final $MemberLookupsTable memberLookups = $MemberLookupsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    registers,
    groups,
    members,
    memberLoans,
    termSavings,
    memberReports,
    loanComponents,
    loanPurposes,
    outboxEntries,
    collectionRecords,
    memberLookups,
  ];
}

typedef $$RegistersTableCreateCompanionBuilder =
    RegistersCompanion Function({
      Value<int> id,
      required String name,
      Value<DateTime?> lastSyncedAt,
      Value<DateTime?> transactionDate,
    });
typedef $$RegistersTableUpdateCompanionBuilder =
    RegistersCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<DateTime?> lastSyncedAt,
      Value<DateTime?> transactionDate,
    });

class $$RegistersTableFilterComposer
    extends Composer<_$AppDatabase, $RegistersTable> {
  $$RegistersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get transactionDate => $composableBuilder(
    column: $table.transactionDate,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RegistersTableOrderingComposer
    extends Composer<_$AppDatabase, $RegistersTable> {
  $$RegistersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get transactionDate => $composableBuilder(
    column: $table.transactionDate,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RegistersTableAnnotationComposer
    extends Composer<_$AppDatabase, $RegistersTable> {
  $$RegistersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get transactionDate => $composableBuilder(
    column: $table.transactionDate,
    builder: (column) => column,
  );
}

class $$RegistersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RegistersTable,
          RegisterRow,
          $$RegistersTableFilterComposer,
          $$RegistersTableOrderingComposer,
          $$RegistersTableAnnotationComposer,
          $$RegistersTableCreateCompanionBuilder,
          $$RegistersTableUpdateCompanionBuilder,
          (
            RegisterRow,
            BaseReferences<_$AppDatabase, $RegistersTable, RegisterRow>,
          ),
          RegisterRow,
          PrefetchHooks Function()
        > {
  $$RegistersTableTableManager(_$AppDatabase db, $RegistersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RegistersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RegistersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RegistersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<DateTime?> lastSyncedAt = const Value.absent(),
                Value<DateTime?> transactionDate = const Value.absent(),
              }) => RegistersCompanion(
                id: id,
                name: name,
                lastSyncedAt: lastSyncedAt,
                transactionDate: transactionDate,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<DateTime?> lastSyncedAt = const Value.absent(),
                Value<DateTime?> transactionDate = const Value.absent(),
              }) => RegistersCompanion.insert(
                id: id,
                name: name,
                lastSyncedAt: lastSyncedAt,
                transactionDate: transactionDate,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RegistersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RegistersTable,
      RegisterRow,
      $$RegistersTableFilterComposer,
      $$RegistersTableOrderingComposer,
      $$RegistersTableAnnotationComposer,
      $$RegistersTableCreateCompanionBuilder,
      $$RegistersTableUpdateCompanionBuilder,
      (
        RegisterRow,
        BaseReferences<_$AppDatabase, $RegistersTable, RegisterRow>,
      ),
      RegisterRow,
      PrefetchHooks Function()
    >;
typedef $$GroupsTableCreateCompanionBuilder =
    GroupsCompanion Function({
      Value<int> id,
      required int registerId,
      required String name,
      Value<double?> latitude,
      Value<double?> longitude,
    });
typedef $$GroupsTableUpdateCompanionBuilder =
    GroupsCompanion Function({
      Value<int> id,
      Value<int> registerId,
      Value<String> name,
      Value<double?> latitude,
      Value<double?> longitude,
    });

class $$GroupsTableFilterComposer
    extends Composer<_$AppDatabase, $GroupsTable> {
  $$GroupsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get registerId => $composableBuilder(
    column: $table.registerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GroupsTableOrderingComposer
    extends Composer<_$AppDatabase, $GroupsTable> {
  $$GroupsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get registerId => $composableBuilder(
    column: $table.registerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GroupsTableAnnotationComposer
    extends Composer<_$AppDatabase, $GroupsTable> {
  $$GroupsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get registerId => $composableBuilder(
    column: $table.registerId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);
}

class $$GroupsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GroupsTable,
          GroupRow,
          $$GroupsTableFilterComposer,
          $$GroupsTableOrderingComposer,
          $$GroupsTableAnnotationComposer,
          $$GroupsTableCreateCompanionBuilder,
          $$GroupsTableUpdateCompanionBuilder,
          (GroupRow, BaseReferences<_$AppDatabase, $GroupsTable, GroupRow>),
          GroupRow,
          PrefetchHooks Function()
        > {
  $$GroupsTableTableManager(_$AppDatabase db, $GroupsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GroupsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GroupsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GroupsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> registerId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double?> latitude = const Value.absent(),
                Value<double?> longitude = const Value.absent(),
              }) => GroupsCompanion(
                id: id,
                registerId: registerId,
                name: name,
                latitude: latitude,
                longitude: longitude,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int registerId,
                required String name,
                Value<double?> latitude = const Value.absent(),
                Value<double?> longitude = const Value.absent(),
              }) => GroupsCompanion.insert(
                id: id,
                registerId: registerId,
                name: name,
                latitude: latitude,
                longitude: longitude,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GroupsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GroupsTable,
      GroupRow,
      $$GroupsTableFilterComposer,
      $$GroupsTableOrderingComposer,
      $$GroupsTableAnnotationComposer,
      $$GroupsTableCreateCompanionBuilder,
      $$GroupsTableUpdateCompanionBuilder,
      (GroupRow, BaseReferences<_$AppDatabase, $GroupsTable, GroupRow>),
      GroupRow,
      PrefetchHooks Function()
    >;
typedef $$MembersTableCreateCompanionBuilder =
    MembersCompanion Function({
      Value<int> id,
      required int groupId,
      required int registerId,
      required String code,
      required String name,
      Value<String?> contactNo,
      Value<String?> presentAddress,
      Value<double?> latitude,
      Value<double?> longitude,
      Value<int?> showingComponentId,
      Value<int?> compulsorySummaryId,
      Value<double?> compulsoryAmount,
      Value<int?> voluntarySummaryId,
      Value<double?> voluntaryAmount,
    });
typedef $$MembersTableUpdateCompanionBuilder =
    MembersCompanion Function({
      Value<int> id,
      Value<int> groupId,
      Value<int> registerId,
      Value<String> code,
      Value<String> name,
      Value<String?> contactNo,
      Value<String?> presentAddress,
      Value<double?> latitude,
      Value<double?> longitude,
      Value<int?> showingComponentId,
      Value<int?> compulsorySummaryId,
      Value<double?> compulsoryAmount,
      Value<int?> voluntarySummaryId,
      Value<double?> voluntaryAmount,
    });

class $$MembersTableFilterComposer
    extends Composer<_$AppDatabase, $MembersTable> {
  $$MembersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get registerId => $composableBuilder(
    column: $table.registerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contactNo => $composableBuilder(
    column: $table.contactNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get presentAddress => $composableBuilder(
    column: $table.presentAddress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get showingComponentId => $composableBuilder(
    column: $table.showingComponentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get compulsorySummaryId => $composableBuilder(
    column: $table.compulsorySummaryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get compulsoryAmount => $composableBuilder(
    column: $table.compulsoryAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get voluntarySummaryId => $composableBuilder(
    column: $table.voluntarySummaryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get voluntaryAmount => $composableBuilder(
    column: $table.voluntaryAmount,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MembersTableOrderingComposer
    extends Composer<_$AppDatabase, $MembersTable> {
  $$MembersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get registerId => $composableBuilder(
    column: $table.registerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contactNo => $composableBuilder(
    column: $table.contactNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get presentAddress => $composableBuilder(
    column: $table.presentAddress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get showingComponentId => $composableBuilder(
    column: $table.showingComponentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get compulsorySummaryId => $composableBuilder(
    column: $table.compulsorySummaryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get compulsoryAmount => $composableBuilder(
    column: $table.compulsoryAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get voluntarySummaryId => $composableBuilder(
    column: $table.voluntarySummaryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get voluntaryAmount => $composableBuilder(
    column: $table.voluntaryAmount,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MembersTableAnnotationComposer
    extends Composer<_$AppDatabase, $MembersTable> {
  $$MembersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<int> get registerId => $composableBuilder(
    column: $table.registerId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get contactNo =>
      $composableBuilder(column: $table.contactNo, builder: (column) => column);

  GeneratedColumn<String> get presentAddress => $composableBuilder(
    column: $table.presentAddress,
    builder: (column) => column,
  );

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<int> get showingComponentId => $composableBuilder(
    column: $table.showingComponentId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get compulsorySummaryId => $composableBuilder(
    column: $table.compulsorySummaryId,
    builder: (column) => column,
  );

  GeneratedColumn<double> get compulsoryAmount => $composableBuilder(
    column: $table.compulsoryAmount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get voluntarySummaryId => $composableBuilder(
    column: $table.voluntarySummaryId,
    builder: (column) => column,
  );

  GeneratedColumn<double> get voluntaryAmount => $composableBuilder(
    column: $table.voluntaryAmount,
    builder: (column) => column,
  );
}

class $$MembersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MembersTable,
          MemberRow,
          $$MembersTableFilterComposer,
          $$MembersTableOrderingComposer,
          $$MembersTableAnnotationComposer,
          $$MembersTableCreateCompanionBuilder,
          $$MembersTableUpdateCompanionBuilder,
          (MemberRow, BaseReferences<_$AppDatabase, $MembersTable, MemberRow>),
          MemberRow,
          PrefetchHooks Function()
        > {
  $$MembersTableTableManager(_$AppDatabase db, $MembersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MembersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MembersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MembersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> groupId = const Value.absent(),
                Value<int> registerId = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> contactNo = const Value.absent(),
                Value<String?> presentAddress = const Value.absent(),
                Value<double?> latitude = const Value.absent(),
                Value<double?> longitude = const Value.absent(),
                Value<int?> showingComponentId = const Value.absent(),
                Value<int?> compulsorySummaryId = const Value.absent(),
                Value<double?> compulsoryAmount = const Value.absent(),
                Value<int?> voluntarySummaryId = const Value.absent(),
                Value<double?> voluntaryAmount = const Value.absent(),
              }) => MembersCompanion(
                id: id,
                groupId: groupId,
                registerId: registerId,
                code: code,
                name: name,
                contactNo: contactNo,
                presentAddress: presentAddress,
                latitude: latitude,
                longitude: longitude,
                showingComponentId: showingComponentId,
                compulsorySummaryId: compulsorySummaryId,
                compulsoryAmount: compulsoryAmount,
                voluntarySummaryId: voluntarySummaryId,
                voluntaryAmount: voluntaryAmount,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int groupId,
                required int registerId,
                required String code,
                required String name,
                Value<String?> contactNo = const Value.absent(),
                Value<String?> presentAddress = const Value.absent(),
                Value<double?> latitude = const Value.absent(),
                Value<double?> longitude = const Value.absent(),
                Value<int?> showingComponentId = const Value.absent(),
                Value<int?> compulsorySummaryId = const Value.absent(),
                Value<double?> compulsoryAmount = const Value.absent(),
                Value<int?> voluntarySummaryId = const Value.absent(),
                Value<double?> voluntaryAmount = const Value.absent(),
              }) => MembersCompanion.insert(
                id: id,
                groupId: groupId,
                registerId: registerId,
                code: code,
                name: name,
                contactNo: contactNo,
                presentAddress: presentAddress,
                latitude: latitude,
                longitude: longitude,
                showingComponentId: showingComponentId,
                compulsorySummaryId: compulsorySummaryId,
                compulsoryAmount: compulsoryAmount,
                voluntarySummaryId: voluntarySummaryId,
                voluntaryAmount: voluntaryAmount,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MembersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MembersTable,
      MemberRow,
      $$MembersTableFilterComposer,
      $$MembersTableOrderingComposer,
      $$MembersTableAnnotationComposer,
      $$MembersTableCreateCompanionBuilder,
      $$MembersTableUpdateCompanionBuilder,
      (MemberRow, BaseReferences<_$AppDatabase, $MembersTable, MemberRow>),
      MemberRow,
      PrefetchHooks Function()
    >;
typedef $$MemberLoansTableCreateCompanionBuilder =
    MemberLoansCompanion Function({
      Value<int> summaryId,
      required int memberId,
      required int loanComponentId,
      required String component,
      required double due,
      Value<double?> target,
      Value<double?> realizableAmount,
    });
typedef $$MemberLoansTableUpdateCompanionBuilder =
    MemberLoansCompanion Function({
      Value<int> summaryId,
      Value<int> memberId,
      Value<int> loanComponentId,
      Value<String> component,
      Value<double> due,
      Value<double?> target,
      Value<double?> realizableAmount,
    });

class $$MemberLoansTableFilterComposer
    extends Composer<_$AppDatabase, $MemberLoansTable> {
  $$MemberLoansTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get summaryId => $composableBuilder(
    column: $table.summaryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get memberId => $composableBuilder(
    column: $table.memberId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get loanComponentId => $composableBuilder(
    column: $table.loanComponentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get component => $composableBuilder(
    column: $table.component,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get due => $composableBuilder(
    column: $table.due,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get realizableAmount => $composableBuilder(
    column: $table.realizableAmount,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MemberLoansTableOrderingComposer
    extends Composer<_$AppDatabase, $MemberLoansTable> {
  $$MemberLoansTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get summaryId => $composableBuilder(
    column: $table.summaryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get memberId => $composableBuilder(
    column: $table.memberId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get loanComponentId => $composableBuilder(
    column: $table.loanComponentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get component => $composableBuilder(
    column: $table.component,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get due => $composableBuilder(
    column: $table.due,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get realizableAmount => $composableBuilder(
    column: $table.realizableAmount,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MemberLoansTableAnnotationComposer
    extends Composer<_$AppDatabase, $MemberLoansTable> {
  $$MemberLoansTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get summaryId =>
      $composableBuilder(column: $table.summaryId, builder: (column) => column);

  GeneratedColumn<int> get memberId =>
      $composableBuilder(column: $table.memberId, builder: (column) => column);

  GeneratedColumn<int> get loanComponentId => $composableBuilder(
    column: $table.loanComponentId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get component =>
      $composableBuilder(column: $table.component, builder: (column) => column);

  GeneratedColumn<double> get due =>
      $composableBuilder(column: $table.due, builder: (column) => column);

  GeneratedColumn<double> get target =>
      $composableBuilder(column: $table.target, builder: (column) => column);

  GeneratedColumn<double> get realizableAmount => $composableBuilder(
    column: $table.realizableAmount,
    builder: (column) => column,
  );
}

class $$MemberLoansTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MemberLoansTable,
          MemberLoanRow,
          $$MemberLoansTableFilterComposer,
          $$MemberLoansTableOrderingComposer,
          $$MemberLoansTableAnnotationComposer,
          $$MemberLoansTableCreateCompanionBuilder,
          $$MemberLoansTableUpdateCompanionBuilder,
          (
            MemberLoanRow,
            BaseReferences<_$AppDatabase, $MemberLoansTable, MemberLoanRow>,
          ),
          MemberLoanRow,
          PrefetchHooks Function()
        > {
  $$MemberLoansTableTableManager(_$AppDatabase db, $MemberLoansTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MemberLoansTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MemberLoansTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MemberLoansTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> summaryId = const Value.absent(),
                Value<int> memberId = const Value.absent(),
                Value<int> loanComponentId = const Value.absent(),
                Value<String> component = const Value.absent(),
                Value<double> due = const Value.absent(),
                Value<double?> target = const Value.absent(),
                Value<double?> realizableAmount = const Value.absent(),
              }) => MemberLoansCompanion(
                summaryId: summaryId,
                memberId: memberId,
                loanComponentId: loanComponentId,
                component: component,
                due: due,
                target: target,
                realizableAmount: realizableAmount,
              ),
          createCompanionCallback:
              ({
                Value<int> summaryId = const Value.absent(),
                required int memberId,
                required int loanComponentId,
                required String component,
                required double due,
                Value<double?> target = const Value.absent(),
                Value<double?> realizableAmount = const Value.absent(),
              }) => MemberLoansCompanion.insert(
                summaryId: summaryId,
                memberId: memberId,
                loanComponentId: loanComponentId,
                component: component,
                due: due,
                target: target,
                realizableAmount: realizableAmount,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MemberLoansTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MemberLoansTable,
      MemberLoanRow,
      $$MemberLoansTableFilterComposer,
      $$MemberLoansTableOrderingComposer,
      $$MemberLoansTableAnnotationComposer,
      $$MemberLoansTableCreateCompanionBuilder,
      $$MemberLoansTableUpdateCompanionBuilder,
      (
        MemberLoanRow,
        BaseReferences<_$AppDatabase, $MemberLoansTable, MemberLoanRow>,
      ),
      MemberLoanRow,
      PrefetchHooks Function()
    >;
typedef $$TermSavingsTableCreateCompanionBuilder =
    TermSavingsCompanion Function({
      Value<int> id,
      required int memberId,
      required String rawJson,
    });
typedef $$TermSavingsTableUpdateCompanionBuilder =
    TermSavingsCompanion Function({
      Value<int> id,
      Value<int> memberId,
      Value<String> rawJson,
    });

class $$TermSavingsTableFilterComposer
    extends Composer<_$AppDatabase, $TermSavingsTable> {
  $$TermSavingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get memberId => $composableBuilder(
    column: $table.memberId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rawJson => $composableBuilder(
    column: $table.rawJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TermSavingsTableOrderingComposer
    extends Composer<_$AppDatabase, $TermSavingsTable> {
  $$TermSavingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get memberId => $composableBuilder(
    column: $table.memberId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rawJson => $composableBuilder(
    column: $table.rawJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TermSavingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TermSavingsTable> {
  $$TermSavingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get memberId =>
      $composableBuilder(column: $table.memberId, builder: (column) => column);

  GeneratedColumn<String> get rawJson =>
      $composableBuilder(column: $table.rawJson, builder: (column) => column);
}

class $$TermSavingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TermSavingsTable,
          TermSavingRow,
          $$TermSavingsTableFilterComposer,
          $$TermSavingsTableOrderingComposer,
          $$TermSavingsTableAnnotationComposer,
          $$TermSavingsTableCreateCompanionBuilder,
          $$TermSavingsTableUpdateCompanionBuilder,
          (
            TermSavingRow,
            BaseReferences<_$AppDatabase, $TermSavingsTable, TermSavingRow>,
          ),
          TermSavingRow,
          PrefetchHooks Function()
        > {
  $$TermSavingsTableTableManager(_$AppDatabase db, $TermSavingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TermSavingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TermSavingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TermSavingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> memberId = const Value.absent(),
                Value<String> rawJson = const Value.absent(),
              }) => TermSavingsCompanion(
                id: id,
                memberId: memberId,
                rawJson: rawJson,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int memberId,
                required String rawJson,
              }) => TermSavingsCompanion.insert(
                id: id,
                memberId: memberId,
                rawJson: rawJson,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TermSavingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TermSavingsTable,
      TermSavingRow,
      $$TermSavingsTableFilterComposer,
      $$TermSavingsTableOrderingComposer,
      $$TermSavingsTableAnnotationComposer,
      $$TermSavingsTableCreateCompanionBuilder,
      $$TermSavingsTableUpdateCompanionBuilder,
      (
        TermSavingRow,
        BaseReferences<_$AppDatabase, $TermSavingsTable, TermSavingRow>,
      ),
      TermSavingRow,
      PrefetchHooks Function()
    >;
typedef $$MemberReportsTableCreateCompanionBuilder =
    MemberReportsCompanion Function({
      Value<int> id,
      required int memberId,
      Value<DateTime?> date,
      Value<double?> receipt,
      Value<double?> payment,
      Value<String?> loanNo,
      Value<DateTime?> disburseDate,
      Value<double?> disbursePrinciple,
      Value<double?> disburseServiceCharge,
      Value<double?> principalRepayment,
      Value<double?> serviceChargeRepayment,
      Value<double?> installment,
      Value<double?> principalAmount,
      Value<double?> serviceCharge,
    });
typedef $$MemberReportsTableUpdateCompanionBuilder =
    MemberReportsCompanion Function({
      Value<int> id,
      Value<int> memberId,
      Value<DateTime?> date,
      Value<double?> receipt,
      Value<double?> payment,
      Value<String?> loanNo,
      Value<DateTime?> disburseDate,
      Value<double?> disbursePrinciple,
      Value<double?> disburseServiceCharge,
      Value<double?> principalRepayment,
      Value<double?> serviceChargeRepayment,
      Value<double?> installment,
      Value<double?> principalAmount,
      Value<double?> serviceCharge,
    });

class $$MemberReportsTableFilterComposer
    extends Composer<_$AppDatabase, $MemberReportsTable> {
  $$MemberReportsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get memberId => $composableBuilder(
    column: $table.memberId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get receipt => $composableBuilder(
    column: $table.receipt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get payment => $composableBuilder(
    column: $table.payment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get loanNo => $composableBuilder(
    column: $table.loanNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get disburseDate => $composableBuilder(
    column: $table.disburseDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get disbursePrinciple => $composableBuilder(
    column: $table.disbursePrinciple,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get disburseServiceCharge => $composableBuilder(
    column: $table.disburseServiceCharge,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get principalRepayment => $composableBuilder(
    column: $table.principalRepayment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get serviceChargeRepayment => $composableBuilder(
    column: $table.serviceChargeRepayment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get installment => $composableBuilder(
    column: $table.installment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get principalAmount => $composableBuilder(
    column: $table.principalAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get serviceCharge => $composableBuilder(
    column: $table.serviceCharge,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MemberReportsTableOrderingComposer
    extends Composer<_$AppDatabase, $MemberReportsTable> {
  $$MemberReportsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get memberId => $composableBuilder(
    column: $table.memberId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get receipt => $composableBuilder(
    column: $table.receipt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get payment => $composableBuilder(
    column: $table.payment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get loanNo => $composableBuilder(
    column: $table.loanNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get disburseDate => $composableBuilder(
    column: $table.disburseDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get disbursePrinciple => $composableBuilder(
    column: $table.disbursePrinciple,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get disburseServiceCharge => $composableBuilder(
    column: $table.disburseServiceCharge,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get principalRepayment => $composableBuilder(
    column: $table.principalRepayment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get serviceChargeRepayment => $composableBuilder(
    column: $table.serviceChargeRepayment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get installment => $composableBuilder(
    column: $table.installment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get principalAmount => $composableBuilder(
    column: $table.principalAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get serviceCharge => $composableBuilder(
    column: $table.serviceCharge,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MemberReportsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MemberReportsTable> {
  $$MemberReportsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get memberId =>
      $composableBuilder(column: $table.memberId, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<double> get receipt =>
      $composableBuilder(column: $table.receipt, builder: (column) => column);

  GeneratedColumn<double> get payment =>
      $composableBuilder(column: $table.payment, builder: (column) => column);

  GeneratedColumn<String> get loanNo =>
      $composableBuilder(column: $table.loanNo, builder: (column) => column);

  GeneratedColumn<DateTime> get disburseDate => $composableBuilder(
    column: $table.disburseDate,
    builder: (column) => column,
  );

  GeneratedColumn<double> get disbursePrinciple => $composableBuilder(
    column: $table.disbursePrinciple,
    builder: (column) => column,
  );

  GeneratedColumn<double> get disburseServiceCharge => $composableBuilder(
    column: $table.disburseServiceCharge,
    builder: (column) => column,
  );

  GeneratedColumn<double> get principalRepayment => $composableBuilder(
    column: $table.principalRepayment,
    builder: (column) => column,
  );

  GeneratedColumn<double> get serviceChargeRepayment => $composableBuilder(
    column: $table.serviceChargeRepayment,
    builder: (column) => column,
  );

  GeneratedColumn<double> get installment => $composableBuilder(
    column: $table.installment,
    builder: (column) => column,
  );

  GeneratedColumn<double> get principalAmount => $composableBuilder(
    column: $table.principalAmount,
    builder: (column) => column,
  );

  GeneratedColumn<double> get serviceCharge => $composableBuilder(
    column: $table.serviceCharge,
    builder: (column) => column,
  );
}

class $$MemberReportsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MemberReportsTable,
          MemberReportRow,
          $$MemberReportsTableFilterComposer,
          $$MemberReportsTableOrderingComposer,
          $$MemberReportsTableAnnotationComposer,
          $$MemberReportsTableCreateCompanionBuilder,
          $$MemberReportsTableUpdateCompanionBuilder,
          (
            MemberReportRow,
            BaseReferences<_$AppDatabase, $MemberReportsTable, MemberReportRow>,
          ),
          MemberReportRow,
          PrefetchHooks Function()
        > {
  $$MemberReportsTableTableManager(_$AppDatabase db, $MemberReportsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MemberReportsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MemberReportsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MemberReportsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> memberId = const Value.absent(),
                Value<DateTime?> date = const Value.absent(),
                Value<double?> receipt = const Value.absent(),
                Value<double?> payment = const Value.absent(),
                Value<String?> loanNo = const Value.absent(),
                Value<DateTime?> disburseDate = const Value.absent(),
                Value<double?> disbursePrinciple = const Value.absent(),
                Value<double?> disburseServiceCharge = const Value.absent(),
                Value<double?> principalRepayment = const Value.absent(),
                Value<double?> serviceChargeRepayment = const Value.absent(),
                Value<double?> installment = const Value.absent(),
                Value<double?> principalAmount = const Value.absent(),
                Value<double?> serviceCharge = const Value.absent(),
              }) => MemberReportsCompanion(
                id: id,
                memberId: memberId,
                date: date,
                receipt: receipt,
                payment: payment,
                loanNo: loanNo,
                disburseDate: disburseDate,
                disbursePrinciple: disbursePrinciple,
                disburseServiceCharge: disburseServiceCharge,
                principalRepayment: principalRepayment,
                serviceChargeRepayment: serviceChargeRepayment,
                installment: installment,
                principalAmount: principalAmount,
                serviceCharge: serviceCharge,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int memberId,
                Value<DateTime?> date = const Value.absent(),
                Value<double?> receipt = const Value.absent(),
                Value<double?> payment = const Value.absent(),
                Value<String?> loanNo = const Value.absent(),
                Value<DateTime?> disburseDate = const Value.absent(),
                Value<double?> disbursePrinciple = const Value.absent(),
                Value<double?> disburseServiceCharge = const Value.absent(),
                Value<double?> principalRepayment = const Value.absent(),
                Value<double?> serviceChargeRepayment = const Value.absent(),
                Value<double?> installment = const Value.absent(),
                Value<double?> principalAmount = const Value.absent(),
                Value<double?> serviceCharge = const Value.absent(),
              }) => MemberReportsCompanion.insert(
                id: id,
                memberId: memberId,
                date: date,
                receipt: receipt,
                payment: payment,
                loanNo: loanNo,
                disburseDate: disburseDate,
                disbursePrinciple: disbursePrinciple,
                disburseServiceCharge: disburseServiceCharge,
                principalRepayment: principalRepayment,
                serviceChargeRepayment: serviceChargeRepayment,
                installment: installment,
                principalAmount: principalAmount,
                serviceCharge: serviceCharge,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MemberReportsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MemberReportsTable,
      MemberReportRow,
      $$MemberReportsTableFilterComposer,
      $$MemberReportsTableOrderingComposer,
      $$MemberReportsTableAnnotationComposer,
      $$MemberReportsTableCreateCompanionBuilder,
      $$MemberReportsTableUpdateCompanionBuilder,
      (
        MemberReportRow,
        BaseReferences<_$AppDatabase, $MemberReportsTable, MemberReportRow>,
      ),
      MemberReportRow,
      PrefetchHooks Function()
    >;
typedef $$LoanComponentsTableCreateCompanionBuilder =
    LoanComponentsCompanion Function({
      Value<int> id,
      required String name,
      Value<String?> paymentFrequency,
      Value<double?> minimumLimit,
      Value<double?> maximumLimit,
      Value<String?> loanType,
    });
typedef $$LoanComponentsTableUpdateCompanionBuilder =
    LoanComponentsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String?> paymentFrequency,
      Value<double?> minimumLimit,
      Value<double?> maximumLimit,
      Value<String?> loanType,
    });

class $$LoanComponentsTableFilterComposer
    extends Composer<_$AppDatabase, $LoanComponentsTable> {
  $$LoanComponentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paymentFrequency => $composableBuilder(
    column: $table.paymentFrequency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get minimumLimit => $composableBuilder(
    column: $table.minimumLimit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get maximumLimit => $composableBuilder(
    column: $table.maximumLimit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get loanType => $composableBuilder(
    column: $table.loanType,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LoanComponentsTableOrderingComposer
    extends Composer<_$AppDatabase, $LoanComponentsTable> {
  $$LoanComponentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paymentFrequency => $composableBuilder(
    column: $table.paymentFrequency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get minimumLimit => $composableBuilder(
    column: $table.minimumLimit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get maximumLimit => $composableBuilder(
    column: $table.maximumLimit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get loanType => $composableBuilder(
    column: $table.loanType,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LoanComponentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LoanComponentsTable> {
  $$LoanComponentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get paymentFrequency => $composableBuilder(
    column: $table.paymentFrequency,
    builder: (column) => column,
  );

  GeneratedColumn<double> get minimumLimit => $composableBuilder(
    column: $table.minimumLimit,
    builder: (column) => column,
  );

  GeneratedColumn<double> get maximumLimit => $composableBuilder(
    column: $table.maximumLimit,
    builder: (column) => column,
  );

  GeneratedColumn<String> get loanType =>
      $composableBuilder(column: $table.loanType, builder: (column) => column);
}

class $$LoanComponentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LoanComponentsTable,
          LoanComponentRow,
          $$LoanComponentsTableFilterComposer,
          $$LoanComponentsTableOrderingComposer,
          $$LoanComponentsTableAnnotationComposer,
          $$LoanComponentsTableCreateCompanionBuilder,
          $$LoanComponentsTableUpdateCompanionBuilder,
          (
            LoanComponentRow,
            BaseReferences<
              _$AppDatabase,
              $LoanComponentsTable,
              LoanComponentRow
            >,
          ),
          LoanComponentRow,
          PrefetchHooks Function()
        > {
  $$LoanComponentsTableTableManager(
    _$AppDatabase db,
    $LoanComponentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LoanComponentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LoanComponentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LoanComponentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> paymentFrequency = const Value.absent(),
                Value<double?> minimumLimit = const Value.absent(),
                Value<double?> maximumLimit = const Value.absent(),
                Value<String?> loanType = const Value.absent(),
              }) => LoanComponentsCompanion(
                id: id,
                name: name,
                paymentFrequency: paymentFrequency,
                minimumLimit: minimumLimit,
                maximumLimit: maximumLimit,
                loanType: loanType,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String?> paymentFrequency = const Value.absent(),
                Value<double?> minimumLimit = const Value.absent(),
                Value<double?> maximumLimit = const Value.absent(),
                Value<String?> loanType = const Value.absent(),
              }) => LoanComponentsCompanion.insert(
                id: id,
                name: name,
                paymentFrequency: paymentFrequency,
                minimumLimit: minimumLimit,
                maximumLimit: maximumLimit,
                loanType: loanType,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LoanComponentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LoanComponentsTable,
      LoanComponentRow,
      $$LoanComponentsTableFilterComposer,
      $$LoanComponentsTableOrderingComposer,
      $$LoanComponentsTableAnnotationComposer,
      $$LoanComponentsTableCreateCompanionBuilder,
      $$LoanComponentsTableUpdateCompanionBuilder,
      (
        LoanComponentRow,
        BaseReferences<_$AppDatabase, $LoanComponentsTable, LoanComponentRow>,
      ),
      LoanComponentRow,
      PrefetchHooks Function()
    >;
typedef $$LoanPurposesTableCreateCompanionBuilder =
    LoanPurposesCompanion Function({Value<int> id, required String name});
typedef $$LoanPurposesTableUpdateCompanionBuilder =
    LoanPurposesCompanion Function({Value<int> id, Value<String> name});

class $$LoanPurposesTableFilterComposer
    extends Composer<_$AppDatabase, $LoanPurposesTable> {
  $$LoanPurposesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LoanPurposesTableOrderingComposer
    extends Composer<_$AppDatabase, $LoanPurposesTable> {
  $$LoanPurposesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LoanPurposesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LoanPurposesTable> {
  $$LoanPurposesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);
}

class $$LoanPurposesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LoanPurposesTable,
          LoanPurposeRow,
          $$LoanPurposesTableFilterComposer,
          $$LoanPurposesTableOrderingComposer,
          $$LoanPurposesTableAnnotationComposer,
          $$LoanPurposesTableCreateCompanionBuilder,
          $$LoanPurposesTableUpdateCompanionBuilder,
          (
            LoanPurposeRow,
            BaseReferences<_$AppDatabase, $LoanPurposesTable, LoanPurposeRow>,
          ),
          LoanPurposeRow,
          PrefetchHooks Function()
        > {
  $$LoanPurposesTableTableManager(_$AppDatabase db, $LoanPurposesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LoanPurposesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LoanPurposesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LoanPurposesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
              }) => LoanPurposesCompanion(id: id, name: name),
          createCompanionCallback:
              ({Value<int> id = const Value.absent(), required String name}) =>
                  LoanPurposesCompanion.insert(id: id, name: name),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LoanPurposesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LoanPurposesTable,
      LoanPurposeRow,
      $$LoanPurposesTableFilterComposer,
      $$LoanPurposesTableOrderingComposer,
      $$LoanPurposesTableAnnotationComposer,
      $$LoanPurposesTableCreateCompanionBuilder,
      $$LoanPurposesTableUpdateCompanionBuilder,
      (
        LoanPurposeRow,
        BaseReferences<_$AppDatabase, $LoanPurposesTable, LoanPurposeRow>,
      ),
      LoanPurposeRow,
      PrefetchHooks Function()
    >;
typedef $$OutboxEntriesTableCreateCompanionBuilder =
    OutboxEntriesCompanion Function({
      Value<int> id,
      required OutboxType type,
      Value<OutboxStatus> status,
      required String payloadJson,
      required String idempotencyKey,
      Value<int> attempts,
      Value<String?> lastError,
      required DateTime createdAt,
      required DateTime workingDate,
    });
typedef $$OutboxEntriesTableUpdateCompanionBuilder =
    OutboxEntriesCompanion Function({
      Value<int> id,
      Value<OutboxType> type,
      Value<OutboxStatus> status,
      Value<String> payloadJson,
      Value<String> idempotencyKey,
      Value<int> attempts,
      Value<String?> lastError,
      Value<DateTime> createdAt,
      Value<DateTime> workingDate,
    });

class $$OutboxEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $OutboxEntriesTable> {
  $$OutboxEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<OutboxType, OutboxType, String> get type =>
      $composableBuilder(
        column: $table.type,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<OutboxStatus, OutboxStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get workingDate => $composableBuilder(
    column: $table.workingDate,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OutboxEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $OutboxEntriesTable> {
  $$OutboxEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get workingDate => $composableBuilder(
    column: $table.workingDate,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OutboxEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $OutboxEntriesTable> {
  $$OutboxEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<OutboxType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumnWithTypeConverter<OutboxStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => column,
  );

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get workingDate => $composableBuilder(
    column: $table.workingDate,
    builder: (column) => column,
  );
}

class $$OutboxEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OutboxEntriesTable,
          OutboxRow,
          $$OutboxEntriesTableFilterComposer,
          $$OutboxEntriesTableOrderingComposer,
          $$OutboxEntriesTableAnnotationComposer,
          $$OutboxEntriesTableCreateCompanionBuilder,
          $$OutboxEntriesTableUpdateCompanionBuilder,
          (
            OutboxRow,
            BaseReferences<_$AppDatabase, $OutboxEntriesTable, OutboxRow>,
          ),
          OutboxRow,
          PrefetchHooks Function()
        > {
  $$OutboxEntriesTableTableManager(_$AppDatabase db, $OutboxEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutboxEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutboxEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutboxEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<OutboxType> type = const Value.absent(),
                Value<OutboxStatus> status = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<String> idempotencyKey = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> workingDate = const Value.absent(),
              }) => OutboxEntriesCompanion(
                id: id,
                type: type,
                status: status,
                payloadJson: payloadJson,
                idempotencyKey: idempotencyKey,
                attempts: attempts,
                lastError: lastError,
                createdAt: createdAt,
                workingDate: workingDate,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required OutboxType type,
                Value<OutboxStatus> status = const Value.absent(),
                required String payloadJson,
                required String idempotencyKey,
                Value<int> attempts = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                required DateTime createdAt,
                required DateTime workingDate,
              }) => OutboxEntriesCompanion.insert(
                id: id,
                type: type,
                status: status,
                payloadJson: payloadJson,
                idempotencyKey: idempotencyKey,
                attempts: attempts,
                lastError: lastError,
                createdAt: createdAt,
                workingDate: workingDate,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OutboxEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OutboxEntriesTable,
      OutboxRow,
      $$OutboxEntriesTableFilterComposer,
      $$OutboxEntriesTableOrderingComposer,
      $$OutboxEntriesTableAnnotationComposer,
      $$OutboxEntriesTableCreateCompanionBuilder,
      $$OutboxEntriesTableUpdateCompanionBuilder,
      (
        OutboxRow,
        BaseReferences<_$AppDatabase, $OutboxEntriesTable, OutboxRow>,
      ),
      OutboxRow,
      PrefetchHooks Function()
    >;
typedef $$CollectionRecordsTableCreateCompanionBuilder =
    CollectionRecordsCompanion Function({
      Value<int> id,
      Value<int?> outboxId,
      required int memberId,
      required int groupId,
      required int registerId,
      required int officeId,
      required DateTime workingDate,
      Value<double> compulsorySaving,
      Value<double> voluntarySaving,
      Value<double> loanAmount,
      Value<double> termSavingAmount,
      Value<double> compulsorySavingRefund,
      Value<double> voluntarySavingRefund,
      required double totalAmount,
      required DateTime createdAt,
    });
typedef $$CollectionRecordsTableUpdateCompanionBuilder =
    CollectionRecordsCompanion Function({
      Value<int> id,
      Value<int?> outboxId,
      Value<int> memberId,
      Value<int> groupId,
      Value<int> registerId,
      Value<int> officeId,
      Value<DateTime> workingDate,
      Value<double> compulsorySaving,
      Value<double> voluntarySaving,
      Value<double> loanAmount,
      Value<double> termSavingAmount,
      Value<double> compulsorySavingRefund,
      Value<double> voluntarySavingRefund,
      Value<double> totalAmount,
      Value<DateTime> createdAt,
    });

class $$CollectionRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $CollectionRecordsTable> {
  $$CollectionRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get outboxId => $composableBuilder(
    column: $table.outboxId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get memberId => $composableBuilder(
    column: $table.memberId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get registerId => $composableBuilder(
    column: $table.registerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get officeId => $composableBuilder(
    column: $table.officeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get workingDate => $composableBuilder(
    column: $table.workingDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get compulsorySaving => $composableBuilder(
    column: $table.compulsorySaving,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get voluntarySaving => $composableBuilder(
    column: $table.voluntarySaving,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get loanAmount => $composableBuilder(
    column: $table.loanAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get termSavingAmount => $composableBuilder(
    column: $table.termSavingAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get compulsorySavingRefund => $composableBuilder(
    column: $table.compulsorySavingRefund,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get voluntarySavingRefund => $composableBuilder(
    column: $table.voluntarySavingRefund,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalAmount => $composableBuilder(
    column: $table.totalAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CollectionRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $CollectionRecordsTable> {
  $$CollectionRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get outboxId => $composableBuilder(
    column: $table.outboxId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get memberId => $composableBuilder(
    column: $table.memberId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get registerId => $composableBuilder(
    column: $table.registerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get officeId => $composableBuilder(
    column: $table.officeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get workingDate => $composableBuilder(
    column: $table.workingDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get compulsorySaving => $composableBuilder(
    column: $table.compulsorySaving,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get voluntarySaving => $composableBuilder(
    column: $table.voluntarySaving,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get loanAmount => $composableBuilder(
    column: $table.loanAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get termSavingAmount => $composableBuilder(
    column: $table.termSavingAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get compulsorySavingRefund => $composableBuilder(
    column: $table.compulsorySavingRefund,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get voluntarySavingRefund => $composableBuilder(
    column: $table.voluntarySavingRefund,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalAmount => $composableBuilder(
    column: $table.totalAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CollectionRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CollectionRecordsTable> {
  $$CollectionRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get outboxId =>
      $composableBuilder(column: $table.outboxId, builder: (column) => column);

  GeneratedColumn<int> get memberId =>
      $composableBuilder(column: $table.memberId, builder: (column) => column);

  GeneratedColumn<int> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<int> get registerId => $composableBuilder(
    column: $table.registerId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get officeId =>
      $composableBuilder(column: $table.officeId, builder: (column) => column);

  GeneratedColumn<DateTime> get workingDate => $composableBuilder(
    column: $table.workingDate,
    builder: (column) => column,
  );

  GeneratedColumn<double> get compulsorySaving => $composableBuilder(
    column: $table.compulsorySaving,
    builder: (column) => column,
  );

  GeneratedColumn<double> get voluntarySaving => $composableBuilder(
    column: $table.voluntarySaving,
    builder: (column) => column,
  );

  GeneratedColumn<double> get loanAmount => $composableBuilder(
    column: $table.loanAmount,
    builder: (column) => column,
  );

  GeneratedColumn<double> get termSavingAmount => $composableBuilder(
    column: $table.termSavingAmount,
    builder: (column) => column,
  );

  GeneratedColumn<double> get compulsorySavingRefund => $composableBuilder(
    column: $table.compulsorySavingRefund,
    builder: (column) => column,
  );

  GeneratedColumn<double> get voluntarySavingRefund => $composableBuilder(
    column: $table.voluntarySavingRefund,
    builder: (column) => column,
  );

  GeneratedColumn<double> get totalAmount => $composableBuilder(
    column: $table.totalAmount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$CollectionRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CollectionRecordsTable,
          CollectionRow,
          $$CollectionRecordsTableFilterComposer,
          $$CollectionRecordsTableOrderingComposer,
          $$CollectionRecordsTableAnnotationComposer,
          $$CollectionRecordsTableCreateCompanionBuilder,
          $$CollectionRecordsTableUpdateCompanionBuilder,
          (
            CollectionRow,
            BaseReferences<
              _$AppDatabase,
              $CollectionRecordsTable,
              CollectionRow
            >,
          ),
          CollectionRow,
          PrefetchHooks Function()
        > {
  $$CollectionRecordsTableTableManager(
    _$AppDatabase db,
    $CollectionRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CollectionRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CollectionRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CollectionRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> outboxId = const Value.absent(),
                Value<int> memberId = const Value.absent(),
                Value<int> groupId = const Value.absent(),
                Value<int> registerId = const Value.absent(),
                Value<int> officeId = const Value.absent(),
                Value<DateTime> workingDate = const Value.absent(),
                Value<double> compulsorySaving = const Value.absent(),
                Value<double> voluntarySaving = const Value.absent(),
                Value<double> loanAmount = const Value.absent(),
                Value<double> termSavingAmount = const Value.absent(),
                Value<double> compulsorySavingRefund = const Value.absent(),
                Value<double> voluntarySavingRefund = const Value.absent(),
                Value<double> totalAmount = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => CollectionRecordsCompanion(
                id: id,
                outboxId: outboxId,
                memberId: memberId,
                groupId: groupId,
                registerId: registerId,
                officeId: officeId,
                workingDate: workingDate,
                compulsorySaving: compulsorySaving,
                voluntarySaving: voluntarySaving,
                loanAmount: loanAmount,
                termSavingAmount: termSavingAmount,
                compulsorySavingRefund: compulsorySavingRefund,
                voluntarySavingRefund: voluntarySavingRefund,
                totalAmount: totalAmount,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> outboxId = const Value.absent(),
                required int memberId,
                required int groupId,
                required int registerId,
                required int officeId,
                required DateTime workingDate,
                Value<double> compulsorySaving = const Value.absent(),
                Value<double> voluntarySaving = const Value.absent(),
                Value<double> loanAmount = const Value.absent(),
                Value<double> termSavingAmount = const Value.absent(),
                Value<double> compulsorySavingRefund = const Value.absent(),
                Value<double> voluntarySavingRefund = const Value.absent(),
                required double totalAmount,
                required DateTime createdAt,
              }) => CollectionRecordsCompanion.insert(
                id: id,
                outboxId: outboxId,
                memberId: memberId,
                groupId: groupId,
                registerId: registerId,
                officeId: officeId,
                workingDate: workingDate,
                compulsorySaving: compulsorySaving,
                voluntarySaving: voluntarySaving,
                loanAmount: loanAmount,
                termSavingAmount: termSavingAmount,
                compulsorySavingRefund: compulsorySavingRefund,
                voluntarySavingRefund: voluntarySavingRefund,
                totalAmount: totalAmount,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CollectionRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CollectionRecordsTable,
      CollectionRow,
      $$CollectionRecordsTableFilterComposer,
      $$CollectionRecordsTableOrderingComposer,
      $$CollectionRecordsTableAnnotationComposer,
      $$CollectionRecordsTableCreateCompanionBuilder,
      $$CollectionRecordsTableUpdateCompanionBuilder,
      (
        CollectionRow,
        BaseReferences<_$AppDatabase, $CollectionRecordsTable, CollectionRow>,
      ),
      CollectionRow,
      PrefetchHooks Function()
    >;
typedef $$MemberLookupsTableCreateCompanionBuilder =
    MemberLookupsCompanion Function({
      required String key,
      required String dataJson,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$MemberLookupsTableUpdateCompanionBuilder =
    MemberLookupsCompanion Function({
      Value<String> key,
      Value<String> dataJson,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$MemberLookupsTableFilterComposer
    extends Composer<_$AppDatabase, $MemberLookupsTable> {
  $$MemberLookupsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dataJson => $composableBuilder(
    column: $table.dataJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MemberLookupsTableOrderingComposer
    extends Composer<_$AppDatabase, $MemberLookupsTable> {
  $$MemberLookupsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dataJson => $composableBuilder(
    column: $table.dataJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MemberLookupsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MemberLookupsTable> {
  $$MemberLookupsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get dataJson =>
      $composableBuilder(column: $table.dataJson, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$MemberLookupsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MemberLookupsTable,
          MemberLookupRow,
          $$MemberLookupsTableFilterComposer,
          $$MemberLookupsTableOrderingComposer,
          $$MemberLookupsTableAnnotationComposer,
          $$MemberLookupsTableCreateCompanionBuilder,
          $$MemberLookupsTableUpdateCompanionBuilder,
          (
            MemberLookupRow,
            BaseReferences<_$AppDatabase, $MemberLookupsTable, MemberLookupRow>,
          ),
          MemberLookupRow,
          PrefetchHooks Function()
        > {
  $$MemberLookupsTableTableManager(_$AppDatabase db, $MemberLookupsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MemberLookupsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MemberLookupsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MemberLookupsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> dataJson = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MemberLookupsCompanion(
                key: key,
                dataJson: dataJson,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String dataJson,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => MemberLookupsCompanion.insert(
                key: key,
                dataJson: dataJson,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MemberLookupsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MemberLookupsTable,
      MemberLookupRow,
      $$MemberLookupsTableFilterComposer,
      $$MemberLookupsTableOrderingComposer,
      $$MemberLookupsTableAnnotationComposer,
      $$MemberLookupsTableCreateCompanionBuilder,
      $$MemberLookupsTableUpdateCompanionBuilder,
      (
        MemberLookupRow,
        BaseReferences<_$AppDatabase, $MemberLookupsTable, MemberLookupRow>,
      ),
      MemberLookupRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$RegistersTableTableManager get registers =>
      $$RegistersTableTableManager(_db, _db.registers);
  $$GroupsTableTableManager get groups =>
      $$GroupsTableTableManager(_db, _db.groups);
  $$MembersTableTableManager get members =>
      $$MembersTableTableManager(_db, _db.members);
  $$MemberLoansTableTableManager get memberLoans =>
      $$MemberLoansTableTableManager(_db, _db.memberLoans);
  $$TermSavingsTableTableManager get termSavings =>
      $$TermSavingsTableTableManager(_db, _db.termSavings);
  $$MemberReportsTableTableManager get memberReports =>
      $$MemberReportsTableTableManager(_db, _db.memberReports);
  $$LoanComponentsTableTableManager get loanComponents =>
      $$LoanComponentsTableTableManager(_db, _db.loanComponents);
  $$LoanPurposesTableTableManager get loanPurposes =>
      $$LoanPurposesTableTableManager(_db, _db.loanPurposes);
  $$OutboxEntriesTableTableManager get outboxEntries =>
      $$OutboxEntriesTableTableManager(_db, _db.outboxEntries);
  $$CollectionRecordsTableTableManager get collectionRecords =>
      $$CollectionRecordsTableTableManager(_db, _db.collectionRecords);
  $$MemberLookupsTableTableManager get memberLookups =>
      $$MemberLookupsTableTableManager(_db, _db.memberLookups);
}
