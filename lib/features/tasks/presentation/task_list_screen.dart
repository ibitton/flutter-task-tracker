import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/app_routes.dart';
import '../../../domain/tasks/task.dart';
import '../../../domain/tasks/task_filter.dart';
import '../../../domain/tasks/task_lifecycle.dart';
import '../../tags/presentation/tag_input_field.dart';
import '../state/task_filter_notifier.dart';
import '../state/task_providers.dart';
import 'widgets/task_list_item.dart';

class TaskListScreen extends ConsumerWidget {
  const TaskListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksAsync = ref.watch(filteredTasksProvider);
    final filter = ref.watch(taskFilterProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tasks'),
        actions: [
          // Clear filters button (only when filters are active)
          if (_hasActiveFilters(filter))
            IconButton(
              icon: const Icon(Icons.clear_all),
              onPressed: () => ref.read(taskFilterProvider.notifier).clearAll(),
              tooltip: 'Clear filters',
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push(AppRoutes.taskNew),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          // Filters section
          _FiltersPanel(filter: filter),
          const Divider(height: 1),
          // Task list
          Expanded(
            child: tasksAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (tasks) {
                if (tasks.isEmpty) {
                  return _EmptyState(filter: filter);
                }

                // Check if we should show sections or flat list
                final showSections = filter.lifecycle == null;

                if (showSections) {
                  return _SectionedTaskList(tasks: tasks);
                } else {
                  return _FlatTaskList(tasks: tasks);
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  bool _hasActiveFilters(TaskFilter filter) {
    return filter.dueBucket != null ||
        (filter.searchQuery?.isNotEmpty ?? false) ||
        filter.tags.isNotEmpty;
  }
}

class _FiltersPanel extends ConsumerStatefulWidget {
  final TaskFilter filter;

  const _FiltersPanel({required this.filter});

  @override
  ConsumerState<_FiltersPanel> createState() => _FiltersPanelState();
}

class _FiltersPanelState extends ConsumerState<_FiltersPanel> {
  @override
  Widget build(BuildContext context) {
    final filter = widget.filter;

    return Container(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          // Search bar
          _SearchField(searchQuery: filter.searchQuery),
          const SizedBox(height: 12),
          // Tag filter search (between search and lifecycle filters)
          TagInputField(
            selectedTags: filter.tags,
            onTagsChanged: (tags) {
              // Sync tags to filter - add new ones, remove ones not in the new list
              final currentTags = filter.tags;
              // Find tags to add (in new list but not in current)
              for (final tag in tags) {
                if (!currentTags.contains(tag)) {
                  ref.read(taskFilterProvider.notifier).addTag(tag);
                }
              }
              // Find tags to remove (in current but not in new)
              for (final tag in currentTags) {
                if (!tags.contains(tag)) {
                  ref.read(taskFilterProvider.notifier).removeTag(tag);
                }
              }
            },
            allowNewTags: false,
            hintText: 'Filter by tags...',
          ),
          const SizedBox(height: 12),
          // Filter chips row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                // Lifecycle filter
                _FilterChip(
                  label: 'All',
                  isSelected: filter.lifecycle == null,
                  onSelected: (_) => ref.read(taskFilterProvider.notifier).setLifecycle(null),
                ),
                _FilterChip(
                  label: 'Active',
                  isSelected: filter.lifecycle == LifecycleFilter.active,
                  onSelected: (_) => ref.read(taskFilterProvider.notifier).setLifecycle(LifecycleFilter.active),
                ),
                _FilterChip(
                  label: 'Scheduled',
                  isSelected: filter.lifecycle == LifecycleFilter.scheduled,
                  onSelected: (_) => ref.read(taskFilterProvider.notifier).setLifecycle(LifecycleFilter.scheduled),
                ),
                _FilterChip(
                  label: 'Completed',
                  isSelected: filter.lifecycle == LifecycleFilter.completed,
                  onSelected: (_) => ref.read(taskFilterProvider.notifier).setLifecycle(LifecycleFilter.completed),
                ),
                const SizedBox(width: 8),
                // Due bucket filter
                _DueBucketChips(
                  filter: filter,
                  enabled: filter.lifecycle == LifecycleFilter.active || filter.lifecycle == null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final ValueChanged<bool>? onSelected;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: onSelected,
        showCheckmark: false,
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}

class _SectionedTaskList extends ConsumerWidget {
  final List<Task> tasks;

  const _SectionedTaskList({required this.tasks});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(clockProvider);

    final activeTasks = tasks.where((t) => isActive(t, now)).toList();
    final scheduledTasks = tasks.where((t) => isScheduled(t, now)).toList();
    final completedTasks = tasks.where((t) => isCompleted(t)).toList();

    Future<void> toggleComplete(String id) async {
      await ref.read(taskRepositoryProvider).toggleComplete(id, now);
    }

    Future<void> deleteTask(String id) async {
      await ref.read(taskRepositoryProvider).delete(id);
    }

    return CustomScrollView(
      slivers: [
        // Active section
        if (activeTasks.isNotEmpty) ...[
          _SectionHeader(title: 'Active', count: activeTasks.length, color: Colors.blue),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => TaskListItem(
                task: activeTasks[index],
                onToggleComplete: () => toggleComplete(activeTasks[index].id),
                onTap: () => context.push(AppRoutes.editTask(activeTasks[index].id)),
                onDelete: () => deleteTask(activeTasks[index].id),
              ),
              childCount: activeTasks.length,
            ),
          ),
        ],
        // Scheduled section
        if (scheduledTasks.isNotEmpty) ...[
          _SectionHeader(title: 'Scheduled', count: scheduledTasks.length, color: Colors.orange),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => TaskListItem(
                task: scheduledTasks[index],
                onToggleComplete: () => toggleComplete(scheduledTasks[index].id),
                onTap: () => context.push(AppRoutes.editTask(scheduledTasks[index].id)),
                onDelete: () => deleteTask(scheduledTasks[index].id),
              ),
              childCount: scheduledTasks.length,
            ),
          ),
        ],
        // Completed section
        if (completedTasks.isNotEmpty) ...[
          _SectionHeader(title: 'Completed', count: completedTasks.length, color: Colors.green),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => TaskListItem(
                task: completedTasks[index],
                onToggleComplete: () => toggleComplete(completedTasks[index].id),
                onTap: () => context.push(AppRoutes.editTask(completedTasks[index].id)),
                onDelete: () => deleteTask(completedTasks[index].id),
              ),
              childCount: completedTasks.length,
            ),
          ),
        ],
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final int count;
  final Color color;

  const _SectionHeader({
    required this.title,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SliverToBoxAdapter(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        color: theme.colorScheme.surfaceContainerHighest,
        child: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              '($count)',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FlatTaskList extends ConsumerWidget {
  final List<Task> tasks;

  const _FlatTaskList({required this.tasks});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(clockProvider);

    Future<void> toggleComplete(String id) async {
      await ref.read(taskRepositoryProvider).toggleComplete(id, now);
    }

    Future<void> deleteTask(String id) async {
      await ref.read(taskRepositoryProvider).delete(id);
    }

    return ListView.separated(
      itemCount: tasks.length,
      separatorBuilder: (_, __) => const Divider(height: 1, indent: 72),
      itemBuilder: (context, index) {
        final task = tasks[index];
        return TaskListItem(
          task: task,
          onToggleComplete: () => toggleComplete(task.id),
          onTap: () => context.push(AppRoutes.editTask(task.id)),
          onDelete: () => deleteTask(task.id),
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  final TaskFilter filter;

  const _EmptyState({required this.filter});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    String message;
    IconData icon;

    if (filter.lifecycle == LifecycleFilter.active) {
      message = 'No active tasks\nAdd a new task to get started';
      icon = Icons.check_circle_outline;
    } else if (filter.lifecycle == LifecycleFilter.scheduled) {
      message = 'No scheduled tasks\nTasks with future start dates appear here';
      icon = Icons.schedule;
    } else if (filter.lifecycle == LifecycleFilter.completed) {
      message = 'No completed tasks yet\nComplete some tasks to see them here';
      icon = Icons.done_all;
    } else if (filter.searchQuery?.isNotEmpty ?? false) {
      message = 'No tasks match your search\nTry a different query';
      icon = Icons.search_off;
    } else if (filter.tags.isNotEmpty) {
      final tagsText = filter.tags.join(', ');
      message = 'No tasks with tags: "$tagsText"\nTry different tags';
      icon = Icons.label_off_outlined;
    } else {
      message = 'No tasks yet\nTap the + button to add your first task';
      icon = Icons.inbox_outlined;
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 64,
            color: theme.colorScheme.outlineVariant,
          ),
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchField extends ConsumerWidget {
  final String? searchQuery;

  const _SearchField({this.searchQuery});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return TextField(
      decoration: InputDecoration(
        hintText: 'Search tasks...',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: searchQuery != null && searchQuery!.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () => ref.read(taskFilterProvider.notifier).setSearchQuery(''),
              )
            : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
        filled: true,
        fillColor: theme.colorScheme.surfaceContainerHighest,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      ),
      onChanged: (value) => ref.read(taskFilterProvider.notifier).setSearchQuery(value),
      controller: TextEditingController(text: searchQuery ?? '')
        ..selection = TextSelection.collapsed(offset: searchQuery?.length ?? 0),
    );
  }
}

class _DueBucketChips extends ConsumerWidget {
  final TaskFilter filter;
  final bool enabled;

  const _DueBucketChips({
    required this.filter,
    required this.enabled,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      children: [
        const VerticalDivider(width: 1),
        const SizedBox(width: 8),
        _FilterChip(
          label: 'Overdue',
          isSelected: filter.dueBucket == DueBucket.overdue,
          onSelected: enabled
              ? (_) {
                  final current = filter.dueBucket;
                  ref.read(taskFilterProvider.notifier).setDueBucket(
                    current == DueBucket.overdue ? null : DueBucket.overdue,
                  );
                }
              : null,
        ),
        _FilterChip(
          label: 'Today',
          isSelected: filter.dueBucket == DueBucket.today,
          onSelected: enabled
              ? (_) {
                  final current = filter.dueBucket;
                  ref.read(taskFilterProvider.notifier).setDueBucket(
                    current == DueBucket.today ? null : DueBucket.today,
                  );
                }
              : null,
        ),
        _FilterChip(
          label: 'Upcoming',
          isSelected: filter.dueBucket == DueBucket.upcoming,
          onSelected: enabled
              ? (_) {
                  final current = filter.dueBucket;
                  ref.read(taskFilterProvider.notifier).setDueBucket(
                    current == DueBucket.upcoming ? null : DueBucket.upcoming,
                  );
                }
              : null,
        ),
      ],
    );
  }
}
