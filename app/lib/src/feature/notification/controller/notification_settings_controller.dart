import 'package:control/control.dart';
import 'package:daily_tasks/src/common/controller/state_base.dart';
import 'package:daily_tasks/src/feature/notification/data/notification_repository.dart';
import 'package:daily_tasks/src/feature/notification/enum/notification_channel.dart';
import 'package:daily_tasks/src/feature/notification/model/notification_settings.dart';
import 'package:flutter/foundation.dart';

part 'notification_settings_state.dart';

/// {@template notification_settings_controller}
/// Controller for managing notification settings.
/// {@endtemplate}
final class NotificationSettingsController extends StateController<NotificationSettingsState>
    with DroppableControllerHandler {
  /// {@macro notification_settings_controller}
  NotificationSettingsController({
    required NotificationRepository notificationRepository,
    super.initialState = const NotificationSettingsState.idle(
      notificationSettings: NotificationSettings.defaultSettings,
      isPermissionGranted: false,
      message: 'Initializing notification permissions',
    ),
  }) : _notificationRepository = notificationRepository;

  final NotificationRepository _notificationRepository;

  /// Load the stored notification settings into the state and check the notification permission statuses
  void checkNotificationPermissions() => handle(
    () async {
      setState(
        NotificationSettingsState.processing(
          notificationSettings: state.notificationSettings,
          isPermissionGranted: state.isPermissionGranted,
          message: 'Checking notification permissions',
        ),
      );
      final isGranted = await _notificationRepository.areNotificationsEnabled();
      final stored = await _notificationRepository.getNotificationSettings();
      final bool shouldRequest;
      // A missing flag means the permission was never requested: a fresh install or an install from before the flag.
      var requestInitialPermissions = stored?.requestInitialPermissions ?? true;
      if (requestInitialPermissions) {
        // First launch flag: request once, then clear it. The DataSource writes only non-null fields.
        await _notificationRepository.setNotificationSettings(
          const NotificationSettings(requestInitialPermissions: false),
        );
        requestInitialPermissions = false;
        shouldRequest = true;
      } else {
        shouldRequest = stored?.enableDailyTasksNotifications == true || stored?.enableWeeklyTasksNotifications == true;
      }
      // Stored values replace the current ones; values that are not stored keep the current ones.
      final notificationSettings = state.notificationSettings.copyWith(
        enableDailyTasksNotifications: stored?.enableDailyTasksNotifications,
        enableWeeklyTasksNotifications: stored?.enableWeeklyTasksNotifications,
        requestInitialPermissions: requestInitialPermissions,
      );
      setState(
        NotificationSettingsState.idle(
          notificationSettings: notificationSettings,
          isPermissionGranted: isGranted,
          // A granted permission is never requested again.
          shouldRequestPermission: shouldRequest && !isGranted,
          message: 'Notification permissions checked',
        ),
      );
    },
    error: (error, _) async => setState(
      NotificationSettingsState.idle(
        notificationSettings: state.notificationSettings,
        isPermissionGranted: state.isPermissionGranted,
        error: 'Error checking notification permissions: ${kDebugMode ? '$error' : ''}',
        message: 'Failed to check notification permissions',
      ),
    ),
  );

  /// Read the permission status from the platform again, e.g. after the user changed it in the system settings.
  /// Never asks for the permission.
  void refreshPermissionStatus() => handle(
    () async {
      setState(
        NotificationSettingsState.processing(
          notificationSettings: state.notificationSettings,
          isPermissionGranted: state.isPermissionGranted,
          message: 'Refreshing notification permission status',
        ),
      );
      final isGranted = await _notificationRepository.areNotificationsEnabled();
      setState(
        NotificationSettingsState.idle(
          notificationSettings: state.notificationSettings,
          isPermissionGranted: isGranted,
          message: 'Notification permission status refreshed',
        ),
      );
    },
    error: (error, _) async => setState(
      NotificationSettingsState.idle(
        notificationSettings: state.notificationSettings,
        isPermissionGranted: state.isPermissionGranted,
        error: kDebugMode ? 'Failed to refresh permission status: $error' : 'Failed to refresh permission status',
        message: 'Failed to refresh notification permission status',
      ),
    ),
  );

  /// Request notification permissions
  /// Current supported platforms:
  /// - Android
  /// - Windows (no permission API: always granted)
  void requestNotificationPermissions() => handle(
    () async {
      setState(
        NotificationSettingsState.processing(
          notificationSettings: state.notificationSettings,
          isPermissionGranted: state.isPermissionGranted,
          message: 'Requesting notification permissions',
        ),
      );
      final isGranted = await _notificationRepository.requestNotificationsPermission();
      setState(
        NotificationSettingsState.idle(
          notificationSettings: state.notificationSettings,
          isPermissionGranted: isGranted,
          message: 'Notification permissions requested',
        ),
      );
    },
    error: (error, _) async => setState(
      NotificationSettingsState.idle(
        notificationSettings: state.notificationSettings,
        isPermissionGranted: state.isPermissionGranted,
        error: 'Error requesting notification permissions: ${kDebugMode ? '$error' : ''}',
        message: 'Failed to request notification permissions',
      ),
    ),
  );

  /// Show a notification with [title] and [body] in the given [channel].
  void showNotification({
    required String title,
    required String body,
    NotificationChannel channel = NotificationChannel.general,
  }) => handle(
    () => _notificationRepository.showNotification(title: title, body: body, channel: channel),
    error: (error, _) async => setState(
      NotificationSettingsState.idle(
        notificationSettings: state.notificationSettings,
        isPermissionGranted: state.isPermissionGranted,
        error: kDebugMode ? 'Failed to show notification: $error' : 'Failed to show notification',
        message: 'Failed to show notification',
      ),
    ),
  );

  /// Store [notificationSettings].
  /// Turning daily or weekly notifications on checks the permission again and asks for it when it is not granted.
  void updateNotificationSettings(NotificationSettings notificationSettings) => handle(
    () async {
      final previous = state.notificationSettings;
      setState(
        NotificationSettingsState.processing(
          notificationSettings: previous,
          isPermissionGranted: state.isPermissionGranted,
          message: 'Updating settings',
        ),
      );
      await _notificationRepository.setNotificationSettings(notificationSettings);
      final turnedOn =
          (notificationSettings.enableDailyTasksNotifications == true &&
              previous.enableDailyTasksNotifications != true) ||
          (notificationSettings.enableWeeklyTasksNotifications == true &&
              previous.enableWeeklyTasksNotifications != true);
      // Check again: the user may have changed the permission in the system settings.
      final isGranted = turnedOn ? await _notificationRepository.areNotificationsEnabled() : state.isPermissionGranted;
      setState(
        NotificationSettingsState.idle(
          notificationSettings: notificationSettings,
          isPermissionGranted: isGranted,
          shouldRequestPermission: turnedOn && !isGranted,
          message: 'Settings updated',
        ),
      );
    },
    error: (error, _) async => setState(
      NotificationSettingsState.idle(
        notificationSettings: state.notificationSettings,
        isPermissionGranted: state.isPermissionGranted,
        error: kDebugMode ? 'Failed to update settings: $error' : 'Failed to update settings',
        message: 'Failed to update settings',
      ),
    ),
  );
}
