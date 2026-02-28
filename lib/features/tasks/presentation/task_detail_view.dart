import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/routing/app_routes.dart';
import '../../../domain/tasks/task.dart';
import '../../../domain/tasks/task_lifecycle.dart';
import '../state/task_providers.dart';

/// Detail view for a single task, shown in the right pane of split view.
class TaskDetailView extends ConsumerWidget {
  final Task task;

  const TaskDetailView({super.key, required this.task});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final now = ref.watch(clockProvider);
    final isDone = task.completedAt != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context.push(AppRoutes.editTask(task.id)),
            tooltip: 'Edit task',
          ),
          IconButton(
            icon: Icon(
              isDone ? Icons.check_circle : Icons.circle_outlined,
              color: isDone ? theme.colorScheme.primary : theme.colorScheme.outline,
            ),
            onPressed: () => _toggleComplete(context, ref, now),
            tooltip: isDone ? 'Mark incomplete' : 'Mark complete',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Text(
              task.title,
              style: theme.textTheme.headlineSmall?.copyWith(
                decoration: isDone ? TextDecoration.lineThrough : null,
                color: isDone ? theme.colorScheme.onSurfaceVariant : theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 16),
            
            // Status badge
            _StatusBadge(task: task, now: now),
            const SizedBox(height: 24),
            
            // Description
            if (task.description != null && task.description!.isNotEmpty) ...[
              _SectionTitle(title: 'Description', icon: Icons.description_outlined),
              const SizedBox(height: 8),
              Text(
                task.description!,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
            ],
            
            // Dates
            _SectionTitle(title: 'Dates', icon: Icons.event_outlined),
            const SizedBox(height: 8),
            _DateInfo(label: 'Created', date: task.createdAt),
            if (task.activeFrom != null)
              _DateInfo(label: 'Active from', date: task.activeFrom!),
            if (task.dueAt != null)
              _DateInfo(
                label: 'Due',
                date: task.dueAt!,
                isOverdue: !isDone && task.dueAt!.isBefore(now),
              ),
            if (task.completedAt != null)
              _DateInfo(label: 'Completed', date: task.completedAt!),
            const SizedBox(height: 24),
            
            // Tags
            if (task.tags.isNotEmpty) ...[
              _SectionTitle(title: 'Tags', icon: Icons.label_outlined),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: task.tags.map((tag) => Chip(
                  label: Text(tag),
                  backgroundColor: theme.colorScheme.primaryContainer,
                  labelStyle: TextStyle(
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                )).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _toggleComplete(BuildContext context, WidgetRef ref, DateTime now) async {
    await ref.read(taskRepositoryProvider).toggleComplete(task.id, now);
  }
}

class _StatusBadge extends StatelessWidget {
  final Task task;
  final DateTime now;

  const _StatusBadge({required this.task, required this.now});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (label, color, icon) = _getStatusInfo();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  (String, Color, IconData) _getStatusInfo() {
    if (isCompleted(task)) {
      return ('Completed', Colors.green, Icons.check_circle);
    }
    if (isScheduled(task, now)) {
      return ('Scheduled', Colors.orange, Icons.schedule);
    }
    if (task.dueAt != null && task.dueAt!.isBefore(now)) {
      return ('Overdue', Colors.red, Icons.warning);
    }
    return ('Active', Colors.blue, Icons.play_circle);
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final IconData icon;

  const _SectionTitle({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(icon, size: 20, color: theme.colorScheme.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class _DateInfo extends StatelessWidget {
  final String label;
  final DateTime date;
  final bool isOverdue;

  const _DateInfo({
    required this.label,
    required this.date,
    this.isOverdue = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final formatted = DateFormat('MMM d, y • h:mm a').format(date);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Text(
            formatted,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: isOverdue ? theme.colorScheme.error : theme.colorScheme.onSurface,
              fontWeight: isOverdue ? FontWeight.bold : null,
            ),
          ),
          if (isOverdue) ...[
            const SizedBox(width: 8),
            Icon(
              Icons.warning,
              size: 16,
              color: theme.colorScheme.error,
            ),
          ],
        ],
      ),
    );
  }
}
