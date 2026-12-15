import 'package:equatable/equatable.dart';

/// One module the officer can reach in the COAST **web** system.
///
/// The login response lists the back-office modules — Administration, Global
/// Setup, Human Resources, Micro Finance, Accounts — not mobile screens. So
/// this is not rendered directly as a menu; it is mapped onto the features this
/// app actually implements via [MobileFeature].
class OfficerModule extends Equatable {
  const OfficerModule({
    required this.moduleId,
    required this.name,
    required this.title,
    required this.url,
    this.roleIds = const [],
    this.displayOrder = 0,
    this.iconClass,
    this.colorClass,
  });

  final int moduleId;

  /// e.g. `Micro Finance`.
  final String name;

  /// e.g. `Micro Finance Management System`.
  final String title;

  /// The web system's short code — `adm`, `gs`, `hr`, `mf`, `ac`. This is the
  /// stable key; [name] and [title] are display text and could be reworded.
  final String url;

  /// One or more role ids. Accounts comes back as `"22,31"`.
  final List<int> roleIds;

  final int displayOrder;

  /// The web UI's FontAwesome class and Bootstrap colour for this module. Both
  /// are display hints from the server; see `ModuleVisuals`.
  final String? iconClass;
  final String? colorClass;

  /// Only Micro Finance has mobile screens behind it.
  bool get isAvailableOnMobile =>
      url.toLowerCase() == ModuleAccess.microFinanceUrl;

  @override
  List<Object?> get props => [moduleId, url, roleIds];
}

/// A feature this app implements.
enum MobileFeature {
  collection,
  memberEntry,
  loanProposal,
  approvals,
  locationMap,
}

/// Decides which features an officer may see.
///
/// **This gates visibility only, not actions.** The login response carries a
/// `role_id` per module and nothing finer — there are no Add/Edit/View/approve
/// flags anywhere in it. So the app can tell that this officer works in Micro
/// Finance, but not whether they may *approve* a loan as opposed to merely
/// viewing one. Milestone 3's Checker → Approval → Disburse chain needs that
/// granularity and cannot be built correctly until the vendor supplies it;
/// pretending otherwise here would mean showing an approve button to someone
/// who will be rejected by the server.
class ModuleAccess {
  const ModuleAccess(this.modules);

  final List<OfficerModule> modules;

  /// The web module every field-collection feature belongs to.
  static const String microFinanceUrl = 'mf';

  bool hasModule(String url) =>
      modules.any((m) => m.url.toLowerCase() == url.toLowerCase());

  /// True when the officer has the Micro Finance module at all. Without it,
  /// none of the field features apply to them.
  bool get hasMicroFinance => hasModule(microFinanceUrl);

  /// Every mobile feature currently maps to Micro Finance. They are listed
  /// individually rather than collapsed into one check so that when the vendor
  /// does expose finer permissions, only this method changes.
  bool can(MobileFeature feature) => switch (feature) {
    MobileFeature.collection ||
    MobileFeature.memberEntry ||
    MobileFeature.loanProposal ||
    MobileFeature.approvals ||
    MobileFeature.locationMap => hasMicroFinance,
  };

  /// Modules the officer holds that this app deliberately does not implement —
  /// Administration, Global Setup, HR, Accounts are web back-office functions.
  List<OfficerModule> get webOnlyModules =>
      modules.where((m) => !m.isAvailableOnMobile).toList()
        ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));

  /// Every module the officer holds, in the server's own display order.
  ///
  /// Shown in full — including the four with no mobile screens — because this
  /// is the officer's map of the system they were granted. Hiding four of five
  /// would make the app look broken to someone who knows what they have access
  /// to; showing them as explicitly web-only is honest and takes one glance.
  List<OfficerModule> get allInDisplayOrder =>
      [...modules]..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
}
