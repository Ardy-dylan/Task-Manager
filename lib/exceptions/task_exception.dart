/// Base exception for all task-related errors.
class TaskException implements Exception {
  final String message;

  TaskException(this.message);

  @override
  String toString() => 'TaskException: $message';
}

/// Thrown when a task with the given ID is not found.
class TaskNotFoundException extends TaskException {
  final int taskId;

  TaskNotFoundException(this.taskId)
      : super('Task with id $taskId not found.');
}

/// Thrown when the user provides invalid input.
class InvalidInputException extends TaskException {
  InvalidInputException(super.message);
}

/// Thrown when a storage operation (read/write) fails.
class StorageException extends TaskException {
  StorageException(super.message);
}
