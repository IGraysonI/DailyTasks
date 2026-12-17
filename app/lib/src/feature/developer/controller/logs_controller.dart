import 'package:control/control.dart';
import 'package:daily_tasks/src/common/controller/state_base.dart';
import 'package:daily_tasks/src/feature/developer/data/logs_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:l/l.dart';

part 'logs_state.dart';

/// {@template logs_controller}
/// Controller for viewing and deleting stored application logs.
/// {@endtemplate}
final class LogsController extends StateController<LogsState> with SequentialControllerHandler {
  /// {@macro logs_controller}
  LogsController({
    required LogsRepository logsRepository,
    super.initialState = const LogsState.idle(logs: [], message: 'Initializing logs'),
  }) : _logsRepository = logsRepository;

  final LogsRepository _logsRepository;

  /// Get stored logs.
  void fetchLogs() => handle(
    () async {
      setState(LogsState.processing(logs: state.logs, message: 'Fetching logs'));
      final logs = await _logsRepository.getLogs();
      setState(LogsState.idle(logs: logs, message: 'Logs retrieved'));
    },
    error: (error, _) async => setState(
      LogsState.idle(
        logs: state.logs,
        error: kDebugMode ? 'Error fetching logs: $error' : 'Error fetching logs',
        message: 'Failed to get logs',
      ),
    ),
  );

  /// Delete all stored logs.
  void deleteAllLogs() => handle(
    () async {
      setState(LogsState.processing(logs: state.logs, message: 'Deleting logs'));
      await _logsRepository.deleteAllLogs();
      setState(const LogsState.idle(logs: [], message: 'All logs deleted'));
    },
    error: (error, _) async => setState(
      LogsState.idle(
        logs: state.logs,
        error: kDebugMode ? 'Error deleting logs: $error' : 'Error deleting logs',
        message: 'Failed to delete logs',
      ),
    ),
  );
}
