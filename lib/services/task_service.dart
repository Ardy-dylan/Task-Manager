import 'package:task_manager/exceptions/task_exception.dart';
import 'package:task_manager/models/normal_task.dart';
import 'package:task_manager/models/priority.dart';
import 'package:task_manager/models/task.dart';
import 'package:task_manager/models/urgent_task.dart';
import 'package:task_manager/repositories/task_repository.dart';
import 'package:task_manager/storage/json_storage.dart';

/// Business logic layer for task management.
///
/// Orchestrates [TaskRepository] (in-memory CRUD) and
/// [JsonStorage] (file persistence).
class TaskService {
  final TaskRepository _repository;
  final JsonStorage _storage;
  int _nextId = 1;

  TaskService(this._repository, this._storage);

  /// Loads tasks from the JSON file into the repository.
  /// Should be called once at application startup.
  void loadTasks() {
    final data = _storage.load();
    for (final json in data) {
      final task = _taskFromJson(json);
      _repository.add(task);
      if (task.id >= _nextId) {
        _nextId = task.id + 1;
      }
    }
  }

  /// Adds a normal task with the given parameters.
  Task addTask(String title, Priority priority, [DateTime? deadline]) {
    final task = NormalTask.newTask(_nextId++, title, priority, deadline);
    _repository.add(task);
    _persist();
    return task;
  }

  /// Adds an urgent task (priority is always high).
  Task addUrgentTask(String title, [DateTime? deadline]) {
    final task = UrgentTask.newTask(_nextId++, title, deadline);
    _repository.add(task);
    _persist();
    return task;
  }

  /// Returns all tasks.
  List<Task> getAllTasks() {
    return _repository.getAll();
  }

  /// Returns all tasks sorted by priority (high → medium → low).
  List<Task> getTasksSortedByPriority() {
    final tasks = _repository.getAll();
    tasks.sort((a, b) {
      const order = {Priority.high: 0, Priority.medium: 1, Priority.low: 2};
      return order[a.priority]!.compareTo(order[b.priority]!);
    });
    return tasks;
  }

  /// Returns all tasks sorted by creation date (newest first).
  List<Task> getTasksSortedByDate() {
    final tasks = _repository.getAll();
    tasks.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return tasks;
  }

  /// Marks the task with the given [id] as done.
  void markAsDone(int id) {
    try {
      final task = _repository.search(id);
      task.isDone = true;
      _repository.update(task);
      _persist();
    } on StateError {
      throw TaskNotFoundException(id);
    }
  }

  /// Deletes the task with the given [id].
  void deleteTask(int id) {
    try {
      _repository.search(id); // Verify it exists first.
      _repository.delete(id);
      _persist();
    } on StateError {
      throw TaskNotFoundException(id);
    }
  }

  /// Serializes all tasks and saves them to the JSON file.
  void _persist() {
    final tasks = _repository.getAll();
    final data = tasks.map((t) => t.toJson()).toList();
    _storage.save(data);
  }

  /// Reconstructs a [Task] subclass from a JSON map using the 'type' field.
  Task _taskFromJson(Map<String, dynamic> json) {
    final type = json['type'] as String? ?? 'normal';
    return switch (type) {
      'urgent' => UrgentTask.fromJson(json),
      _ => NormalTask.fromJson(json),
    };
  }
}
