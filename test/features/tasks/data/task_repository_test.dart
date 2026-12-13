import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:mocktail/mocktail.dart';
import 'package:task_manager/core/error/storage_exception.dart';
import 'package:task_manager/features/tasks/data/datasources/task_local_data_source.dart';
import 'package:task_manager/features/tasks/data/models/task_model.dart';
import 'package:task_manager/features/tasks/data/repositories/task_repository_impl.dart';

import '../../../helpers/test_helpers.dart';

class MockDataSource extends Mock implements TaskLocalDataSource {}

void main() {
  group('with a mocked data source', () {
    late MockDataSource dataSource;
    late TaskRepositoryImpl repository;

    setUp(() {
      dataSource = MockDataSource();
      repository = TaskRepositoryImpl(dataSource);
      when(() => dataSource.write(any(), any())).thenAnswer((_) async {});
      when(() => dataSource.delete(any())).thenAnswer((_) async {});
    });

    test('fetches tasks', () async {
      when(() => dataSource.readAll()).thenReturn([TaskModel.toMap(milkTask)]);

      expect(await repository.getTasks(), [milkTask]);
    });

    test('adds a task', () async {
      await repository.addTask(milkTask);

      verify(
        () => dataSource.write(milkTask.id, TaskModel.toMap(milkTask)),
      ).called(1);
    });

    test('updates a task', () async {
      final updated = milkTask.copyWith(title: 'New title');

      await repository.updateTask(updated);

      verify(
        () => dataSource.write(updated.id, TaskModel.toMap(updated)),
      ).called(1);
    });

    test('deletes a task', () async {
      await repository.deleteTask('1');

      verify(() => dataSource.delete('1')).called(1);
    });

    test('wraps read errors in StorageException', () {
      when(() => dataSource.readAll()).thenThrow(Exception('disk'));

      expect(repository.getTasks(), throwsA(isA<StorageException>()));
    });

    test('wraps corrupted data in StorageException', () {
      when(() => dataSource.readAll()).thenReturn([
        {'id': 1},
      ]);

      expect(repository.getTasks(), throwsA(isA<StorageException>()));
    });

    test('wraps write errors in StorageException', () {
      when(() => dataSource.write(any(), any())).thenThrow(Exception('disk'));

      expect(repository.addTask(milkTask), throwsA(isA<StorageException>()));
    });

    test('wraps delete errors in StorageException', () {
      when(() => dataSource.delete(any())).thenThrow(Exception('disk'));

      expect(repository.deleteTask('1'), throwsA(isA<StorageException>()));
    });
  });

  group('with a real Hive box', () {
    late Directory directory;

    setUp(() async {
      directory = await Directory.systemTemp.createTemp('tasks_test');
      Hive.init(directory.path);
    });

    tearDown(() async {
      await Hive.close();
      await directory.delete(recursive: true);
    });

    Future<TaskRepositoryImpl> openRepository() async {
      final box = await Hive.openBox<dynamic>('tasks');
      return TaskRepositoryImpl(HiveTaskLocalDataSource(box));
    }

    test('returns an empty list for new storage', () async {
      final repository = await openRepository();

      expect(await repository.getTasks(), isEmpty);
    });

    test('keeps tasks after the box is reopened', () async {
      await (await openRepository()).addTask(milkTask);
      await Hive.close();

      expect(await (await openRepository()).getTasks(), [milkTask]);
    });
  });
}
