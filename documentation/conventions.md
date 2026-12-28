# Code Conventions — DailyTasks

## Dart rules

- Follow the official Dart style guide: https://dart.dev/guides/language/effective-dart.
- Make sure that dart editor ruler is set appropriately for line length of 120.

## General Principles

**SOLID** — design principles that help create flexible and maintainable code.

**YAGNI** — "You Aren't Gonna Need It". Don't add functionality until it becomes necessary.

**KISS** — a simple solution is preferable to a sophisticated one. Code clarity matters more than brevity. No premature optimization.

**No Freezed** — plain Dart classes are used, with the @immutable annotation where needed.

**No Use Cases** — business logic lives exclusively in the Control layer.

## Feature Structure in the Application

Each feature in `app/lib/src/feature/{feature_name}` has the following structure:

```
{feature_name}/
├── controller/   # StateController and its state (business logic)
├── data/         # Repository and DataSource, interface and implementation in one file
├── enum/         # Enums owned by the feature
├── model/        # Models owned by the feature
├── service/      # Work without a screen: timers, log collection
└── widget/       # Screens, dialogs, panels and the InheritedWidget scope
```

A feature has only the folders it needs. The bounded contexts and their dependencies are described in `documentation/architecture/domain_structure.md`.

### Enums

Each enum lives in its own file inside the `enum/` folder of the feature that owns it: `app/lib/src/feature/{feature_name}/enum/{enum_name}.dart`. Enums of shared modules in `app/lib/src/common/{module}` follow the same rule: `common/{module}/enum/{enum_name}.dart`. Enums are not declared inside model, controller or widget files. An enum used by several features stays in the feature that defines its meaning; it is moved to a shared location only when it becomes a stable application-wide contract.

### Repository

The feature's data access facade. Combines several DataSources and hides infrastructure details.

```dart
class TaskRepository {
  final TaskLocalDataSource _localDataSource;
  
  TaskRepository(this._localDataSource);
  
  Future<List<Task>> getTasks() => _localDataSource.fetchTasks();
  
  Future<void> createTask(Task task) => _localDataSource.insertTask(task);
}
```

### DataSource

A data source — local DB, API, cache. Works with DAOs.

```dart
class TaskLocalDataSource {
  final SqlDatabaseSource _sqlDatabaseSource;

  TaskLocalDataSource(this._sqlDatabaseSource);

  Future<List<TaskModel>> fetchTasks() async =>  _sqlDatabaseSource.dao<TasksDao>().getAllTasks();
}
```

### Control

State management and business logic of the feature. Extends `StateController<T>` from the `control` package, where `T` is the feature state. Uses `handle()` to run asynchronous operations with automatic error handling.

**State structure:**

```dart
part 'tasks_state.dart';

sealed class TasksState {
  const TasksState({
    required this.tasks,
    required this.message,
    this.error,
  });

  final List<TaskModel> tasks;
  final String message;
  final String? error;

  const factory TasksState.idle({
    required List<TaskModel> tasks,
    required String message,
    String? error,
  }) = _Idle;

  const factory TasksState.processing({
    required List<TaskModel> tasks,
    required String message,
  }) = _Processing;
}
```

**Controller implementation:**

```dart
final class TasksController extends ReloadingController<TasksState> {
  TasksController({
    required TasksRepository tasksRepository,
    super.initialState = const TasksState.idle(
      tasks: [],
      message: 'Initializing tasks',
    ),
  }) : _tasksRepository = tasksRepository;

  final TasksRepository _tasksRepository;

  /// Fetch the list of tasks
  void fetchTasks() => change('load tasks', () async {});

  /// Delete a task
  void deleteTask(int id) => change('delete task', () => _tasksRepository.deleteTask(id));

  @override
  @protected
  TasksState processing(String message) => TasksState.processing(tasks: state.tasks, message: message);

  @override
  @protected
  TasksState idle(String message, {String? error}) =>
      TasksState.idle(tasks: state.tasks, message: message, error: error);

  @override
  @protected
  Future<TasksState> load(String message) async =>
      TasksState.idle(tasks: await _tasksRepository.getTasks(), message: message);
}
```

**Key points:**
- `ReloadingController` (`common/controller/`) is the base of controllers that change data in their repository and then load it again. `change(name, action)` shows the processing state, runs the action and loads the result; after a failure it keeps the current data and reports the error
- A missing entity is an error: the action throws a `StateError`, and `change` reports it
- A controller that does not follow "change, then reload" (settings, notifications) extends `StateController` with `SequentialControllerHandler` and uses `handle()` and `setState()` directly
- `SequentialControllerHandler` queues operations and runs them one after another; `DroppableControllerHandler` is not used, because it silently drops an operation that arrives while another is running
- An update method takes only the changed values and merges them into the state current when the operation runs, so queued updates do not overwrite each other
- Methods work with the repository and update the state on success or error
- The state has two main types: `idle` (ready) and `processing` (in progress)

