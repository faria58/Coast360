import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';

import '../../../features/member_entry/data/models/member_dropdowns.dart';
import '../../../features/sync/data/models/export_models.dart';
import '../app_database.dart';
import '../tables/sync_tables.dart';

part 'lookup_dao.g.dart';

@lazySingleton
@DriftAccessor(tables: [MemberLookups])
class LookupDao extends DatabaseAccessor<AppDatabase> with _$LookupDaoMixin {
  LookupDao(super.db);

  static const _allDropdownsKey = 'all_dropdowns';

  Future<void> saveDropdownData(MemberDropdownData data) async {
    final existing = await getDropdownData();
    final categories = Map<String, List<MemberDropdownOption>>.from(
      existing?.categories ?? const {},
    );
    for (final entry in data.categories.entries) {
      if (entry.value.isNotEmpty) {
        categories[entry.key] = entry.value;
      }
    }
    final merged = MemberDropdownData(
      categories: categories,
      defaults: data.defaults,
    );
    await into(memberLookups).insert(
      MemberLookupsCompanion.insert(
        key: _allDropdownsKey,
        dataJson: jsonEncode(merged.toJson()),
        updatedAt: DateTime.now(),
      ),
      mode: InsertMode.insertOrReplace,
    );
  }

  Future<MemberDropdownData?> getDropdownData() async {
    final query = select(memberLookups)..where((t) => t.key.equals(_allDropdownsKey));
    final row = await query.getSingleOrNull();
    if (row == null) return null;
    try {
      final json = jsonDecode(row.dataJson) as Map<String, dynamic>;
      return MemberDropdownData.fromJson(json);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveGeoChildren(int parentId, List<MemberDropdownOption> children) async {
    await into(memberLookups).insert(
      MemberLookupsCompanion.insert(
        key: 'geo_$parentId',
        dataJson: jsonEncode(children.map((c) => c.toJson()).toList()),
        updatedAt: DateTime.now(),
      ),
      mode: InsertMode.insertOrReplace,
    );
  }

  Future<void> saveAllGeoChildren(
    Map<int, List<MemberDropdownOption>> childrenByParent,
  ) async {
    await batch((b) {
      final now = DateTime.now();
      for (final entry in childrenByParent.entries) {
        b.insert(
          memberLookups,
          MemberLookupsCompanion.insert(
            key: 'geo_${entry.key}',
            dataJson: jsonEncode(entry.value.map((c) => c.toJson()).toList()),
            updatedAt: now,
          ),
          mode: InsertMode.insertOrReplace,
        );
      }
    });
  }

  Future<List<MemberDropdownOption>> getGeoChildren(int parentId) async {
    final query = select(memberLookups)..where((t) => t.key.equals('geo_$parentId'));
    final row = await query.getSingleOrNull();
    if (row == null) return const [];
    try {
      final list = jsonDecode(row.dataJson) as List;
      return list
          .map((item) => MemberDropdownOption.fromJson(item as Map<String, dynamic>))
          .whereType<MemberDropdownOption>()
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<MemberDropdownData> saveFromExport(ExportModel export) async {
    final existingData = await getDropdownData() ?? const MemberDropdownData();
    final categories =
        Map<String, List<MemberDropdownOption>>.from(existingData.categories);

    if (export.academicQualification != null &&
        export.academicQualification!.isNotEmpty) {
      categories['academicQualification'] = export.academicQualification!
          .map(MemberDropdownOption.fromJson)
          .whereType<MemberDropdownOption>()
          .toList();
    }

    if (export.remarks != null && export.remarks!.isNotEmpty) {
      final list = export.remarks!
          .map(MemberDropdownOption.fromJson)
          .whereType<MemberDropdownOption>()
          .toList();
      categories['remarks'] = list;
    }

    if (export.groups != null && export.groups!.isNotEmpty) {
      final groupOptions = export.groups!
          .map((g) => MemberDropdownOption(
                value: g.groupId,
                text: g.groupName,
              ))
          .toList();
      categories['group'] = groupOptions;
      categories['groups'] = groupOptions;
    }

    if (export.maritalStatus != null && export.maritalStatus!.isNotEmpty) {
      categories['maritalStatus'] = export.maritalStatus!
          .map(MemberDropdownOption.fromJson)
          .whereType<MemberDropdownOption>()
          .toList();
    }

    if (export.gender != null && export.gender!.isNotEmpty) {
      categories['gender'] = export.gender!
          .map(MemberDropdownOption.fromJson)
          .whereType<MemberDropdownOption>()
          .toList();
    }

    if (export.occupation != null && export.occupation!.isNotEmpty) {
      categories['occupation'] = export.occupation!
          .map(MemberDropdownOption.fromJson)
          .whereType<MemberDropdownOption>()
          .toList();
    }

    if (categories['country'] == null || categories['country']!.isEmpty) {
      categories['country'] = const [
        MemberDropdownOption(value: 1, text: 'Bangladesh', selected: true),
      ];
    }

    if (export.geolocations != null && export.geolocations!.isNotEmpty) {
      final divisions = <MemberDropdownOption>[];
      final childrenByParent = <int, List<MemberDropdownOption>>{};

      for (final geo in export.geolocations!) {
        final option = MemberDropdownOption(
          value: geo.geoLocationId,
          text: geo.geoLocationName,
          code: geo.geoLocationCode,
        );

        if (geo.parentId == null || geo.geoLocationType == 1) {
          divisions.add(option);
        } else {
          childrenByParent.putIfAbsent(geo.parentId!, () => []).add(option);
        }
      }

      if (divisions.isNotEmpty) {
        categories['division'] = divisions;
      }
      if (childrenByParent.isNotEmpty) {
        await saveAllGeoChildren(childrenByParent);
      }
    }

    final defaults = MemberFormDefaults(
      admissionFee: existingData.defaults.admissionFee,
      passbookFee: existingData.defaults.passbookFee,
      securitySavingTarget: existingData.defaults.securitySavingTarget,
      volunteerSavingTarget: existingData.defaults.volunteerSavingTarget,
      presentCountryId: existingData.defaults.presentCountryId,
    );

    final updated = MemberDropdownData(
      categories: categories,
      defaults: defaults,
    );
    await saveDropdownData(updated);
    return updated;
  }

  Future<void> clearLookups() async {
    await delete(memberLookups).go();
  }
}
