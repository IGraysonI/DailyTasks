import 'package:daily_tasks/src/common/controller/enum/change_kind.dart';
import 'package:daily_tasks/src/common/controller/reloading_controller.dart';
import 'package:daily_tasks/src/common/controller/state_base.dart';
import 'package:daily_tasks/src/common/enum/reward_status.dart';
import 'package:daily_tasks/src/common/extensions/cycle_start_extension.dart';
import 'package:daily_tasks/src/feature/weekly_tasks/data/weekly_tasks_repository.dart';
import 'package:database/database.dart';
import 'package:flutter/foundation.dart';

part 'weekly_tasks_state.dart';

/// {@template weekly_tasks_controller}
/// Controller for managing and viewing weekly tasks.
/// {@endtemplate}
final class WeeklyTasksController extends ReloadingController<WeeklyTasksState> {
  /// {@macro weekly_tasks_controller}
  WeeklyTasksController({
    required WeeklyTasksRepository weeklyTasksRepository,
    DateTime Function() now = DateTime.now,
    super.initialState = const WeeklyTasksState.idle(
      weeklyTasks: [],
      message: 'Initializing weekly tasks',
    ),
  }) : _weeklyTasksRepository = weeklyTasksRepository,
       _now = now;

  final WeeklyTasksRepository _weeklyTasksRepository;
  final DateTime Function() _now;

  /// Monday of the current week: only a completion in it counts.
  DateTime get _week => _now().startOfWeek;

  /// Create new weekly task
  void createWeeklyTask({
    required String title,
    required String? description,
    required int weight,
  }) => change(
    'create weekly task',
    () => _weeklyTasksRepository.createWeeklyTask(
      WeeklyTaskModel.create(title: title, description: description, weight: weight),
    ),
  );

  /// Update existing weekly task
  void updateWeeklyTask({
    required int weeklyTaskId,
    required String title,
    required String? description,
    required int weight,
  }) => change('update weekly task', () async {
    final task = await _weeklyTasksRepository.getWeeklyTaskById(weeklyTaskId, week: _week);
    if (task == null) throw StateError('Weekly task $weeklyTaskId not found');
    await _weeklyTasksRepository.updateWeeklyTask(
      task.copyWith(title: title, description: () => description, weight: weight),
    );
  });

  /// Delete the existing weekly task
  void deleteWeeklyTask(int weeklyTaskId) => change(
    'delete weekly task',
    () => _weeklyTasksRepository.deleteWeeklyTask(weeklyTaskId),
    kind: ChangeKind.delete,
  );

  /// Toggle the completion status of a weekly task
  void toggleWeeklyTaskCompletion(int weeklyTaskId) => change(
    'toggle weekly task completion',
    () => _weeklyTasksRepository.toggleWeeklyTaskCompletion(weeklyTaskId, week: _week),
  );

  /// Get the list of [WeeklyTaskModel]
  void fetchWeeklyTasks() => change('load weekly tasks', () async {}, kind: ChangeKind.load);

  /// Delete all [WeeklyTask]
  void deleteAllWeeklyTasks() =>
      change('delete all weekly tasks', _weeklyTasksRepository.deleteAllWeeklyTasks, kind: ChangeKind.delete);

  /// Reset all weekly tasks.
  void resetWeeklyTasks() => change('reset weekly tasks', _weeklyTasksRepository.resetWeeklyTasks);

  @override
  @protected
  WeeklyTasksState processing(String message) =>
      WeeklyTasksState.processing(weeklyTasks: state.weeklyTasks, message: message);

  @override
  @protected
  WeeklyTasksState idle(String message, {ChangeKind? error}) =>
      WeeklyTasksState.idle(weeklyTasks: state.weeklyTasks, message: message, error: error);

  @override
  @protected
  Future<WeeklyTasksState> load(String message) async => WeeklyTasksState.idle(
    weeklyTasks: await _weeklyTasksRepository.getWeeklyTasks(week: _week),
    message: message,
  );
}
