import 'dart:io';

import 'package:task_manager/exceptions/task_exception.dart';
import 'package:task_manager/models/priority.dart';

/// Utility class for reading and validating user input from stdin.
class InputHandler {
  /// Reads a non-empty string from the user.
  String readString(String prompt) {
    stdout.write(prompt);
    final input = stdin.readLineSync()?.trim() ?? '';
    if (input.isEmpty) {
      throw InvalidInputException('Input cannot be empty.');
    }
    return input;
  }

  /// Reads an integer from the user.
  int readInt(String prompt) {
    stdout.write(prompt);
    final input = stdin.readLineSync()?.trim() ?? '';
    final value = int.tryParse(input);
    if (value == null) {
      throw InvalidInputException('"$input" is not a valid number.');
    }
    return value;
  }

  /// Reads a priority choice (1 = low, 2 = medium, 3 = high).
  Priority readPriority() {
    stdout.writeln('  1. Low');
    stdout.writeln('  2. Medium');
    stdout.writeln('  3. High');
    final choice = readInt('  Choose priority (1-3): ');
    return switch (choice) {
      1 => Priority.low,
      2 => Priority.medium,
      3 => Priority.high,
      _ => throw InvalidInputException('Priority must be 1, 2, or 3.'),
    };
  }

  /// Reads an optional deadline in YYYY-MM-DD format.
  /// Returns null if the user presses Enter without typing.
  DateTime? readOptionalDeadline() {
    stdout.write('  Deadline (YYYY-MM-DD, or press Enter to skip): ');
    final input = stdin.readLineSync()?.trim() ?? '';
    if (input.isEmpty) {
      return null;
    }
    final date = DateTime.tryParse(input);
    if (date == null) {
      throw InvalidInputException('"$input" is not a valid date (YYYY-MM-DD).');
    }
    return date;
  }
}
