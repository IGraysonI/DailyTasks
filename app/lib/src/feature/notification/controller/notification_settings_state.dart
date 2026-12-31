part of 'notification_settings_controller.dart';

/// Pattern matching for [NotificationSettingsState].
typedef NotificationSettingsStateMatch<R, S extends NotificationSettingsState> = R Function(S state);

/// NotificationSettingsState.
sealed class NotificationSettingsState extends _$NotificationSettingsStateBase {
  /// {@macro notification_settings_state}
  const NotificationSettingsState({
    required super.notificationSettings,
    required super.isPermissionGranted,
    required super.shouldRequestPermission,
    required super.openTarget,
    required super.message,
  });

  /// Idling state
  /// {@macro notification_settings_state}
  const factory NotificationSettingsState.idle({
    required NotificationSettings notificationSettings,
    required bool isPermissionGranted,
    bool shouldRequestPermission,
    NotificationTarget? openTarget,
    String message,
    String? error,
  }) = NotificationSettingsState$Idle;

  /// Processing
  /// {@macro notification_settings_state}
  const factory NotificationSettingsState.processing({
    required NotificationSettings notificationSettings,
    required bool isPermissionGranted,
    String message,
  }) = NotificationSettingsState$Processing;
}

/// {@template NotificationSettingsState$Idle}
/// Idling state
/// {@endtemplate}
final class NotificationSettingsState$Idle extends NotificationSettingsState {
  /// Idling state
  const NotificationSettingsState$Idle({
    required super.notificationSettings,
    required super.isPermissionGranted,
    super.shouldRequestPermission = false,
    super.openTarget,
    super.message = 'Idling',
    this.error,
  });

  @override
  final String? error;
}

/// {@template NotificationSettingsState$Processing}
/// Processing
/// {@endtemplate}
final class NotificationSettingsState$Processing extends NotificationSettingsState {
  /// Processing
  const NotificationSettingsState$Processing({
    required super.notificationSettings,
    required super.isPermissionGranted,
    super.message = 'Processing ',
  }) : super(shouldRequestPermission: false, openTarget: null);

  @override
  String? get error => null;
}

@immutable
abstract base class _$NotificationSettingsStateBase extends StateBase<NotificationSettingsState> {
  const _$NotificationSettingsStateBase({
    required this.notificationSettings,
    required this.isPermissionGranted,
    required this.shouldRequestPermission,
    required this.openTarget,
    required super.message,
  });

  /// Notification settings
  @nonVirtual
  final NotificationSettings notificationSettings;

  /// Whether the platform currently allows the application to show notifications.
  @nonVirtual
  final bool isPermissionGranted;

  /// Whether the permission dialog should be shown.
  /// Only the state that made this decision carries `true`; every following state carries `false`,
  /// so the dialog is shown once per decision.
  @nonVirtual
  final bool shouldRequestPermission;

  /// Tasks that should be opened, after a tap on a notification about them.
  /// Like [shouldRequestPermission], only the state that received the tap carries it.
  @nonVirtual
  final NotificationTarget? openTarget;

  /// Pattern matching for [NotificationSettingsState].
  @override
  R map<R>({
    required NotificationSettingsStateMatch<R, NotificationSettingsState$Idle> idle,
    required NotificationSettingsStateMatch<R, NotificationSettingsState$Processing> processing,
  }) => switch (this) {
    final NotificationSettingsState$Idle s => idle(s),
    final NotificationSettingsState$Processing s => processing(s),
    _ => throw AssertionError(),
  };

  /// Pattern matching for [NotificationSettingsState].
  @override
  R maybeMap<R>({
    required R Function() orElse,
    NotificationSettingsStateMatch<R, NotificationSettingsState$Idle>? idle,
    NotificationSettingsStateMatch<R, NotificationSettingsState$Processing>? processing,
  }) => map<R>(
    idle: idle ?? (_) => orElse(),
    processing: processing ?? (_) => orElse(),
  );

  /// Pattern matching for [NotificationSettingsState].
  @override
  R? mapOrNull<R>({
    NotificationSettingsStateMatch<R, NotificationSettingsState$Idle>? idle,
    NotificationSettingsStateMatch<R, NotificationSettingsState$Processing>? processing,
  }) => map<R?>(
    idle: idle ?? (_) => null,
    processing: processing ?? (_) => null,
  );

  /// Copy with method for [NotificationSettingsState].
  @override
  NotificationSettingsState copyWith({
    NotificationSettings? notificationSettings,
    bool? isPermissionGranted,
    String? message,
  }) => map(
    idle: (s) => NotificationSettingsState$Idle(
      notificationSettings: notificationSettings ?? s.notificationSettings,
      isPermissionGranted: isPermissionGranted ?? s.isPermissionGranted,
      shouldRequestPermission: s.shouldRequestPermission,
      openTarget: s.openTarget,
      message: message ?? s.message,
      error: s.error,
    ),
    processing: (s) => NotificationSettingsState$Processing(
      notificationSettings: notificationSettings ?? s.notificationSettings,
      isPermissionGranted: isPermissionGranted ?? s.isPermissionGranted,
      message: message ?? s.message,
    ),
  );

  @override
  String toString() {
    final buffer = StringBuffer()
      ..write('NotificationSettingsState(')
      ..write('notificationSettings: $notificationSettings, ')
      ..write('isPermissionGranted: $isPermissionGranted, ')
      ..write('shouldRequestPermission: $shouldRequestPermission, ')
      ..write('openTarget: $openTarget')
      ..write(')');
    return buffer.toString();
  }
}
