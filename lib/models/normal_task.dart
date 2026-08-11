import 'package:task_manager/models/priority.dart';
import 'package:task_manager/models/task.dart';

class NormalTask extends Task {
  @override
  String get type => 'normal';

  NormalTask.newTask(
    int id,
    String title,
    Priority priority, [
    DateTime? deadline,
  ]) : super(id, title, priority, DateTime.now(), false, deadline);

  NormalTask.fromJson(Map<String, dynamic> json)
    : super(
        json['id'] as int,
        json['title'] as String,
        switch (json['priority'] as String) {
          'medium' => Priority.medium,
          'low' => Priority.low,
          _ => Priority.low,
        },
        DateTime.parse(json['createdAt'] as String),
        json['isDone'] as bool,
        json['deadline'] != null ? DateTime.parse(json['deadline'] as String) : null
      );
}
