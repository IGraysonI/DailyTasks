part of 'custom_tasks_controller.dart';

/// Pattern matching for [CustomTasksState].
typedef CustomTasksStateMatch<R, S extends CustomTasksState> = R Function(S state);

/// CustomTasksState.
sealed class CustomTasksState extends _$CustomTasksStateBase {
  /// {@macro custom_tasks_state}
  const CustomTasksState({
    required super.tasks,
    required super.categories,
    required super.message,
  });

  /// Idling state
  /// {@macro custom_tasks_state}
  const factory CustomTasksState.idle({
    required List<CustomTaskModel> tasks,
    required List<CustomTaskCategoryModel> categories,
    String message,
    ChangeKind? error,
  }) = CustomTasksState$Idle;

  /// Processing
  /// {@macro custom_tasks_state}
  const factory CustomTasksState.processing({
    required List<CustomTaskModel> tasks,
    required List<CustomTaskCategoryModel> categories,
    String message,
  }) = CustomTasksState$Processing;
}

/// {@template CustomTasksState$Idle}
/// Idling state
/// {@endtemplate}
final class CustomTasksState$Idle extends CustomTasksState {
  /// Idling state
  const CustomTasksState$Idle({
    required super.tasks,
    required super.categories,
    super.message = 'Idling',
    this.error,
  });

  @override
  final ChangeKind? error;
}

/// {@template CustomTasksState$Processing}
/// Processing
/// {@endtemplate}
final class CustomTasksState$Processing extends CustomTasksState {
  /// Processing
  const CustomTasksState$Processing({
    required super.tasks,
    required super.categories,
    super.message = 'Processing ',
  });

  @override
  ChangeKind? get error => null;
}

@immutable
abstract base class _$CustomTasksStateBase extends StateBase<CustomTasksState> {
  const _$CustomTasksStateBase({
    required this.tasks,
    required this.categories,
    required super.message,
  });

  /// All tasks, also those of completed categories.
  @nonVirtual
  final List<CustomTaskModel> tasks;

  /// All categories, also the completed ones.
  @nonVirtual
  final List<CustomTaskCategoryModel> categories;

  /// Categories in use; those whose end date has come at [now] are first.
  List<CustomTaskCategoryModel> openCategories(DateTime now) {
    final due = <CustomTaskCategoryModel>[];
    final others = <CustomTaskCategoryModel>[];
    for (final category in categories) {
      if (category.isCompleted) continue;
      (EndDateStatus.of(category.endDate, now).isDue ? due : others).add(category);
    }
    return [...due, ...others];
  }

  /// Completed categories.
  List<CustomTaskCategoryModel> get completedCategories => [
    for (final category in categories)
      if (category.isCompleted) category,
  ];

  /// Tasks of the category [categoryId]; `null` for the tasks without one.
  List<CustomTaskModel> tasksOf(CustomTaskCategoryId? categoryId) => [
    for (final task in tasks)
      if (task.categoryId == categoryId) task,
  ];

  /// Tasks that do not belong to a completed category.
  List<CustomTaskModel> get openTasks {
    final completed = {for (final category in completedCategories) category.id};
    return [
      for (final task in tasks)
        if (!completed.contains(task.categoryId)) task,
    ];
  }

  /// Pattern matching for [CustomTasksState].
  @override
  R map<R>({
    required CustomTasksStateMatch<R, CustomTasksState$Idle> idle,
    required CustomTasksStateMatch<R, CustomTasksState$Processing> processing,
  }) => switch (this) {
    final CustomTasksState$Idle s => idle(s),
    final CustomTasksState$Processing s => processing(s),
    _ => throw AssertionError(),
  };

  /// Pattern matching for [CustomTasksState].
  @override
  R maybeMap<R>({
    required R Function() orElse,
    CustomTasksStateMatch<R, CustomTasksState$Idle>? idle,
    CustomTasksStateMatch<R, CustomTasksState$Processing>? processing,
  }) => map<R>(
    idle: idle ?? (_) => orElse(),
    processing: processing ?? (_) => orElse(),
  );

  /// Pattern matching for [CustomTasksState].
  @override
  R? mapOrNull<R>({
    CustomTasksStateMatch<R, CustomTasksState$Idle>? idle,
    CustomTasksStateMatch<R, CustomTasksState$Processing>? processing,
  }) => map<R?>(
    idle: idle ?? (_) => null,
    processing: processing ?? (_) => null,
  );

  /// Copy with method for [CustomTasksState].
  @override
  CustomTasksState copyWith({
    List<CustomTaskModel>? tasks,
    List<CustomTaskCategoryModel>? categories,
    String? message,
    ChangeKind? error,
  }) => map(
    idle: (s) => CustomTasksState$Idle(
      tasks: tasks ?? s.tasks,
      categories: categories ?? s.categories,
      message: message ?? s.message,
      error: error ?? s.error,
    ),
    processing: (s) => CustomTasksState$Processing(
      tasks: tasks ?? s.tasks,
      categories: categories ?? s.categories,
      message: message ?? s.message,
    ),
  );

  @override
  String toString() {
    final buffer = StringBuffer()
      ..write('CustomTasksState(')
      ..write('message: $message')
      ..write(')');
    return buffer.toString();
  }
}
