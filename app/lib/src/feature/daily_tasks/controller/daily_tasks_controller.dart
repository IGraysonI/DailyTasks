import 'package:daily_tasks/src/common/controller/enum/change_kind.dart';
import 'package:daily_tasks/src/common/controller/reloading_controller.dart';
import 'package:daily_tasks/src/common/controller/state_base.dart';
import 'package:daily_tasks/src/common/enum/reward_status.dart';
import 'package:daily_tasks/src/common/extensions/cycle_start_extension.dart';
import 'package:daily_tasks/src/feature/daily_tasks/data/daily_tasks_repository.dart';
import 'package:database/database.dart';
import 'package:flutter/foundation.dart';

part 'daily_tasks_state.dart';

/// {@template daily_tasks_controller}
/// Controller for managing and viewing daily tasks.
/// {@endtemplate}
final class DailyTasksController extends ReloadingController<DailyTasksState> {
  /// {@macro daily_tasks_controller}
  DailyTasksController({
    required DailyTasksRepository dailyTasksRepository,
    DateTime Function() now = DateTime.now,
    super.initialState = const DailyTasksState.idle(
      dailyTasks: [],
      message: 'Initializing daily tasks',
    ),
  }) : _dailyTasksRepository = dailyTasksRepository,
       _now = now;

  final DailyTasksRepository _dailyTasksRepository;
  final DateTime Function() _now;

  /// The current day: only a completion in it counts.
  DateTime get _day => _now().startOfDay;

  /// Create new daily task
  void createDailyTask({
    required String title,
    required String? description,
    required int weight,
  }) => change(
    'create daily task',
    () => _dailyTasksRepository.createDailyTask(
      DailyTaskModel.create(title: title, description: description, weight: weight),
    ),
  );

  /// Update existing daily task
  void updateDailyTask({
    required int dailyTaskId,
    required String title,
    required String? description,
    required int weight,
  }) => change('update daily task', () async {
    final task = await _dailyTasksRepository.getDailyTaskById(dailyTaskId, day: _day);
    if (task == null) throw StateError('Daily task $dailyTaskId not found');
    await _dailyTasksRepository.updateDailyTask(
      task.copyWith(title: title, description: () => description, weight: weight),
    );
  });

  /// Delete the existing daily task
  void deleteDailyTask(int dailyTaskId) =>
      change('delete daily task', () => _dailyTasksRepository.deleteDailyTask(dailyTaskId), kind: ChangeKind.delete);

  /// Toggle the completion status of a daily task
  void toggleTaskCompletion(int dailyTaskId) =>
      change('toggle daily task completion', () => _dailyTasksRepository.toggleTaskCompletion(dailyTaskId, day: _day));

  /// Get the list of [DailyTaskModel]
  void fetchDailyTasks() => change('load daily tasks', () async {}, kind: ChangeKind.load);

  /// Delete all [DailyTask]
  void deleteAllDailyTasks() =>
      change('delete all daily tasks', _dailyTasksRepository.deleteAllDailyTasks, kind: ChangeKind.delete);

  /// Reset all daily tasks.
  void resetDailyTasks() => change('reset daily tasks', _dailyTasksRepository.resetDailyTasks);

  @override
  @protected
  DailyTasksState processing(String message) =>
      DailyTasksState.processing(dailyTasks: state.dailyTasks, message: message);

  @override
  @protected
  DailyTasksState idle(String message, {ChangeKind? error}) =>
      DailyTasksState.idle(dailyTasks: state.dailyTasks, message: message, error: error);

  @override
  @protected
  Future<DailyTasksState> load(String message) async => DailyTasksState.idle(
    dailyTasks: await _dailyTasksRepository.getDailyTasks(day: _day),
    message: message,
  );
}
