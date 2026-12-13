import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:task_manager/features/tasks/domain/entities/task.dart';
import 'package:task_manager/features/tasks/presentation/cubit/task_state.dart';
import 'package:task_manager/features/tasks/presentation/pages/task_list_page.dart';
import 'package:task_manager/features/tasks/presentation/widgets/task_card.dart';

import '../../../helpers/test_helpers.dart';

void main() {
  late MockTaskCubit cubit;

  setUp(() {
    cubit = MockTaskCubit();
    when(() => cubit.toggleCompletion(milkTask))
        .thenAnswer((_) async => true);
    when(() => cubit.deleteTask(milkTask.id)).thenAnswer((_) async => true);
  });

  Future<void> pumpPage(WidgetTester tester, List<Task> tasks) {
    when(() => cubit.state).thenReturn(
      TaskState(status: TaskLoadStatus.success, tasks: tasks),
    );
    return tester.pumpWithCubit(cubit, const TaskListPage());
  }

  Finder inCard(String text) =>
      find.descendant(of: find.byType(TaskCard), matching: find.text(text));

  Future<void> openDeleteDialog(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Task options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
  }

  testWidgets('renders each task with its details', (tester) async {
    await pumpPage(tester, [milkTask]);

    for (final text in [
      'Buy milk',
      'Two litres',
      'High',
      'Jan 15',
      'Pending',
    ]) {
      expect(inCard(text), findsOneWidget);
    }
  });

  testWidgets('shows the empty state', (tester) async {
    await pumpPage(tester, []);

    expect(find.textContaining('No tasks yet'), findsOneWidget);
    expect(find.byType(TaskCard), findsNothing);
  });

  testWidgets('tapping the checkbox toggles completion', (tester) async {
    await pumpPage(tester, [milkTask]);

    await tester.tap(find.byKey(const Key('task_toggle')));

    verify(() => cubit.toggleCompletion(milkTask)).called(1);
  });

  testWidgets('cancelling the dialog keeps the task', (tester) async {
    await pumpPage(tester, [milkTask]);
    await openDeleteDialog(tester);

    expect(find.text('Delete task?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    verifyNever(() => cubit.deleteTask(milkTask.id));
  });

  testWidgets('confirming the dialog deletes the task', (tester) async {
    await pumpPage(tester, [milkTask]);
    await openDeleteDialog(tester);

    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    verify(() => cubit.deleteTask(milkTask.id)).called(1);
  });
}