# Task Manager CLI

A command-line task management application written in pure Dart.

## Features

- **Add tasks** — with title, priority (low/medium/high), and optional deadline
- **Urgent tasks** — automatically set to high priority
- **List tasks** — sorted by priority or creation date
- **Mark tasks as done**
- **Delete tasks**
- **JSON persistence** — tasks are saved to a local `tasks.json` file

## Project Structure

```
lib/
├── cli/
│   ├── input_handler.dart    # User input reading & validation
│   └── menu.dart             # Interactive CLI menu
├── exceptions/
│   └── task_exception.dart   # Custom exception hierarchy
├── interfaces/
│   └── repository.dart       # Generic Repository<T> interface
├── models/
│   ├── priority.dart         # Priority enum (low, medium, high)
│   ├── task.dart             # Abstract Task class
│   ├── normal_task.dart      # NormalTask (any priority)
│   └── urgent_task.dart      # UrgentTask (always high)
├── repositories/
│   └── task_repository.dart  # In-memory task repository
├── services/
│   └── task_service.dart     # Business logic layer
└── storage/
    └── json_storage.dart     # JSON file persistence
```

## How to Run

```bash
dart run
```

## How to Run Tests

```bash
dart test
```

## Architecture

```
CLI (Menu + InputHandler)
        │
   TaskService       ← business logic, sorting, ID management
        │
  TaskRepository     ← in-memory CRUD (implements Repository<Task>)
        │
   JsonStorage       ← file read/write (tasks.json)
```

## Technical Highlights

| Requirement               | Implementation                                  |
|---------------------------|------------------------------------------------|
| Abstract classes          | `Task` (abstract) → `NormalTask` / `UrgentTask` |
| Inheritance               | `NormalTask extends Task`, `UrgentTask extends Task` |
| Interface                 | `Repository<T>` (abstract class as interface)   |
| Generics                  | `Repository<T>`, `List<Task>`                   |
| Custom exceptions         | `TaskException`, `TaskNotFoundException`, `InvalidInputException`, `StorageException` |
| JSON persistence          | `JsonStorage` with `save()` / `load()`          |
| Unit tests                | 7 tests covering repository, service, and models |
