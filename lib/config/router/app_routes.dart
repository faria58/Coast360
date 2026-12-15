part of 'router.dart';

enum AppRoutes {
  splash,
  login,

  // The signed-in destinations. Every one is pushed from the dashboard, so
  // each carries a back button home rather than being a tab you switch to.
  dashboard,
  collectionRegisters,
  collectionGroups,
  collectionSheet,
  sync,

  // Pushed over the dashboard too.
  memberEntry,
  loanProposal,
  approvals,
  locationMap;

  String get path => switch (this) {
    AppRoutes.splash => '/',
    AppRoutes.login => '/login',
    AppRoutes.dashboard => '/dashboard',
    AppRoutes.collectionRegisters => '/collection',
    // Absolute, not nested: each collection screen is pushed as its own page
    // so Back walks registers → groups → sheet → dashboard without the parent
    // being rebuilt underneath.
    AppRoutes.collectionGroups => '/collection/groups/:registerId',
    AppRoutes.collectionSheet => '/collection/sheet/:registerId/:groupId',
    AppRoutes.sync => '/sync',
    AppRoutes.memberEntry => '/member-entry',
    AppRoutes.loanProposal => '/loan-proposal',
    AppRoutes.approvals => '/approvals',
    AppRoutes.locationMap => '/map',
  };
}
