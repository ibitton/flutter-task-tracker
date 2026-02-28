import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/tasks/presentation/task_editor_screen.dart';
import '../../features/tasks/presentation/task_list_screen.dart';
import 'app_routes.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

GoRouter createRouter() {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.tasks,
    routes: [
      GoRoute(
        path: AppRoutes.tasks,
        builder: (context, state) => const TaskListScreen(),
      ),
      GoRoute(
        path: AppRoutes.taskNew,
        builder: (context, state) => const TaskEditorScreen.create(),
      ),
      GoRoute(
        path: AppRoutes.taskEdit,
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return TaskEditorScreen.edit(taskId: id);
        },
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Not found')),
      body: Center(child: Text(state.error?.toString() ?? 'Route not found')),
    ),
  );
}
