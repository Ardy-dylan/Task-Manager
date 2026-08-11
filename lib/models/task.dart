import 'package:task_manager/models/priority.dart';

abstract class Task {
  final int id;
  String title;
  Priority priority;
  final DateTime createdAt;
  DateTime? deadline;
  bool isDone;

  /// Subclass type identifier used for JSON serialization.
  String get type;

  Task(
    this.id,
    this.title,
    this.priority,
    this.createdAt,
    this.isDone, [
    this.deadline,
  ]);

  Map<String, dynamic> toJson() {
    String priorityInString = switch(priority){
      Priority.high => 'high',
      Priority.medium => 'medium',
      Priority.low => 'low'
    };
    return {
      'type': type,
      'id': id,
      'title': title,
      'priority': priorityInString,
      'createdAt': createdAt.toIso8601String(),
      'deadline': deadline?.toIso8601String(),
      'isDone': isDone,
    };
  }
}
