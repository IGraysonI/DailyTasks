import 'package:daily_tasks/src/common/util/persisted_entry.dart';
import 'package:daily_tasks/src/feature/notification/model/notification_settings.dart';
import 'package:daily_tasks/src/feature/notification/model/notification_time.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// {@template notification_settings_datasource}
/// [NotificationSettingsDatasource] sets and gets notification settings.
/// {@endtemplate}
abstract interface class NotificationSettingsDatasource {
  /// Set notification settings
  Future<void> setNotificationSettings(NotificationSettings notificationSettings);

  /// Load [NotificationSettings] from the source of truth.
  Future<NotificationSettings?> getNotificationSettings();
}

/// {@macro notification_settings_datasource}
final class NotificationSettingsDatasourceImpl implements NotificationSettingsDatasource {
  /// {@macro notification_settings_datasource}
  NotificationSettingsDatasourceImpl(this.sharedPreferences);

  /// The instance of [SharedPreferences] used to read and write values.
  final SharedPreferences sharedPreferences;

  late final _notificationSettings = NotificationSettingsPersistedEntry(
    sharedPreferences: sharedPreferences,
    key: 'notification_settings',
  );

  @override
  Future<NotificationSettings?> getNotificationSettings() => _notificationSettings.read();

  @override
  Future<void> setNotificationSettings(NotificationSettings notificationSettings) =>
      _notificationSettings.set(notificationSettings);
}

/// Persisted entry for [NotificationSettings]
class NotificationSettingsPersistedEntry extends SharedPreferencesEntry<NotificationSettings> {
  /// Create [NotificationSettingsPersistedEntry]
  NotificationSettingsPersistedEntry({
    required super.sharedPreferences,
    required super.key,
  });

  late final _enableDailyTasksNotifications = BoolPreferencesEntry(
    sharedPreferences: sharedPreferences,
    key: '$key.enableDailyTasksNotifications',
  );

  late final _enableWeeklyTasksNotifications = BoolPreferencesEntry(
    sharedPreferences: sharedPreferences,
    key: '$key.enableWeeklyTasksNotifications',
  );

  late final _enableDailyReminder = BoolPreferencesEntry(
    sharedPreferences: sharedPreferences,
    key: '$key.enableDailyReminder',
  );

  late final _enableWeeklyReminder = BoolPreferencesEntry(
    sharedPreferences: sharedPreferences,
    key: '$key.enableWeeklyReminder',
  );

  // Times are stored as minutes since midnight.
  late final _dayStartTime = IntPreferencesEntry(
    sharedPreferences: sharedPreferences,
    key: '$key.dayStartTime',
  );

  late final _weekStartTime = IntPreferencesEntry(
    sharedPreferences: sharedPreferences,
    key: '$key.weekStartTime',
  );

  late final _dailyReminderTime = IntPreferencesEntry(
    sharedPreferences: sharedPreferences,
    key: '$key.dailyReminderTime',
  );

  late final _weeklyReminderTime = IntPreferencesEntry(
    sharedPreferences: sharedPreferences,
    key: '$key.weeklyReminderTime',
  );

  late final _requestInitialPermissions = BoolPreferencesEntry(
    sharedPreferences: sharedPreferences,
    key: '$key.requestInitialPermissions',
  );

  late final _isFirstNotificationShown = BoolPreferencesEntry(
    sharedPreferences: sharedPreferences,
    key: '$key.isFirstNotificationShown',
  );

  @override
  Future<NotificationSettings?> read() async {
    final enableDailyTasksNotifications = await _enableDailyTasksNotifications.read();
    final enableWeeklyTasksNotifications = await _enableWeeklyTasksNotifications.read();
    final enableDailyReminder = await _enableDailyReminder.read();
    final enableWeeklyReminder = await _enableWeeklyReminder.read();
    final dayStartTime = NotificationTime.fromMinutesOfDay(await _dayStartTime.read());
    final weekStartTime = NotificationTime.fromMinutesOfDay(await _weekStartTime.read());
    final dailyReminderTime = NotificationTime.fromMinutesOfDay(await _dailyReminderTime.read());
    final weeklyReminderTime = NotificationTime.fromMinutesOfDay(await _weeklyReminderTime.read());
    final requestInitialPermissions = await _requestInitialPermissions.read();
    final isFirstNotificationShown = await _isFirstNotificationShown.read();
    if (enableDailyTasksNotifications == null &&
        enableWeeklyTasksNotifications == null &&
        enableDailyReminder == null &&
        enableWeeklyReminder == null &&
        dayStartTime == null &&
        weekStartTime == null &&
        dailyReminderTime == null &&
        weeklyReminderTime == null &&
        requestInitialPermissions == null &&
        isFirstNotificationShown == null) {
      return null;
    }
    return NotificationSettings(
      enableDailyTasksNotifications: enableDailyTasksNotifications,
      enableWeeklyTasksNotifications: enableWeeklyTasksNotifications,
      enableDailyReminder: enableDailyReminder,
      enableWeeklyReminder: enableWeeklyReminder,
      dayStartTime: dayStartTime,
      weekStartTime: weekStartTime,
      dailyReminderTime: dailyReminderTime,
      weeklyReminderTime: weeklyReminderTime,
      requestInitialPermissions: requestInitialPermissions,
      isFirstNotificationShown: isFirstNotificationShown,
    );
  }

  @override
  Future<void> remove() async => await [
    _enableDailyTasksNotifications.remove(),
    _enableWeeklyTasksNotifications.remove(),
    _enableDailyReminder.remove(),
    _enableWeeklyReminder.remove(),
    _dayStartTime.remove(),
    _weekStartTime.remove(),
    _dailyReminderTime.remove(),
    _weeklyReminderTime.remove(),
    _requestInitialPermissions.remove(),
    _isFirstNotificationShown.remove(),
  ].wait;

  @override
  Future<void> set(NotificationSettings value) async {
    if (value.enableDailyTasksNotifications != null) {
      await _enableDailyTasksNotifications.set(value.enableDailyTasksNotifications!);
    }
    if (value.enableWeeklyTasksNotifications != null) {
      await _enableWeeklyTasksNotifications.set(value.enableWeeklyTasksNotifications!);
    }
    if (value.enableDailyReminder != null) {
      await _enableDailyReminder.set(value.enableDailyReminder!);
    }
    if (value.enableWeeklyReminder != null) {
      await _enableWeeklyReminder.set(value.enableWeeklyReminder!);
    }
    if (value.dayStartTime != null) {
      await _dayStartTime.set(value.dayStartTime!.minutesOfDay);
    }
    if (value.weekStartTime != null) {
      await _weekStartTime.set(value.weekStartTime!.minutesOfDay);
    }
    if (value.dailyReminderTime != null) {
      await _dailyReminderTime.set(value.dailyReminderTime!.minutesOfDay);
    }
    if (value.weeklyReminderTime != null) {
      await _weeklyReminderTime.set(value.weeklyReminderTime!.minutesOfDay);
    }
    if (value.requestInitialPermissions != null) {
      await _requestInitialPermissions.set(value.requestInitialPermissions!);
    }
    if (value.isFirstNotificationShown != null) {
      await _isFirstNotificationShown.set(value.isFirstNotificationShown!);
    }
  }
}
