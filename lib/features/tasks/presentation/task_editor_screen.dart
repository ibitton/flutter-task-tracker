import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../domain/tasks/task.dart';
import '../../tags/presentation/tag_input_field.dart';
import '../../tags/state/tag_providers.dart';
import '../state/task_providers.dart';

class TaskEditorScreen extends ConsumerStatefulWidget {
  final String? taskId;

  const TaskEditorScreen({this.taskId, super.key});

  const TaskEditorScreen.create({super.key}) : taskId = null;

  const TaskEditorScreen.edit({required this.taskId, super.key});

  @override
  ConsumerState<TaskEditorScreen> createState() => _TaskEditorScreenState();
}

class _TaskEditorScreenState extends ConsumerState<TaskEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  DateTime? _activeFrom;
  DateTime? _dueAt;
  final List<String> _tags = [];

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.taskId != null) {
      _loadTask();
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _loadTask() async {
    setState(() => _isLoading = true);

    final tasksAsync = ref.read(allTasksProvider);

    if (tasksAsync is AsyncData) {
      final tasks = tasksAsync.value ?? [];
      try {
        final task = tasks.firstWhere((t) => t.id == widget.taskId);
        setState(() {
          _titleController.text = task.title;
          _descriptionController.text = task.description ?? '';
          _activeFrom = task.activeFrom;
          _dueAt = task.dueAt;
          _tags.addAll(task.tags);
        });
      } catch (e) {
        // Task not found - will show empty form
      }
    }

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.taskId != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Task' : 'New Task'),
        actions: [
          if (isEdit && !_isLoading)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
              tooltip: 'Delete task',
            ),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            TextButton(
              onPressed: _save,
              child: const Text('Save'),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _TitleField(
              controller: _titleController,
              enabled: !_isLoading,
            ),
            const SizedBox(height: 16),
            
            _DescriptionField(
              controller: _descriptionController,
              enabled: !_isLoading,
            ),
            const SizedBox(height: 24),

            _SectionTitle(title: 'Dates', icon: Icons.event),
            const SizedBox(height: 12),

            _DateFieldsRow(
              activeFrom: _activeFrom,
              dueAt: _dueAt,
              onClearActiveFrom: () => setState(() => _activeFrom = null),
              onClearDueAt: () => setState(() => _dueAt = null),
              onSelectActiveFrom: _selectActiveFromDate,
              onSelectDueAt: _selectDueDate,
              enabled: !_isLoading,
            ),
            const SizedBox(height: 24),

            _SectionTitle(title: 'Tags', icon: Icons.label_outline),
            const SizedBox(height: 12),
            TagInputField(
              selectedTags: _tags,
              onTagsChanged: (tags) => setState(() {
                _tags.clear();
                _tags.addAll(tags);
              }),
              allowNewTags: true,
              hintText: 'Type to search or add a tag',
              enabled: !_isLoading,
            ),
            const SizedBox(height: 32),

            _FormActions(
              isLoading: _isLoading,
              isEdit: isEdit,
              onSave: _save,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectActiveFromDate() async {
    final now = ref.read(clockProvider);
    final picked = await showDatePicker(
      context: context,
      initialDate: _activeFrom ?? now,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (picked != null && mounted) {
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_activeFrom ?? now),
      );

      if (time != null && mounted) {
        setState(() {
          _activeFrom = DateTime(
            picked.year,
            picked.month,
            picked.day,
            time.hour,
            time.minute,
          );
        });
      }
    }
  }

  Future<void> _selectDueDate() async {
    final now = ref.read(clockProvider);
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueAt ?? now,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (picked != null && mounted) {
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_dueAt ?? now.add(const Duration(hours: 1))),
      );

      if (time != null && mounted) {
        setState(() {
          _dueAt = DateTime(
            picked.year,
            picked.month,
            picked.day,
            time.hour,
            time.minute,
          );
        });
      }
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final now = ref.read(clockProvider);
    final isEdit = widget.taskId != null;

    if (isEdit) {
      final tasksAsync = ref.read(allTasksProvider);
      Task? existingTask;
      if (tasksAsync is AsyncData) {
        final tasks = tasksAsync.value ?? [];
        try {
          existingTask = tasks.firstWhere((t) => t.id == widget.taskId);
        } catch (e) {
          // Task not found
        }
      }

      if (existingTask == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Task not found')),
        );
        return;
      }

      try {
        final updatedTask = Task(
          id: widget.taskId!,
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim().isEmpty
              ? null
              : _descriptionController.text.trim(),
          createdAt: existingTask.createdAt,
          activeFrom: _activeFrom,
          dueAt: _dueAt,
          completedAt: existingTask.completedAt,
          tags: List.unmodifiable(_tags),
        );
        await ref.read(taskRepositoryProvider).update(updatedTask);
      } on AssertionError catch (_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Active from date must be before or equal to due date')),
        );
        return;
      }
    } else {
      try {
        final newTask = Task(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim().isEmpty
              ? null
              : _descriptionController.text.trim(),
          createdAt: now,
          activeFrom: _activeFrom,
          dueAt: _dueAt,
          tags: List.unmodifiable(_tags),
        );
        await ref.read(taskRepositoryProvider).add(newTask);
      } on AssertionError catch (_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Active from date must be before or equal to due date')),
        );
        return;
      }
    }

    // Sync tags to tag repository
    await ref.read(tagRepositoryProvider).addAll(_tags);

    if (!mounted) return;
    context.pop();
  }

  Future<void> _delete() async {
    final taskId = widget.taskId;
    if (taskId == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete task?'),
        content: const Text(
          'This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    await ref.read(taskRepositoryProvider).delete(taskId);
    if (mounted) context.pop();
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

class _TitleField extends StatelessWidget {
  final TextEditingController controller;
  final bool enabled;

  const _TitleField({
    required this.controller,
    required this.enabled,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: const InputDecoration(
        labelText: 'Title *',
        hintText: 'What needs to be done?',
        border: OutlineInputBorder(),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Title is required';
        }
        return null;
      },
      textInputAction: TextInputAction.next,
      enabled: enabled,
    );
  }
}

class _DescriptionField extends StatelessWidget {
  final TextEditingController controller;
  final bool enabled;

  const _DescriptionField({
    required this.controller,
    required this.enabled,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: const InputDecoration(
        labelText: 'Description',
        hintText: 'Add more details (optional)',
        border: OutlineInputBorder(),
        alignLabelWithHint: true,
      ),
      maxLines: 3,
      textInputAction: TextInputAction.done,
      enabled: enabled,
    );
  }
}

class _DateFieldsRow extends StatelessWidget {
  final DateTime? activeFrom;
  final DateTime? dueAt;
  final VoidCallback onClearActiveFrom;
  final VoidCallback onClearDueAt;
  final VoidCallback onSelectActiveFrom;
  final VoidCallback onSelectDueAt;
  final bool enabled;

  const _DateFieldsRow({
    required this.activeFrom,
    required this.dueAt,
    required this.onClearActiveFrom,
    required this.onClearDueAt,
    required this.onSelectActiveFrom,
    required this.onSelectDueAt,
    required this.enabled,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _DateField(
            label: 'Active from',
            value: activeFrom,
            onClear: onClearActiveFrom,
            onSelect: onSelectActiveFrom,
            enabled: enabled,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _DateField(
            label: 'Due at',
            value: dueAt,
            onClear: onClearDueAt,
            onSelect: onSelectDueAt,
            enabled: enabled,
          ),
        ),
      ],
    );
  }
}

class _DateField extends StatelessWidget {
  final String label;
  final DateTime? value;
  final VoidCallback onClear;
  final VoidCallback onSelect;
  final bool enabled;

  const _DateField({
    required this.label,
    required this.value,
    required this.onClear,
    required this.onSelect,
    required this.enabled,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final formatted = value != null
        ? DateFormat('MMM d, h:mm a').format(value!)
        : null;

    return InkWell(
      onTap: enabled ? onSelect : null,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(color: theme.colorScheme.outline),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(
              Icons.calendar_today,
              size: 18,
              color: enabled ? theme.colorScheme.primary : theme.colorScheme.outline,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    formatted ?? 'Not set',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: formatted != null
                          ? theme.colorScheme.onSurface
                          : theme.colorScheme.outline,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (formatted != null && enabled)
              IconButton(
                icon: const Icon(Icons.clear, size: 18),
                onPressed: onClear,
                visualDensity: VisualDensity.compact,
              ),
          ],
        ),
      ),
    );
  }
}

class _FormActions extends StatelessWidget {
  final bool isLoading;
  final bool isEdit;
  final VoidCallback onSave;

  const _FormActions({
    required this.isLoading,
    required this.isEdit,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: isLoading ? null : () => context.pop(),
            child: const Text('Cancel'),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          flex: 2,
          child: FilledButton(
            onPressed: isLoading ? null : onSave,
            child: Text(isEdit ? 'Save Changes' : 'Create Task'),
          ),
        ),
      ],
    );
  }
}