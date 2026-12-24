import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'features/activity/follows_screen.dart';
import 'features/activity/activity_screen.dart';
import 'features/activity/profile_screen.dart';
import 'features/explore/destination_screen.dart';
import 'features/explore/explore_screen.dart';
import 'features/explore/guide_screen.dart';
import 'features/explore/place_detail_screen.dart';
import 'features/map/map_screen.dart';
import 'features/map/replay_screen.dart';
import 'features/map/trip_detail_screen.dart';
import 'features/onboarding/login_screen.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/passport/extremes_screen.dart';
import 'features/passport/passport_screen.dart';
import 'features/passport/stamp_grid_screen.dart';
import 'features/pro/paywall_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/splash/splash_screen.dart';
import 'features/system/system_states_screen.dart';
import 'shell.dart';

/// Bản đồ điều hướng — docs/screens §1. 4 tab (StatefulShellRoute) + màn hình push + modal.
final router = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()), // SCR-01 splash hoạt cảnh
    GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingScreen()), // SCR-01
    GoRoute(path: '/login', builder: (_, _) => const LoginScreen()), // SCR-02
    StatefulShellRoute.indexedStack(
      builder: (_, _, shell) => AppShell(shell: shell),
      branches: [
        StatefulShellBranch(routes: [
          GoRoute(path: '/passport', builder: (_, _) => const PassportScreen(), routes: [
            // SCR-03
            GoRoute(path: 'stamps', builder: (_, _) => const StampGridScreen()), // SCR-04
            GoRoute(path: 'extremes', builder: (_, _) => const ExtremesScreen()), // SCR-05
          ]),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/map', builder: (_, _) => const MapScreen()), // SCR-07 (+ SCR-08 sheet)
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/explore', builder: (_, _) => const ExploreScreen()), // SCR-11
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/activity', builder: (_, _) => const ActivityScreen()), // SCR-15
        ]),
      ],
    ),
    GoRoute(path: '/trip/:id', builder: (_, s) => TripDetailScreen(tripId: s.pathParameters['id']!)), // SCR-10
    GoRoute(
        path: '/trip/:id/replay', pageBuilder: (_, s) => MaterialPage(fullscreenDialog: true, child: ReplayScreen(tripId: s.pathParameters['id']!))), // SCR-09
    GoRoute(path: '/destination/:slug', builder: (_, s) => DestinationScreen(slug: s.pathParameters['slug']!)), // SCR-12
    GoRoute(path: '/destination/:slug/guide', builder: (_, s) => GuideScreen(slug: s.pathParameters['slug']!)), // SCR-13
    GoRoute(path: '/place/:id', builder: (_, s) => PlaceDetailScreen(placeId: s.pathParameters['id']!)), // SCR-14
    GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen()), // SCR-16 (của tôi)
    GoRoute(path: '/user/:id', builder: (_, s) => ProfileScreen(userId: s.pathParameters['id'])), // SCR-16 (công khai)
    GoRoute(
        path: '/user/:id/follows', builder: (_, s) => FollowsScreen(userId: s.pathParameters['id']!, followers: s.uri.queryParameters['type'] != 'following')), // LIST_FOLLOWS
    GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()), // SCR-18
    GoRoute(path: '/pro', pageBuilder: (_, _) => const MaterialPage(fullscreenDialog: true, child: PaywallScreen())), // SCR-19
    GoRoute(path: '/system-states', builder: (_, _) => const SystemStatesScreen()), // SCR-20
  ],
);
