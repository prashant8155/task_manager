import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:task_manager/features/tasks/domain/entities/task.dart';
import 'package:task_manager/features/tasks/presentation/cubit/task_state.dart';
import 'package:task_manager/features/tasks/presentation/pages/task_form_page.dart';

import '../../../helpers/test_helpers.dart';

void main() {
  late MockTaskCubit cubit;

  setUp(() {
    cubit = MockTaskCubit();
    when(() => cubit.state).thenReturn(const TaskState());
  });

  testWidgets('requires a title and a due date', (tester) async {
    await tester.pumpWithCubit(cubit, const TaskFormPage());

    await tester.tap(find.text('Create Task'));
    await tester.pump();

    expect(find.text('Title is required'), findsOneWidget);
    expect(find.text('Due date is required'), findsOneWidget);
  });

  testWidgets('submits a valid form', (tester) async {
    final today = DateUtils.dateOnly(DateTime.now());
    // Returning false keeps the page open, as there is no route to pop to.
    when(
      () => cubit.addTask(
        title: 'Call mom',
        dueDate: today,
        description: '',
        priority: TaskPriority.medium,
      ),
    ).thenAnswer((_) async => false);
    await tester.pumpWithCubit(cubit, const TaskFormPage());

    await tester.enterText(find.byType(TextFormField).first, 'Call mom');
    await tester.ensureVisible(find.text('Select a date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Select a date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create Task'));
    await tester.pump();

    verify(
      () => cubit.addTask(
        title: 'Call mom',
        dueDate: today,
        description: '',
        priority: TaskPriority.medium,
      ),
    ).called(1);
  });

  testWidgets('fills in the existing task when editing', (tester) async {
    await tester.pumpWithCubit(cubit, TaskFormPage(task: milkTask));

    expect(find.text('Edit Task'), findsOneWidget);
    expect(find.text('Buy milk'), findsOneWidget);
    expect(find.text('Two litres'), findsOneWidget);
    expect(find.text('January 15, 2030'), findsOneWidget);
  });
}
