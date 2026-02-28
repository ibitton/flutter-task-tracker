import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../domain/tasks/task.dart';
import 'animations.dart';

class TaskListItem extends StatelessWidget {
  final Task task;
  final VoidCallback onToggleComplete;
  final VoidCallback onTap;
  final VoidCallback? onDelete;
  final DateTime? now;

  const TaskListItem({
    super.key,
    required this.task,
    required this.onToggleComplete,
    required this.onTap,
    this.onDelete,
    this.now,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDone = task.completedAt != null;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Completion toggle with animation
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: AnimatedCompletionCheck(
                isCompleted: isDone,
                onComplete: onToggleComplete,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(width: 8),
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title with animated strikethrough
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 200),
                    style: theme.textTheme.bodyLarge!.copyWith(
                      decoration: isDone ? TextDecoration.lineThrough : null,
                      color: isDone ? colorScheme.onSurfaceVariant : colorScheme.onSurface,
                    ),
                    child: Text(task.title),
                  ),
                  // Description preview
                  if (task.description != null && task.description!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      task.description!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  // Due indicator and tags row
                  Row(
                    children: [
                      // Due date
                      if (task.dueAt != null) ...[
                        _DueIndicator(
                          dueAt: task.dueAt!,
                          isDone: isDone,
                          now: now,
                        ),
                        const SizedBox(width: 12),
                      ],
                      // Tags
                      Expanded(
                        child: _TagChips(tags: task.tags),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Chevron and menu
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.chevron_right,
                    color: colorScheme.outline,
                  ),
                  if (onDelete != null)
                    PopupMenuButton<String>(
                      icon: Icon(
                        Icons.more_vert,
                        color: colorScheme.outline,
                      ),
                      onSelected: (value) {
                        if (value == 'delete') {
                          onDelete!();
                        }
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(Icons.delete_outline, color: Colors.red),
                              SizedBox(width: 8),
                              Text('Delete'),
                            ],
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DueIndicator extends StatelessWidget {
  final DateTime dueAt;
  final bool isDone;
  final DateTime? now;

  const _DueIndicator({required this.dueAt, required this.isDone, this.now});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveNow = now ?? DateTime.now();
    final isOverdue = !isDone && dueAt.isBefore(effectiveNow);

    final color = isDone
        ? theme.colorScheme.outline
        : isOverdue
            ? theme.colorScheme.error
            : theme.colorScheme.primary;

    final formattedDate = DateFormat('MMM d').format(dueAt);
    final isToday = _isSameDay(dueAt, effectiveNow);
    final isTomorrow = _isSameDay(dueAt, effectiveNow.add(const Duration(days: 1)));

    String label;
    if (isToday) {
      label = 'Today';
    } else if (isTomorrow) {
      label = 'Tomorrow';
    } else {
      label = formattedDate;
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.event,
          size: 14,
          color: color,
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: color,
            fontWeight: isOverdue ? FontWeight.bold : null,
          ),
        ),
      ],
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}

class _TagChips extends StatelessWidget {
  final List<String> tags;

  const _TagChips({required this.tags});

  @override
  Widget build(BuildContext context) {
    if (tags.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);

    return Wrap(
      spacing: 6,
      runSpacing: 4,
      children: tags.take(3).map((tag) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            tag,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        );
      }).toList(),
    );
  }
}
