import 'package:coast_mfi/features/authentication/domain/entities/module_access.dart';
import 'package:flutter_test/flutter_test.dart';

/// The live account's actual modules (user 4899, Omer Faruk, Sonarpara).
const _liveModules = [
  OfficerModule(
    moduleId: 1,
    name: 'Administration',
    title: 'Administration & Security',
    url: 'adm',
    roleIds: [18],
    displayOrder: 1,
  ),
  OfficerModule(
    moduleId: 2,
    name: 'Global Setup',
    title: 'Global Setup',
    url: 'gs',
    roleIds: [19],
    displayOrder: 2,
  ),
  OfficerModule(
    moduleId: 3,
    name: 'Human Resources',
    title: 'Human Resources Management System',
    url: 'hr',
    roleIds: [20],
    displayOrder: 3,
  ),
  OfficerModule(
    moduleId: 4,
    name: 'Micro Finance',
    title: 'Micro Finance Management System',
    url: 'mf',
    roleIds: [27],
    displayOrder: 4,
  ),
  OfficerModule(
    moduleId: 6,
    name: 'Accounts',
    title: 'Accounts Management system',
    url: 'ac',
    roleIds: [22, 31],
    displayOrder: 6,
  ),
];

void main() {
  group('with the live account', () {
    const access = ModuleAccess(_liveModules);

    test('grants every field feature via Micro Finance', () {
      expect(access.hasMicroFinance, isTrue);
      for (final feature in MobileFeature.values) {
        expect(access.can(feature), isTrue, reason: feature.name);
      }
    });

    test('lists the four web-only modules separately', () {
      // These are real access the officer holds that this app does not
      // implement. They are named on the dashboard rather than silently
      // dropped, so it does not look like the app is hiding them.
      expect(access.webOnlyModules.map((m) => m.name), [
        'Administration',
        'Global Setup',
        'Human Resources',
        'Accounts',
      ]);
    });

    test('web-only modules come back in the server display order', () {
      final orders = access.webOnlyModules.map((m) => m.displayOrder).toList();
      expect(orders, orderedEquals(List.of(orders)..sort()));
    });
  });

  group('without Micro Finance', () {
    const access = ModuleAccess([
      OfficerModule(
        moduleId: 6,
        name: 'Accounts',
        title: 'Accounts Management system',
        url: 'ac',
        roleIds: [22, 31],
      ),
    ]);

    test('grants no field feature', () {
      expect(access.hasMicroFinance, isFalse);
      for (final feature in MobileFeature.values) {
        expect(access.can(feature), isFalse, reason: feature.name);
      }
    });
  });

  test('an account with no modules grants nothing', () {
    const access = ModuleAccess([]);
    expect(access.hasMicroFinance, isFalse);
    expect(access.can(MobileFeature.collection), isFalse);
    expect(access.webOnlyModules, isEmpty);
  });

  test('module lookup ignores case', () {
    const access = ModuleAccess([
      OfficerModule(
        moduleId: 4,
        name: 'Micro Finance',
        title: '',
        url: 'MF',
        roleIds: [27],
      ),
    ]);
    expect(access.hasMicroFinance, isTrue);
  });
}
