import 'dart:io';

import 'package:task_manager/exceptions/task_exception.dart';
import 'package:task_manager/models/normal_task.dart';
import 'package:task_manager/models/priority.dart';
import 'package:task_manager/models/urgent_task.dart';
import 'package:task_manager/repositories/task_repository.dart';
import 'package:task_manager/services/task_service.dart';
import 'package:task_manager/storage/json_storage.dart';
import 'package:test/test.dart';

void main() {
  // ─── TaskRepository tests ──────────────────────────────────

  group('TaskRepository', () {
    late TaskRepository repo;

    setUp(() {
      repo = TaskRepository();
    });

    test('add and retrieve a task', () {
      final task = NormalTask.newTask(1, 'Test task', Priority.medium);
      repo.add(task);

      final all = repo.getAll();
      expect(all.length, equals(1));
      expect(all.first.title, equals('Test task'));
      expect(all.first.priority, equals(Priority.medium));
    });

    test('delete a task', () {
      final task = NormalTask.newTask(1, 'To delete', Priority.low);
      repo.add(task);
      repo.delete(1);

      expect(repo.getAll(), isEmpty);
    });

    test('search for a non-existent task throws StateError', () {
      expect(() => repo.search(999), throwsA(isA<StateError>()));
    });
  });

  // ─── TaskService tests ─────────────────────────────────────

  group('TaskService', () {
    late TaskService service;
    late String tempFilePath;

    setUp(() {
      // Use a temporary file for each test to avoid side effects.
      tempFilePath =
          'test_tasks_${DateTime.now().millisecondsSinceEpoch}.json';
      final storage = JsonStorage(tempFilePath);
      final repo = TaskRepository();
      service = TaskService(repo, storage);
    });

    tearDown(() {
      // Clean up the temp file after each test.
      final file = File(tempFilePath);
      if (file.existsSync()) {
        file.deleteSync();
      }
    });

    test('add and list tasks', () {
      service.addTask('Task A', Priority.low);
      service.addUrgentTask('Task B');

      final tasks = service.getAllTasks();
      expect(tasks.length, equals(2));
      expect(tasks[0].title, equals('Task A'));
      expect(tasks[1].title, equals('Task B'));
      expect(tasks[1].priority, equals(Priority.high));
    });

    test('mark a task as done', () {
      final task = service.addTask('Do homework', Priority.medium);
      expect(task.isDone, isFalse);

      service.markAsDone(task.id);

      final updated = service.getAllTasks().firstWhere((t) => t.id == task.id);
      expect(updated.isDone, isTrue);
    });

    test('delete a task through service', () {
      final task = service.addTask('Temporary', Priority.low);
      service.deleteTask(task.id);

      expect(service.getAllTasks(), isEmpty);
    });

    test('delete non-existent task throws TaskNotFoundException', () {
      expect(
        () => service.deleteTask(999),
        throwsA(isA<TaskNotFoundException>()),
      );
    });
  });

  // ─── Model JSON round-trip test ────────────────────────────

  group('JSON serialization', () {
    test('NormalTask and UrgentTask round-trip through toJson/fromJson', () {
      final deadline = DateTime(2026, 12, 31);

      final normal =
          NormalTask.newTask(1, 'Normal task', Priority.medium, deadline);
      final normalJson = normal.toJson();
      final restoredNormal = NormalTask.fromJson(normalJson);

      expect(restoredNormal.id, equals(1));
      expect(restoredNormal.title, equals('Normal task'));
      expect(restoredNormal.priority, equals(Priority.medium));
      expect(restoredNormal.deadline, equals(deadline));
      expect(restoredNormal.isDone, isFalse);
      expect(normalJson['type'], equals('normal'));

      final urgent = UrgentTask.newTask(2, 'Urgent task', deadline);
      final urgentJson = urgent.toJson();
      final restoredUrgent = UrgentTask.fromJson(urgentJson);

      expect(restoredUrgent.id, equals(2));
      expect(restoredUrgent.title, equals('Urgent task'));
      expect(restoredUrgent.priority, equals(Priority.high));
      expect(restoredUrgent.deadline, equals(deadline));
      expect(urgentJson['type'], equals('urgent'));
    });
  });
}
