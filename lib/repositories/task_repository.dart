import "package:task_manager/interfaces/repository.dart";
import 'package:task_manager/models/task.dart';

class TaskRepository implements Repository<Task> {
  TaskRepository();
  @override
  void add(Task task) {
    _tasks.add(task);
  }

  @override
  void delete(int id) {
    var task = _tasks.firstWhere((task) => task.id == id);
    _tasks.remove(task);
  }

  @override
  void update(Task task) {
    int i = _tasks.indexWhere((t) => t.id == task.id);
    _tasks[i] = task;
  }

  @override
  Task search(int id) {
    return _tasks.firstWhere((t) => t.id == id);
  }

  @override
  List<Task> getAll() {
    return List.from(_tasks);
    
  }

  final List<Task> _tasks = [];
}
