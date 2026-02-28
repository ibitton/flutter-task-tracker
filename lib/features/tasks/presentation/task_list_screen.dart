import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/app_routes.dart';

class TaskListScreen extends StatelessWidget {
  const TaskListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tasks')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push(AppRoutes.taskNew),
        child: const Icon(Icons.add),
      ),
      body: ListView(
        children: [
          const _SectionHeader('Active'),
          _PlaceholderTile(
            title: 'Buy milk',
            onTap: () => context.push(AppRoutes.editTask('1')),
          ),
          const _SectionHeader('Scheduled'),
          _PlaceholderTile(
            title: 'Pick up Dave',
            onTap: () => context.push(AppRoutes.editTask('2')),
          ),
          const _SectionHeader('Completed'),
          _PlaceholderTile(
            title: 'Email report',
            onTap: () => context.push(AppRoutes.editTask('3')),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String text;
  const _SectionHeader(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleMedium,
      ),
    );
  }
}

class _PlaceholderTile extends StatelessWidget {
  final String title;
  final VoidCallback onTap;

  const _PlaceholderTile({required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(title),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
