import 'package:flutter/material.dart';
import 'package:task_tracker/domain/tasks/task.dart';
import 'package:task_tracker/features/tasks/presentation/widgets/task_list_item.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TaskListItem', () {
    testWidgets('displays task title', (tester) async {
      final task = Task(
        id: '1',
        title: 'Test Task',
        createdAt: DateTime(2026, 2, 20),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TaskListItem(
              task: task,
              onToggleComplete: () {},
              onTap: () {},
            ),
          ),
        ),
      );

      expect(find.text('Test Task'), findsOneWidget);
    });

    testWidgets('displays description preview', (tester) async {
      final task = Task(
        id: '1',
        title: 'Test Task',
        description: 'This is a longer description that should be visible',
        createdAt: DateTime(2026, 2, 20),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TaskListItem(
              task: task,
              onToggleComplete: () {},
              onTap: () {},
            ),
          ),
        ),
      );

      expect(find.text('This is a longer description that should be visible'), findsOneWidget);
    });

    testWidgets('displays due date indicator', (tester) async {
      final today = DateTime(2026, 2, 20);
      final task = Task(
        id: '1',
        title: 'Test Task',
        createdAt: today,
        dueAt: DateTime(2026, 2, 25, 14, 30),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TaskListItem(
              task: task,
              onToggleComplete: () {},
              onTap: () {},
              now: today,
            ),
          ),
        ),
      );

      expect(find.text('Feb 25'), findsOneWidget);
    });

    testWidgets('displays "Today" for today due date', (tester) async {
      final today = DateTime(2026, 2, 20, 10, 0);
      final task = Task(
        id: '1',
        title: 'Test Task',
        createdAt: today,
        dueAt: today.add(const Duration(hours: 2)),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TaskListItem(
              task: task,
              onToggleComplete: () {},
              onTap: () {},
              now: today,
            ),
          ),
        ),
      );

      expect(find.text('Today'), findsOneWidget);
    });

    testWidgets('displays "Tomorrow" for tomorrow due date', (tester) async {
      final today = DateTime(2026, 2, 20, 10, 0);
      final task = Task(
        id: '1',
        title: 'Test Task',
        createdAt: today,
        dueAt: today.add(const Duration(days: 1)),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TaskListItem(
              task: task,
              onToggleComplete: () {},
              onTap: () {},
              now: today,
            ),
          ),
        ),
      );

      expect(find.text('Tomorrow'), findsOneWidget);
    });

    testWidgets('displays tag chips', (tester) async {
      final task = Task(
        id: '1',
        title: 'Test Task',
        createdAt: DateTime(2026, 2, 20),
        tags: ['work', 'urgent', 'review'],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TaskListItem(
              task: task,
              onToggleComplete: () {},
              onTap: () {},
            ),
          ),
        ),
      );

      expect(find.text('work'), findsOneWidget);
      expect(find.text('urgent'), findsOneWidget);
      expect(find.text('review'), findsOneWidget);
    });

    testWidgets('shows circle_outlined for incomplete task', (tester) async {
      final task = Task(
        id: '1',
        title: 'Test Task',
        createdAt: DateTime(2026, 2, 20),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TaskListItem(
              task: task,
              onToggleComplete: () {},
              onTap: () {},
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.circle_outlined), findsOneWidget);
      expect(find.byIcon(Icons.check_circle), findsNothing);
    });

    testWidgets('shows check_circle for completed task', (tester) async {
      final task = Task(
        id: '1',
        title: 'Test Task',
        createdAt: DateTime(2026, 2, 20),
        completedAt: DateTime(2026, 2, 20),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TaskListItem(
              task: task,
              onToggleComplete: () {},
              onTap: () {},
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.check_circle), findsOneWidget);
      expect(find.byIcon(Icons.circle_outlined), findsNothing);
    });

    testWidgets('strikes through title for completed task', (tester) async {
      final task = Task(
        id: '1',
        title: 'Test Task',
        createdAt: DateTime(2026, 2, 20),
        completedAt: DateTime(2026, 2, 20),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TaskListItem(
              task: task,
              onToggleComplete: () {},
              onTap: () {},
            ),
          ),
        ),
      );

      // The title text should have strikethrough via AnimatedDefaultTextStyle
      // Find the RichText widget that renders the styled text
      final richText = tester.widget<RichText>(
        find.descendant(
          of: find.byType(TaskListItem),
          matching: find.byWidgetPredicate((widget) {
            if (widget is RichText) {
              final text = widget.text as TextSpan;
              return text.text == 'Test Task';
            }
            return false;
          }),
        ),
      );
      final textSpan = richText.text as TextSpan;
      expect(textSpan.style?.decoration, TextDecoration.lineThrough);
    });

    testWidgets('calls onToggleComplete when completion button tapped', (tester) async {
      var toggled = false;
      final task = Task(
        id: '1',
        title: 'Test Task',
        createdAt: DateTime(2026, 2, 20),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TaskListItem(
              task: task,
              onToggleComplete: () => toggled = true,
              onTap: () {},
            ),
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.circle_outlined));

      expect(toggled, isTrue);
    });

    testWidgets('calls onTap when item tapped', (tester) async {
      var tapped = false;
      final task = Task(
        id: '1',
        title: 'Test Task',
        createdAt: DateTime(2026, 2, 20),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TaskListItem(
              task: task,
              onToggleComplete: () {},
              onTap: () => tapped = true,
            ),
          ),
        ),
      );

      // Tap on the InkWell area (not the icon button)
      await tester.tap(find.text('Test Task'));

      expect(tapped, isTrue);
    });

    testWidgets('displays chevron_right icon', (tester) async {
      final task = Task(
        id: '1',
        title: 'Test Task',
        createdAt: DateTime(2026, 2, 20),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TaskListItem(
              task: task,
              onToggleComplete: () {},
              onTap: () {},
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.chevron_right), findsOneWidget);
    });

    testWidgets('handles task without due date', (tester) async {
      final task = Task(
        id: '1',
        title: 'Test Task',
        createdAt: DateTime(2026, 2, 20),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TaskListItem(
              task: task,
              onToggleComplete: () {},
              onTap: () {},
            ),
          ),
        ),
      );

      // Should not show any event icon/text
      expect(find.byIcon(Icons.event), findsNothing);
    });

    testWidgets('handles task without description', (tester) async {
      final task = Task(
        id: '1',
        title: 'Test Task',
        createdAt: DateTime(2026, 2, 20),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TaskListItem(
              task: task,
              onToggleComplete: () {},
              onTap: () {},
            ),
          ),
        ),
      );

      // Should show title without crashing
      expect(find.text('Test Task'), findsOneWidget);
      // No description text should be present
      expect(find.text('This is a longer description that should be visible'), findsNothing);
    });

    testWidgets('handles empty tags list', (tester) async {
      final task = Task(
        id: '1',
        title: 'Test Task',
        createdAt: DateTime(2026, 2, 20),
        tags: [],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TaskListItem(
              task: task,
              onToggleComplete: () {},
              onTap: () {},
            ),
          ),
        ),
      );

      // Should render without crashing, no tag chips visible
      expect(find.text('Test Task'), findsOneWidget);
      expect(find.text('work'), findsNothing); // Common tag that shouldn't exist
    });
  });
}
