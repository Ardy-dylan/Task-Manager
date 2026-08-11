import 'dart:convert';
import 'dart:io';

import 'package:task_manager/exceptions/task_exception.dart';

/// Handles reading and writing task data to a local JSON file.
class JsonStorage {
  final String _filePath;

  JsonStorage([this._filePath = 'tasks.json']);

  /// Saves the list of task maps to the JSON file.
  void save(List<Map<String, dynamic>> tasks) {
    try {
      final tasksInString = jsonEncode(tasks);
      File(_filePath).writeAsStringSync(tasksInString);
    } catch (e) {
      throw StorageException('Failed to save tasks: $e');
    }
  }

  /// Loads and returns the list of task maps from the JSON file.
  /// Returns an empty list if the file does not exist.
  List<Map<String, dynamic>> load() {
    try {
      final file = File(_filePath);
      if (!file.existsSync()) {
        return [];
      }
      final content = file.readAsStringSync();
      if (content.trim().isEmpty) {
        return [];
      }
      final decoded = jsonDecode(content) as List<dynamic>;
      return decoded.cast<Map<String, dynamic>>();
    } catch (e) {
      throw StorageException('Failed to load tasks: $e');
    }
  }
}
