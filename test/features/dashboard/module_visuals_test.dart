import 'package:coast_mfi/config/theme/app_colors.dart';
import 'package:coast_mfi/features/authentication/domain/entities/module_access.dart';
import 'package:coast_mfi/features/dashboard/presentation/widgets/module_visuals.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The five modules exactly as the live login response sends them, including
/// the trailing space in Micro Finance's icon class.
const _liveModules = [
  OfficerModule(
    moduleId: 1,
    name: 'Administration',
    title: 'Administration & Security',
    url: 'adm',
    roleIds: [18],
    displayOrder: 1,
    iconClass: 'fab fa-autoprefixer',
    colorClass: 'bg-primary',
  ),
  OfficerModule(
    moduleId: 2,
    name: 'Global Setup',
    title: 'Global Setup',
    url: 'gs',
    roleIds: [19],
    displayOrder: 2,
    iconClass: 'fas fa-globe',
    colorClass: 'bg-secondary',
  ),
  OfficerModule(
    moduleId: 3,
    name: 'Human Resources',
    title: 'Human Resources Management System',
    url: 'hr',
    roleIds: [20],
    displayOrder: 3,
    iconClass: 'fa fa-users',
    colorClass: 'bg-success',
  ),
  OfficerModule(
    moduleId: 4,
    name: 'Micro Finance',
    title: 'Micro Finance Management System',
    url: 'mf',
    roleIds: [27],
    displayOrder: 4,
    // Note the trailing space — this is verbatim from the server.
    iconClass: 'fa fa-university ',
    colorClass: 'bg-warning',
  ),
  OfficerModule(
    moduleId: 6,
    name: 'Accounts',
    title: 'Accounts Management system',
    url: 'ac',
    roleIds: [22, 31],
    displayOrder: 6,
    iconClass: 'fa-brands fa-accusoft',
    colorClass: 'bg-info',
  ),
];

OfficerModule _byName(String name) =>
    _liveModules.firstWhere((m) => m.name == name);

void main() {
  group('icons', () {
    test('every live module resolves to a specific icon', () {
      // None may fall through to the generic placeholder — a screen of
      // identical grey squares would be worse than no icons at all.
      for (final module in _liveModules) {
        expect(
          ModuleVisuals.iconFor(module),
          isNot(Icons.widgets_outlined),
          reason: module.name,
        );
      }
    });

    test('resolves each module to a sensible Material equivalent', () {
      expect(
        ModuleVisuals.iconFor(_byName('Micro Finance')),
        Icons.account_balance_outlined,
      );
      expect(
        ModuleVisuals.iconFor(_byName('Human Resources')),
        Icons.groups_outlined,
      );
      expect(
        ModuleVisuals.iconFor(_byName('Global Setup')),
        Icons.public_outlined,
      );
      expect(
        ModuleVisuals.iconFor(_byName('Accounts')),
        Icons.receipt_long_outlined,
      );
      expect(
        ModuleVisuals.iconFor(_byName('Administration')),
        Icons.admin_panel_settings_outlined,
      );
    });

    test('tolerates the trailing space the server sends', () {
      // "fa fa-university " — an exact-match lookup would miss this.
      expect(
        ModuleVisuals.iconFor(_byName('Micro Finance')),
        Icons.account_balance_outlined,
      );
    });

    test('falls back to the module name when no icon class is sent', () {
      const noIcon = OfficerModule(
        moduleId: 9,
        name: 'Accounts',
        title: '',
        url: 'ac',
      );
      expect(ModuleVisuals.iconFor(noIcon), Icons.receipt_long_outlined);
    });

    test('falls back to a placeholder for something unrecognised', () {
      const unknown = OfficerModule(
        moduleId: 99,
        name: 'Procurement',
        title: '',
        url: 'pr',
        iconClass: 'fa fa-shopping-basket',
      );
      expect(ModuleVisuals.iconFor(unknown), Icons.widgets_outlined);
    });
  });

  group('colours', () {
    test('Micro Finance overrides bg-warning to the app primary', () {
      // The server tags it amber, which in this app means "caution". It is the
      // one module that actually works here, so it must read as live.
      final microFinance = _byName('Micro Finance');
      expect(microFinance.colorClass, 'bg-warning');
      expect(ModuleVisuals.colorFor(microFinance), AppColors.primary);
    });

    test('web-only modules keep a hue matching their Bootstrap class', () {
      expect(
        ModuleVisuals.colorFor(_byName('Human Resources')),
        const Color(0xFF1B7F3B),
      );
      expect(
        ModuleVisuals.colorFor(_byName('Accounts')),
        const Color(0xFF0277BD),
      );
    });

    test('unknown colour classes fall back rather than rendering blank', () {
      const odd = OfficerModule(
        moduleId: 99,
        name: 'Something',
        title: '',
        url: 'x',
        colorClass: 'bg-chartreuse',
      );
      expect(ModuleVisuals.colorFor(odd), AppColors.textSecondary);
    });
  });

  group('availability', () {
    test('only Micro Finance is openable on mobile', () {
      final openable = _liveModules
          .where((m) => m.isAvailableOnMobile)
          .map((m) => m.name);
      expect(openable, ['Micro Finance']);
    });

    test('all five are listed, in the server display order', () {
      const access = ModuleAccess(_liveModules);
      expect(access.allInDisplayOrder.map((m) => m.name), [
        'Administration',
        'Global Setup',
        'Human Resources',
        'Micro Finance',
        'Accounts',
      ]);
    });
  });
}
