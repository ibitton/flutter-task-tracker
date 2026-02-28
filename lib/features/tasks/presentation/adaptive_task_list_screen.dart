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
import 'task_detail_view.dart';
import 'widgets/task_list_item.dart';

/// Breakpoint for switching between single pane and split view.
const double _screenWidthBreakpoint = 700;

/// Adaptive task list screen that switches between single pane (phone)
/// and split view (tablet/desktop) based on screen width.
class AdaptiveTaskListScreen extends ConsumerWidget {
  final String? selectedTaskId;

  const AdaptiveTaskListScreen({super.key, this.selectedTaskId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Use MediaQuery instead of LayoutBuilder to avoid mid-layout rebuild crashes
    final isWide = MediaQuery.sizeOf(context).width >= _screenWidthBreakpoint;

    if (isWide) {
      return _SplitTaskView(selectedTaskId: selectedTaskId);
    } else {
      return const _SingleTaskView();
    }
  }
}

/// Single pane layout for phones.
class _SingleTaskView extends ConsumerWidget {
  const _SingleTaskView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const TaskListContent();
  }
}

/// Split view layout for tablets/desktop.
/// Shows list on the left and detail on the right.
class _SplitTaskView extends ConsumerWidget {
  final String? selectedTaskId;

  const _SplitTaskView({this.selectedTaskId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Use allTasksProvider (unfiltered) for detail lookup
    final allTasksAsync = ref.watch(allTasksProvider);

    // Listen to filtered task changes - clear selection if task is filtered out
    ref.listen(filteredTasksProvider, (previous, next) {
      final id = selectedTaskId;
      if (id == null) return;

      next.whenData((filteredTasks) {
        final stillInList = filteredTasks.any((t) => t.id == id);
        if (!stillInList) {
          // Selected task is no longer in the filtered list - clear selection
          context.go(AppRoutes.tasks);
        }
      });
    });

    return Scaffold(
      body: Row(
        children: [
          // Left pane: Task list
          SizedBox(
            width: 380,
            child: TaskListContent(
              showAppBar: false,
              onTaskSelected: (task) {
                // In wide/split view: use go() to update the detail pane in-place
                context.go(AppRoutes.taskDetailPath(task.id));
              },
              selectedTaskId: selectedTaskId,
            ),
          ),
          // Divider between panes
          const VerticalDivider(width: 1),
          // Right pane: Task detail or empty state
          Expanded(
            child: allTasksAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (allTasks) {
                if (selectedTaskId == null) {
                  return _EmptyDetailState(
                    hasTasks: allTasks.isNotEmpty,
                    onCreateTask: () => context.go(AppRoutes.taskNew),
                  );
                }

                final task = allTasks.where((t) => t.id == selectedTaskId).firstOrNull;
                if (task == null) {
                  return _EmptyDetailState(
                    hasTasks: allTasks.isNotEmpty,
                    onCreateTask: () => context.go(AppRoutes.taskNew),
                  );
                }

                return TaskDetailView(task: task);
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Empty state for the detail pane when no task is selected.
class _EmptyDetailState extends StatelessWidget {
  final bool hasTasks;
  final VoidCallback onCreateTask;

  const _EmptyDetailState({
    required this.hasTasks,
    required this.onCreateTask,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            hasTasks ? Icons.touch_app_outlined : Icons.inbox_outlined,
            size: 64,
            color: theme.colorScheme.outlineVariant,
          ),
          const SizedBox(height: 16),
          Text(
            hasTasks
                ? 'Select a task to view details'
                : 'No tasks yet\nCreate one to get started',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (!hasTasks) ...[
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onCreateTask,
              icon: const Icon(Icons.add),
              label: const Text('Create Task'),
            ),
          ],
        ],
      ),
    );
  }
}

/// The actual task list content, extracted to be reusable in both layouts.
class TaskListContent extends ConsumerWidget {
  final bool showAppBar;
  final void Function(Task task)? onTaskSelected;
  final String? selectedTaskId;

  const TaskListContent({
    super.key,
    this.showAppBar = true,
    this.onTaskSelected,
    this.selectedTaskId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksAsync = ref.watch(filteredTasksProvider);
    final filter = ref.watch(taskFilterProvider);

    return Scaffold(
      appBar: showAppBar
          ? AppBar(
              title: const Text('Tasks'),
              actions: [
                if (_hasActiveFilters(filter))
                  IconButton(
                    icon: const Icon(Icons.clear_all),
                    onPressed: () => ref.read(taskFilterProvider.notifier).clearAll(),
                    tooltip: 'Clear filters',
                  ),
              ],
            )
          : null,
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push(AppRoutes.taskNew),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          _FiltersPanel(filter: filter),
          const Divider(height: 1),
          Expanded(
            child: tasksAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (tasks) {
                if (tasks.isEmpty) {
                  return _EmptyState(filter: filter);
                }

                final showSections = filter.lifecycle == null;
                if (showSections) {
                  return _SectionedTaskList(
                    tasks: tasks,
                    onTaskSelected: onTaskSelected,
                    selectedTaskId: selectedTaskId,
                  );
                } else {
                  return _FlatTaskList(
                    tasks: tasks,
                    onTaskSelected: onTaskSelected,
                    selectedTaskId: selectedTaskId,
                  );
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

/// Filter panel widget.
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
          _SearchField(searchQuery: filter.searchQuery),
          const SizedBox(height: 12),
          TagInputField(
            selectedTags: filter.tags,
            onTagsChanged: (tags) {
              final currentTags = filter.tags;
              for (final tag in tags) {
                if (!currentTags.contains(tag)) {
                  ref.read(taskFilterProvider.notifier).addTag(tag);
                }
              }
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
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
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
  final void Function(Task task)? onTaskSelected;
  final String? selectedTaskId;

  const _SectionedTaskList({
    required this.tasks,
    this.onTaskSelected,
    this.selectedTaskId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(clockProvider);

    final activeTasks = tasks.where((t) => isActive(t, now)).toList();
    final scheduledTasks = tasks.where((t) => isScheduled(t, now)).toList();
    final completedTasks = tasks.where((t) => isCompleted(t)).toList();

    void handleTaskTap(Task task) {
      final callback = onTaskSelected;
      if (callback != null) {
        callback(task);
      } else {
        context.push(AppRoutes.editTask(task.id));
      }
    }

    Future<void> toggleComplete(String id) async {
      await ref.read(taskRepositoryProvider).toggleComplete(id, now);
    }

    Future<void> deleteTask(String id) async {
      await ref.read(taskRepositoryProvider).delete(id);
    }

    return CustomScrollView(
      slivers: [
        if (activeTasks.isNotEmpty) ...[
          _SectionHeader(title: 'Active', count: activeTasks.length, color: Colors.blue),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => _TaskItemWrapper(
                task: activeTasks[index],
                isSelected: activeTasks[index].id == selectedTaskId,
                onTap: () => handleTaskTap(activeTasks[index]),
                onToggleComplete: () => toggleComplete(activeTasks[index].id),
                onDelete: () => deleteTask(activeTasks[index].id),
              ),
              childCount: activeTasks.length,
            ),
          ),
        ],
        if (scheduledTasks.isNotEmpty) ...[
          _SectionHeader(title: 'Scheduled', count: scheduledTasks.length, color: Colors.orange),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => _TaskItemWrapper(
                task: scheduledTasks[index],
                isSelected: scheduledTasks[index].id == selectedTaskId,
                onTap: () => handleTaskTap(scheduledTasks[index]),
                onToggleComplete: () => toggleComplete(scheduledTasks[index].id),
                onDelete: () => deleteTask(scheduledTasks[index].id),
              ),
              childCount: scheduledTasks.length,
            ),
          ),
        ],
        if (completedTasks.isNotEmpty) ...[
          _SectionHeader(title: 'Completed', count: completedTasks.length, color: Colors.green),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => _TaskItemWrapper(
                task: completedTasks[index],
                isSelected: completedTasks[index].id == selectedTaskId,
                onTap: () => handleTaskTap(completedTasks[index]),
                onToggleComplete: () => toggleComplete(completedTasks[index].id),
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

class _FlatTaskList extends ConsumerWidget {
  final List<Task> tasks;
  final void Function(Task task)? onTaskSelected;
  final String? selectedTaskId;

  const _FlatTaskList({
    required this.tasks,
    this.onTaskSelected,
    this.selectedTaskId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(clockProvider);

    void handleTaskTap(Task task) {
      final callback = onTaskSelected;
      if (callback != null) {
        callback(task);
      } else {
        context.push(AppRoutes.editTask(task.id));
      }
    }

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
        return _TaskItemWrapper(
          task: task,
          isSelected: task.id == selectedTaskId,
          onTap: () => handleTaskTap(task),
          onToggleComplete: () => toggleComplete(task.id),
          onDelete: () => deleteTask(task.id),
        );
      },
    );
  }
}

/// Wrapper that adds visual selection indicator for split view.
class _TaskItemWrapper extends StatelessWidget {
  final Task task;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onToggleComplete;
  final VoidCallback? onDelete;

  const _TaskItemWrapper({
    required this.task,
    required this.isSelected,
    required this.onTap,
    required this.onToggleComplete,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: isSelected ? theme.colorScheme.primaryContainer.withValues(alpha: 0.3) : null,
        border: isSelected
            ? Border(
                left: BorderSide(
                  color: theme.colorScheme.primary,
                  width: 3,
                ),
              )
            : null,
      ),
      child: TaskListItem(
        task: task,
        onToggleComplete: onToggleComplete,
        onTap: onTap,
        onDelete: onDelete,
      ),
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
