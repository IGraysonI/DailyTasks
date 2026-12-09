import 'dart:async';

import 'package:daily_tasks/src/feature/developer/data/logs_repository.dart';
import 'package:l/l.dart';
import 'package:rxdart/rxdart.dart';

/// {@template logs_collector}
/// Persists application logs from the [l] stream.
/// {@endtemplate}
final class LogsCollector {
  /// {@macro logs_collector}
  LogsCollector({required LogsRepository logsRepository}) : _logsRepository = logsRepository;

  final LogsRepository _logsRepository;
  StreamSubscription<void>? _subscription;

  /// Delete old logs and start persisting new ones in 1-second batches.
  Future<void> start() async {
    if (_subscription != null) return;
    await _logsRepository.deleteOldLogs();
    _subscription = l
        .bufferTime(const Duration(seconds: 1))
        .where((logs) => logs.isNotEmpty)
        .asyncMap(_logsRepository.insertLogs)
        .listen(
          null,
          // Failures are not logged: a log about a failed log write would be written again and fail again.
          onError: (Object _, StackTrace _) {},
          cancelOnError: false,
        );
  }

  /// Stop persisting logs.
  Future<void> stop() async {
    await _subscription?.cancel();
    _subscription = null;
  }
}
