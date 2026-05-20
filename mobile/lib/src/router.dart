import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'screens/brief_detail_screen.dart';
import 'screens/history_screen.dart';
import 'screens/home_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) => const HomeScreen(),
        routes: [
          GoRoute(
            path: 'history',
            name: 'history',
            builder: (context, state) => const HistoryScreen(),
          ),
          GoRoute(
            path: 'brief/:date',
            name: 'brief',
            builder: (context, state) {
              final date = state.pathParameters['date']!;
              return BriefDetailScreen(dateKey: date);
            },
          ),
        ],
      ),
    ],
  );
});

class AppRouter {
  static void openBriefDate(String dateKey) {
    _rootNavigatorKey.currentContext?.go('/brief/$dateKey');
  }
}

