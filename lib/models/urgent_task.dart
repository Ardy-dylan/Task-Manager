import 'package:task_manager/models/priority.dart';
import 'package:task_manager/models/task.dart';

class UrgentTask extends Task {
  @override
  String get type => 'urgent';

  UrgentTask.newTask(
    int id,
    String title, [
    DateTime? deadline,
  ]) : super(id, title, Priority.high, DateTime.now(), false, deadline);

  UrgentTask.fromJson(Map<String, dynamic> json)
    : super(
        json['id'] as int,
        json['title'] as String,
        Priority.high,
        DateTime.parse(json['createdAt'] as String),
        json['isDone'] as bool,
        json['deadline'] != null ? DateTime.parse(json['deadline'] as String) : null
      );
}
