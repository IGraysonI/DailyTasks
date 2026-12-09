part of 'logs_controller.dart';

/// Pattern matching for [LogsState].
typedef LogsStateMatch<R, S extends LogsState> = R Function(S state);

/// LogsState.
sealed class LogsState extends _$LogsStateBase {
  /// {@macro logs_state}
  const LogsState({required super.logs, required super.message});

  /// Idling state
  const factory LogsState.idle({
    required List<LogMessage> logs,
    String message,
    String? error,
  }) = LogsState$Idle;

  /// Processing
  const factory LogsState.processing({
    required List<LogMessage> logs,
    String message,
  }) = LogsState$Processing;
}

/// {@template LogsState$Idle}
/// Idling state
/// {@endtemplate}
final class LogsState$Idle extends LogsState {
  /// Idling state
  const LogsState$Idle({required super.logs, super.message = 'Idling', this.error});

  @override
  final String? error;
}

/// {@template LogsState$Processing}
/// Processing
/// {@endtemplate}
final class LogsState$Processing extends LogsState {
  /// Processing
  const LogsState$Processing({required super.logs, super.message = 'Processing'});

  @override
  String? get error => null;
}

@immutable
abstract base class _$LogsStateBase extends StateBase<LogsState> {
  const _$LogsStateBase({required this.logs, required super.message});

  /// Stored logs, newest first.
  @nonVirtual
  final List<LogMessage> logs;

  /// Pattern matching for [LogsState].
  @override
  R map<R>({
    required LogsStateMatch<R, LogsState$Idle> idle,
    required LogsStateMatch<R, LogsState$Processing> processing,
  }) => switch (this) {
    final LogsState$Idle s => idle(s),
    final LogsState$Processing s => processing(s),
    _ => throw AssertionError(),
  };

  /// Pattern matching for [LogsState].
  @override
  R maybeMap<R>({
    required R Function() orElse,
    LogsStateMatch<R, LogsState$Idle>? idle,
    LogsStateMatch<R, LogsState$Processing>? processing,
  }) => map<R>(
    idle: idle ?? (_) => orElse(),
    processing: processing ?? (_) => orElse(),
  );

  /// Pattern matching for [LogsState].
  @override
  R? mapOrNull<R>({
    LogsStateMatch<R, LogsState$Idle>? idle,
    LogsStateMatch<R, LogsState$Processing>? processing,
  }) => map<R?>(
    idle: idle ?? (_) => null,
    processing: processing ?? (_) => null,
  );

  /// Copy with method for [LogsState].
  @override
  LogsState copyWith({List<LogMessage>? logs, String? message, String? error}) => map(
    idle: (s) => LogsState.idle(
      logs: logs ?? s.logs,
      message: message ?? s.message,
      error: error ?? s.error,
    ),
    processing: (s) => LogsState.processing(logs: logs ?? s.logs, message: message ?? s.message),
  );

  @override
  String toString() => 'LogsState(logs: ${logs.length}, message: $message)';
}
