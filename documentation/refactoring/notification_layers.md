# Refactoring: Notification Layers

## Problem

The `notification` feature breaks the call chain `Widget → Control → Repository → DataSource`:

1. `NotificationSettingsController` calls `NotificationSettingsDatasource` directly; the feature has no Repository.
2. `NotificationSettingsController` calls `FlutterLocalNotificationsPlugin` directly (permission check, permission request, showing notifications) and generates notification ids with `Uuid`. The plugin is infrastructure and belongs behind a DataSource.
3. Business logic sits in the DataSource: `shouldRequestNotificationPermissions` decides whether to ask for permission and, as a side effect of that read, clears the `requestInitialPermissions` flag.

Because of 1 and 2, the controller cannot be tested with a mocked lower layer as `documentation/adr/2026-12-09-testing-strategy.md` requires.

## Solution

Structure of the feature after the refactoring:

```
notification/
├── controller/notification_settings_controller.dart   # permission rule, settings state
├── data/notification_repository.dart                  # NotificationRepository over both DataSources
├── data/notification_settings_datasource.dart         # SharedPreferences only: read and write settings
└── data/notification_platform_datasource.dart         # FlutterLocalNotificationsPlugin: permission and show
```

One Repository serves the feature; it combines the stored settings and the platform, so the controller depends on a single interface.

```dart
abstract interface class NotificationRepository {
  Future<NotificationSettings?> getNotificationSettings();
  Future<void> setNotificationSettings(NotificationSettings notificationSettings);
  Future<bool> areNotificationsEnabled();
  Future<bool> requestNotificationsPermission();
  Future<void> showNotification({required String title, required String body, required NotificationChannel channel});
}
```

`NotificationPlatformDatasource` wraps `FlutterLocalNotificationsPlugin`: it resolves the Android implementation (returning `false` on other platforms, as now) and generates notification ids. `Uuid` leaves the controller.

`NotificationSettingsDatasource` loses `shouldRequestNotificationPermissions`; it only reads and writes `NotificationSettings`.

The permission rule moves to `NotificationSettingsController.checkNotificationPermissions` unchanged in behaviour: missing stored values count as `false`, as in the current DataSource.

```dart
final stored = await _notificationRepository.getNotificationSettings();
final isGranted = await _notificationRepository.areNotificationsEnabled();
final bool shouldRequest;
if (stored?.requestInitialPermissions == true) {
  // the DataSource writes only non-null fields, so the other stored values are kept
  await _notificationRepository.setNotificationSettings(
    const NotificationSettings(requestInitialPermissions: false),
  );
  shouldRequest = true;
} else {
  shouldRequest = stored?.enableDailyTasksNotifications == true || stored?.enableWeeklyTasksNotifications == true;
}
// same as the current `!(shouldRequest && granted) && shouldRequest`
final shouldRequestPermission = shouldRequest && !isGranted;
```

The controller receives `NotificationRepository` instead of the plugin and the DataSource. The "Prepare notification settings controller" step in `initialize_dependencies.dart` builds `NotificationRepositoryImpl(NotificationSettingsDatasourceImpl(...), NotificationPlatformDatasourceImpl(dependencies.flutterLocalNotificationsPlugin))`. Plugin initialization and channel registration stay in the "Prepare local notifications service" step.

Widgets and the public methods of the controller do not change.

## Tests

- `NotificationSettingsController` with a `mocktail` mock of `NotificationRepository`: the permission rule (initial request clears the flag once; enabled notifications request permission; a granted permission is never requested), permission request, showing a notification on the given channel, settings update, repository failures.
- `NotificationSettingsDatasource` over `SharedPreferences.setMockInitialValues`: round trip of all fields, `null` when nothing is stored.
- `NotificationRepository` and `NotificationPlatformDatasource` are not unit tested: the first only delegates, the second is a thin wrapper over the platform plugin and belongs to integration tests.

Existing behaviour is covered by the controller tests before the old code is removed; the refactoring does not change their expectations.

## Out of scope

Found during the analysis; each is a behaviour change and gets its own fix that starts with a reproducing test:

1. Stored notification settings are never loaded: the controller starts from `NotificationSettings.defaultSettings` and nothing calls `getNotificationSettings`, so the settings screen shows the defaults after every restart.
2. On a fresh install nothing is stored, so `requestInitialPermissions` reads as `null` and the first-launch permission request never happens. It only works after the user changes a notification setting, because `updateNotificationSettings` stores `requestInitialPermissions: true` copied from the defaults. Related roadmap item: "Ask for notification permissions on app first launch".
3. `showNotification` runs through the droppable handler, so a notification shown while another controller operation is in progress is silently dropped.
4. `DailyTasksResetService` and `WeeklyTasksResetService` call their DataSources directly; they need a separate plan.
