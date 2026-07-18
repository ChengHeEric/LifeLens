import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../presentation/pages/home_page.dart';
import '../presentation/pages/timeline/timeline_page.dart';
import '../presentation/pages/analytics/analytics_page.dart';
import '../presentation/pages/map/footprint_map_page.dart';
import '../presentation/pages/stories/stories_page.dart';
import '../presentation/pages/settings/settings_page.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/timeline',
  routes: [
    ShellRoute(
      builder: (context, state, child) => HomePage(child: child),
      routes: [
        GoRoute(
          path: '/timeline',
          pageBuilder: (context, state) => NoTransitionPage(
            child: const TimelinePage(),
            key: state.pageKey,
          ),
        ),
        GoRoute(
          path: '/stories',
          pageBuilder: (context, state) => NoTransitionPage(
            child: const StoriesPage(),
            key: state.pageKey,
          ),
        ),
        GoRoute(
          path: '/map',
          pageBuilder: (context, state) => NoTransitionPage(
            child: const FootprintMapPage(),
            key: state.pageKey,
          ),
        ),
        GoRoute(
          path: '/analytics',
          pageBuilder: (context, state) => NoTransitionPage(
            child: const AnalyticsPage(),
            key: state.pageKey,
          ),
        ),
        GoRoute(
          path: '/settings',
          pageBuilder: (context, state) => NoTransitionPage(
            child: const SettingsPage(),
            key: state.pageKey,
          ),
        ),
      ],
    ),
  ],
);
