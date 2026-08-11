import 'package:task_manager/cli/input_handler.dart';
import 'package:task_manager/cli/menu.dart';
import 'package:task_manager/repositories/task_repository.dart';
import 'package:task_manager/services/task_service.dart';
import 'package:task_manager/storage/json_storage.dart';

void main() {
  // Build the dependency chain: Storage → Repository → Service → Menu
  final storage = JsonStorage();
  final repository = TaskRepository();
  final service = TaskService(repository, storage);

  // Load persisted tasks from the JSON file.
  service.loadTasks();

  // Start the interactive CLI menu.
  final input = InputHandler();
  final menu = Menu(service, input);
  menu.run();
}
