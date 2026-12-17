import 'dart:async';

import 'package:daily_tasks/src/feature/developer/controller/logs_controller.dart';
import 'package:daily_tasks/src/feature/developer/data/logs_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l/l.dart';
import 'package:mocktail/mocktail.dart';

class _MockLogsRepository extends Mock implements LogsRepository {}

LogMessage _log(String message) =>
    LogMessageVerbose(message: message, level: const LogLevel.info(), timestamp: DateTime(2026, 12, 15));

void main() {
  late _MockLogsRepository repository;
  late LogsController controller;

  setUp(() {
    repository = _MockLogsRepository();
    controller = LogsController(logsRepository: repository);
  });

  tearDown(() => controller.dispose());

  group('LogsController', () {
    test('fetchLogs loads logs from the repository', () async {
      final logs = [_log('first'), _log('second')];
      when(() => repository.getLogs()).thenAnswer((_) async => logs);

      controller.fetchLogs();
      await pumpEventQueue();

      expect(controller.state, isA<LogsState$Idle>());
      expect(controller.state.logs, logs);
    });

    test('deleteAllLogs deletes the logs and empties the list', () async {
      when(() => repository.getLogs()).thenAnswer((_) async => [_log('first')]);
      controller.fetchLogs();
      await pumpEventQueue();

      when(() => repository.deleteAllLogs()).thenAnswer((_) async {});
      controller.deleteAllLogs();
      await pumpEventQueue();

      verify(() => repository.deleteAllLogs()).called(1);
      expect(controller.state.logs, isEmpty);
    });

    test('keeps the previous logs and reports an error when the repository fails', () async {
      final logs = [_log('first')];
      when(() => repository.getLogs()).thenAnswer((_) async => logs);
      controller.fetchLogs();
      await pumpEventQueue();

      when(() => repository.deleteAllLogs()).thenThrow(Exception('database is closed'));
      controller.deleteAllLogs();
      await pumpEventQueue();

      expect(controller.state.logs, logs);
      expect(controller.state.error, isNotNull);
    });
  });

  test('deletes the logs when asked while they are being fetched', () async {
    final logs = Completer<List<LogMessage>>();
    when(() => repository.getLogs()).thenAnswer((_) => logs.future);
    when(() => repository.deleteAllLogs()).thenAnswer((_) async {});

    controller
      ..fetchLogs()
      ..deleteAllLogs();
    logs.complete([_log('first')]);
    await pumpEventQueue();

    verify(() => repository.deleteAllLogs()).called(1);
    expect(controller.state.logs, isEmpty);
  });
}
