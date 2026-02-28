import 'package:flutter/material.dart';

class TaskEditorScreen extends StatelessWidget {
  final String? taskId;

  const TaskEditorScreen._({required this.taskId, super.key});

  const TaskEditorScreen.create({super.key}) : taskId = null;

  const TaskEditorScreen.edit({required String taskId, super.key})
      : taskId = taskId;

  @override
  Widget build(BuildContext context) {
    final isEdit = taskId != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Task' : 'New Task')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: 12),
            TextField(
              decoration: const InputDecoration(labelText: 'Description'),
              maxLines: 3,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () {
                // placeholder - will save later
                Navigator.of(context).pop();
              },
              child: Text(isEdit ? 'Save' : 'Create'),
            ),
          ],
        ),
      ),
    );
  }
}