A service that works without a controller (for example `DailyTasksResetService` with its timer) also reaches the data only through the repository of its feature; no class outside the data layer uses a DataSource. When it changes data, it reports the change (a stream such as `resets`), and initialization connects the report to the controller that has to reload.

### Widget

UI components and pages. They get the controller from an InheritedWidget and listen to state changes via `StateConsumer`. They render data based on the current state.

```dart
class TasksPage extends StatelessWidget {
  const TasksPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tasks'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              TasksScope.controller(context, listen: false).fetchTasks();
            },
          ),
        ],
      ),
      body: StateConsumer<TasksController, TasksState>(
        controller: TasksScope.controller(context, listen: false),
        builder: (context, state, child) {
          return Column(
            children: [
              if (state.error != null)
                ColoredBox(
                  color: Colors.red.shade100,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline, color: Colors.red),
                        const SizedBox(width: 12),
                        Expanded(child: Text(state.error!)),
                      ],
                    ),
                  ),
                ),
              if (state.tasks.isEmpty)
                const Center(
                  child: Text('No tasks yet'),
                )
              else
                Expanded(
                  child: ListView.builder(
                    itemCount: state.tasks.length,
                    itemBuilder: (context, index) {
                      final task = state.tasks[index];
                      return ListTile(
                        title: Text(task.title),
                        subtitle: Text('Weight: ${task.weight}'),
                        trailing: Checkbox(
                          value: task.isCompleted,
                          onChanged: (_) {},
                        ),
                        onTap: () {},
                      );
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
```

**Interacting with the controller:**
- Obtaining: `TasksScope.controller(context)`, the InheritedWidget scope of the feature; with `listen: false` in callbacks
- Listening to state: `StateConsumer<TasksController, TasksState>`
- Calling methods: `controller.fetchTasks()`, `controller.toggleTaskCompletion(id)`

**No `Container`:** `Container` and `AnimatedContainer` are not used; take the widget that does exactly what is needed:
- `SizedBox` for a size, `ConstrainedBox` for limits
- `Padding` for inner and outer spacing
- `ColoredBox` for a plain color, `DecoratedBox` for a border, shape, gradient or shadow
- `Center` or `Align` for the position
- `TweenAnimationBuilder` or a specific animated widget (`AnimatedPadding`, `AnimatedOpacity`) for animations

Unlike `Container`, `DecoratedBox` does not keep its child off the border: add the border width to the `Padding` inside it.

## Naming

- **Classes:** PascalCase (`Task`, `TasksController`, `TaskRepository`)
- **Variables, methods:** camelCase (`getTasks`, `taskList`, `isCompleted`)
- **Constants:** camelCase (`maxDailyWeight`, `defaultTaskTimeout`)
- **Private members:** `_privateMember`
- **Files:** snake_case (`tasks_controller.dart`, `task_repository.dart`)

## Comments

Keep comments to a minimum. Code should be self-documenting. Comments only for:
- Non-trivial business logic
- Why something is done this way and not another (not what)
- TODO, FIXME, NOTE

```dart
// Weight is recalculated taking into account the tasks completed today
int calculateRemainingWeight() {
  return maxDailyWeight - completedWeight;
}
```

## Imports

Only `package:` imports are used, also for files of the same package; relative imports are an analyzer error (`always_use_package_imports`). Order (`directives_ordering`):

1. `dart:` imports, followed by an empty line
2. All `package:` imports in one alphabetical list, without empty lines between them

```dart
import 'dart:async';

import 'package:control/control.dart';
import 'package:daily_tasks/src/common/util/error_util.dart';
import 'package:daily_tasks/src/feature/daily_tasks/data/daily_tasks_repository.dart';
import 'package:material_ui/material_ui.dart';
```

## Null Safety

Full null safety. Use `?` and `!` only when logically justified. Avoid `!` in production code.

```dart
String? taskName; // may be null
String taskId;    // never null
final result = taskName ?? 'Unknown'; // safe handling
```

## Testing

Unit and widget tests live in `app/test/` with the same structure as `app/lib/src/`. Integration tests live in `app/integration_test/`, package tests in `packages/<name>/test/`. Cover with tests:
- Business logic (Control)
- Repository (only when it contains logic beyond delegating to the DataSource) and DataSource
- Critical UI scenarios

Each layer is tested against the layer directly below it: Control and Repository with `mocktail` mocks of the lower interface, DataSource and DAO with a real database over in-memory Drift. Tests verify with `expect` and never use `print`. Rationale and setup: `documentation/adr/2026-12-09-testing-strategy.md`.

```
app/test/
└── feature/
    └── daily_tasks/
        ├── controller/
        │   └── daily_tasks_controller_test.dart
        └── data/
            └── daily_tasks_datasource_test.dart
```
