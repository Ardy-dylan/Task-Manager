import 'dart:io';

import 'package:task_manager/cli/input_handler.dart';
import 'package:task_manager/exceptions/task_exception.dart';
import 'package:task_manager/models/task.dart';
import 'package:task_manager/services/task_service.dart';

/// Interactive CLI menu for the Task Manager.
class Menu {
  final TaskService _service;
  final InputHandler _input;

  Menu(this._service, this._input);

  /// Starts the main menu loop. Runs until the user chooses to exit.
  void run() {
    print('\n========================================');
    print('       ✅  TASK MANAGER CLI  ✅');
    print('========================================\n');

    var running = true;
    while (running) {
      _printMenu();
      try {
        final choice = _input.readInt('\nYour choice: ');
        switch (choice) {
          case 1:
            _addTask();
          case 2:
            _listTasks();
          case 3:
            _markAsDone();
          case 4:
            _deleteTask();
          case 5:
            running = false;
            print('\nGoodbye! 👋\n');
          default:
            print('⚠️  Please choose a number between 1 and 5.');
        }
      } on TaskException catch (e) {
        print('❌ Error: ${e.message}');
      }
    }
  }

  void _printMenu() {
    print('\n--- Menu ---');
    print('  1. Add a task');
    print('  2. List tasks');
    print('  3. Mark a task as done');
    print('  4. Delete a task');
    print('  5. Exit');
  }

  // ─── 1. Add a task ───────────────────────────────────────────

  void _addTask() {
    print('\n--- Add a new task ---');
    try {
      final title = _input.readString('  Title: ');

      stdout.writeln('  Task type:');
      stdout.writeln('  1. Normal');
      stdout.writeln('  2. Urgent (priority = high)');
      final typeChoice = _input.readInt('  Choose type (1-2): ');

      if (typeChoice == 2) {
        final deadline = _input.readOptionalDeadline();
        final task = _service.addUrgentTask(title, deadline);
        print('✅ Urgent task #${task.id} added.');
      } else {
        stdout.writeln('\n  Priority:');
        final priority = _input.readPriority();
        final deadline = _input.readOptionalDeadline();
        final task = _service.addTask(title, priority, deadline);
        print('✅ Task #${task.id} added.');
      }
    } on TaskException catch (e) {
      print('❌ ${e.message}');
    }
  }

  // ─── 2. List tasks ──────────────────────────────────────────

  void _listTasks() {
    final tasks = _service.getAllTasks();
    if (tasks.isEmpty) {
      print('\nNo tasks yet. Add one first!');
      return;
    }

    print('\n  Sort by:');
    print('  1. Priority (high → low)');
    print('  2. Date (newest first)');
    print('  3. No sort (original order)');

    try {
      final choice = _input.readInt('  Choose (1-3): ');
      final sorted = switch (choice) {
        1 => _service.getTasksSortedByPriority(),
        2 => _service.getTasksSortedByDate(),
        _ => _service.getAllTasks(),
      };
      print('');
      _printTaskTable(sorted);
    } on TaskException catch (e) {
      print('❌ ${e.message}');
    }
  }

  void _printTaskTable(List<Task> tasks) {
    print('  ${'ID'.padRight(5)}'
        '${'Status'.padRight(9)}'
        '${'Priority'.padRight(10)}'
        '${'Type'.padRight(9)}'
        '${'Deadline'.padRight(14)}'
        'Title');
    print('  ${'-' * 65}');
    for (final task in tasks) {
      final status = task.isDone ? '[✔]' : '[ ]';
      final priority = task.priority.name.toUpperCase();
      final type = task.type;
      final deadline = task.deadline != null
          ? '${task.deadline!.year}-'
            '${task.deadline!.month.toString().padLeft(2, '0')}-'
            '${task.deadline!.day.toString().padLeft(2, '0')}'
          : '-';
      print('  ${task.id.toString().padRight(5)}'
          '${status.padRight(9)}'
          '${priority.padRight(10)}'
          '${type.padRight(9)}'
          '${deadline.padRight(14)}'
          '${task.title}');
    }
  }

  // ─── 3. Mark as done ────────────────────────────────────────

  void _markAsDone() {
    print('\n--- Mark a task as done ---');
    try {
      final id = _input.readInt('  Task ID: ');
      _service.markAsDone(id);
      print('✅ Task #$id marked as done.');
    } on TaskException catch (e) {
      print('❌ ${e.message}');
    }
  }

  // ─── 4. Delete a task ───────────────────────────────────────

  void _deleteTask() {
    print('\n--- Delete a task ---');
    try {
      final id = _input.readInt('  Task ID: ');
      _service.deleteTask(id);
      print('✅ Task #$id deleted.');
    } on TaskException catch (e) {
      print('❌ ${e.message}');
    }
  }
}
