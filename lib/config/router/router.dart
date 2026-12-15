import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/awaiting_api_screen.dart';
import '../../features/authentication/presentation/cubit/auth_cubit.dart';
import '../../features/authentication/presentation/screens/login_screen.dart';
import '../../features/authentication/presentation/screens/splash_screen.dart';
import '../../features/collection/presentation/screens/collection_groups_screen.dart';
import '../../features/collection/presentation/screens/collection_screen.dart';
import '../../features/collection/presentation/screens/collection_sheet_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/loan_proposal/presentation/screens/loan_proposal_screen.dart';
import '../../features/member_entry/presentation/screens/member_entry_screen.dart';
import '../../features/sync/presentation/screens/sync_screen.dart';

part 'app_routes.dart';

final _rootKey = GlobalKey<NavigatorState>();

/// The app has exactly two zones — signed out and signed in — and [redirect]
/// is what enforces the boundary.
///
/// It is driven by [AuthCubit] rather than by each screen checking for itself,
/// because a session can be lost *asynchronously*: the auth interceptor may
/// fail to renew a token while the officer is halfway through a collection
/// sheet. When that happens the cubit emits, `refreshListenable` fires, and the
/// redirect moves them out from wherever they were.
///
/// The dashboard is the hub. Everything else — Sync, Collection and its
/// registers → groups → sheet drill-down, member entry — is **pushed** on the
/// root navigator, so each screen has an ordinary back button and Back always
/// walks back toward the dashboard rather than dropping the officer into a
/// sibling tab. Collection is a single entry route that decides what to show,
/// because a field/CDO account has no registers to pick and goes straight to
/// its groups.
GoRouter buildRouter(AuthCubit authCubit) {
  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: AppRoutes.splash.path,
    refreshListenable: _CubitListenable(authCubit),
    redirect: (context, state) {
      final authState = authCubit.state;
      final location = state.matchedLocation;

      // Session not yet resolved — hold on the splash screen.
      if (authState is AuthUnknown) {
        return location == AppRoutes.splash.path ? null : AppRoutes.splash.path;
      }

      final signedIn = authState is AuthSignedIn;
      final atEntry =
          location == AppRoutes.splash.path || location == AppRoutes.login.path;

      if (!signedIn) {
        return location == AppRoutes.login.path ? null : AppRoutes.login.path;
      }

      return atEntry ? AppRoutes.dashboard.path : null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash.path,
        name: AppRoutes.splash.name,
        builder: (_, _) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.login.path,
        name: AppRoutes.login.name,
        builder: (_, _) => const LoginScreen(),
      ),

      GoRoute(
        path: AppRoutes.dashboard.path,
        name: AppRoutes.dashboard.name,
        builder: (_, _) => const DashboardScreen(),
      ),

      GoRoute(
        path: AppRoutes.sync.path,
        name: AppRoutes.sync.name,
        builder: (_, _) => const SyncScreen(),
      ),

      // Collection: one entry route, plus the two screens a group drill-down
      // pushes on top of it.
      GoRoute(
        path: AppRoutes.collectionRegisters.path,
        name: AppRoutes.collectionRegisters.name,
        builder: (_, _) => const CollectionScreen(),
      ),
      GoRoute(
        path: AppRoutes.collectionGroups.path,
        name: AppRoutes.collectionGroups.name,
        builder: (_, state) => CollectionGroupsScreen(
          registerId:
              int.tryParse(state.pathParameters['registerId'] ?? '') ?? 0,
        ),
      ),
      GoRoute(
        path: AppRoutes.collectionSheet.path,
        name: AppRoutes.collectionSheet.name,
        // Both ids come from the path rather than `extra`, so the screen
        // survives a deep link or a state restore — `extra` is not persisted,
        // and a lost registerId would mean collections saved against register 0.
        builder: (_, state) => CollectionSheetScreen(
          groupId:
              int.tryParse(state.pathParameters['groupId'] ?? '') ?? 0,
          registerId:
              int.tryParse(state.pathParameters['registerId'] ?? '') ?? 0,
        ),
      ),

      GoRoute(
        path: AppRoutes.memberEntry.path,
        name: AppRoutes.memberEntry.name,
        // `?outboxId=` opens a member still waiting in the upload queue for
        // editing (from the Sync screen).
        builder: (_, state) => MemberEntryScreen(
          outboxId: int.tryParse(state.uri.queryParameters['outboxId'] ?? ''),
        ),
      ),
      GoRoute(
        path: AppRoutes.loanProposal.path,
        name: AppRoutes.loanProposal.name,
        // `?outboxId=` opens a proposal still waiting in the upload queue for
        // editing (from the Sync screen).
        builder: (_, state) => LoanProposalScreen(
          outboxId: int.tryParse(state.uri.queryParameters['outboxId'] ?? ''),
        ),
      ),

      // Routed so the destinations are reviewable, but explicitly marked as
      // blocked rather than faked. See AwaitingApiScreen. Unreachable from the
      // UI — the drawer no longer lists them.
      GoRoute(
        path: AppRoutes.approvals.path,
        name: AppRoutes.approvals.name,
        builder: (_, _) => const AwaitingApiScreen(
          title: 'Approvals',
          icon: Icons.fact_check_outlined,
          detail:
              'The approval workflow needs endpoints the API does not expose '
              'yet, and per-action permissions that login does not return — '
              'it sends only a role_id per module.',
        ),
      ),
      GoRoute(
        path: AppRoutes.locationMap.path,
        name: AppRoutes.locationMap.name,
        builder: (_, _) => const AwaitingApiScreen(
          title: 'Map',
          icon: Icons.map_outlined,
          detail:
              'Latitude and longitude are null for every member and for 69 of '
              '70 groups in the export, so there is nothing to plot yet.',
        ),
      ),
    ],
  );
}

/// Bridges a bloc/cubit stream to [Listenable] for `refreshListenable`.
class _CubitListenable extends ChangeNotifier {
  _CubitListenable(AuthCubit cubit) {
    _subscription = cubit.stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<AuthState> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
