import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../features/workout/viewmodels/workout_view_model.dart';
import '../../features/workout/views/workout_screen.dart';
import '../di/service_locator.dart';

class AppRouter {
  static final router = GoRouter(
    initialLocation: '/workout',
    routes: [
      ShellRoute(
        builder: (context, state, child) => _AppShell(child: child),
        routes: [
          GoRoute(
            path: '/workout',
            pageBuilder: (context, state) => NoTransitionPage(
              child: ChangeNotifierProvider(
                create: (_) => getIt<WorkoutViewModel>()..load(),
                child: const WorkoutScreen(),
              ),
            ),
          ),
        ],
      ),
    ],
  );
}

class _AppShell extends StatelessWidget {
  const _AppShell({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: child);
  }
}
