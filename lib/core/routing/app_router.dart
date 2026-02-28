import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/tasks/presentation/adaptive_task_list_screen.dart';
import '../../features/tasks/presentation/task_editor_screen.dart';
import 'app_routes.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

CustomTransitionPage<T> _buildSlidePage<T>({
  required Widget child,
}) {
  return CustomTransitionPage<T>(
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      const begin = Offset(1.0, 0.0);
      const end = Offset.zero;
      const curve = Curves.easeInOutCubic;

      final tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
      final offsetAnimation = animation.drive(tween);

      return SlideTransition(
        position: offsetAnimation,
        child: child,
      );
    },
    transitionDuration: const Duration(milliseconds: 300),
  );
}

GoRouter createRouter() {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.tasks,
    routes: [
      GoRoute(
        path: AppRoutes.tasks,
        pageBuilder: (context, state) => const NoTransitionPage(
          child: AdaptiveTaskListScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.taskNew,
        pageBuilder: (context, state) => _buildSlidePage(
          child: const TaskEditorScreen.create(),
        ),
      ),
      GoRoute(
        path: AppRoutes.taskDetail,
        pageBuilder: (context, state) {
          final id = state.pathParameters['id']!;
          return NoTransitionPage(
            child: AdaptiveTaskListScreen(selectedTaskId: id),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.taskEdit,
        pageBuilder: (context, state) {
          final id = state.pathParameters['id']!;
          return _buildSlidePage(
            child: TaskEditorScreen.edit(taskId: id),
          );
        },
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Not found')),
      body: Center(child: Text(state.error?.toString() ?? 'Route not found')),
    ),
  );
}
