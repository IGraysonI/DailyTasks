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

  late final _enableCustomTaskReminders = BoolPreferencesEntry(
    sharedPreferences: sharedPreferences,
    key: '$key.enableCustomTaskReminders',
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

  // The single reminder times of earlier versions: only read, the lists below replace them.
  late final _dailyReminderTime = IntPreferencesEntry(
    sharedPreferences: sharedPreferences,
    key: '$key.dailyReminderTime',
  );

  late final _weeklyReminderTime = IntPreferencesEntry(
    sharedPreferences: sharedPreferences,
    key: '$key.weeklyReminderTime',
  );

  late final _dailyReminderTimes = StringListPreferencesEntry(
    sharedPreferences: sharedPreferences,
    key: '$key.dailyReminderTimes',
  );

  late final _weeklyReminderTimes = StringListPreferencesEntry(
    sharedPreferences: sharedPreferences,
    key: '$key.weeklyReminderTimes',
  );

  /// The times in [times]; when none are stored, the single time an earlier version stored in [singleTime].
  Future<List<NotificationTime>?> _readTimes(StringListPreferencesEntry times, IntPreferencesEntry singleTime) async {
    final stored = [
      for (final minutes in await times.read() ?? const <String>[])
        ?NotificationTime.fromMinutesOfDay(int.tryParse(minutes)),
    ];
    if (stored.isNotEmpty) return stored;
    final single = NotificationTime.fromMinutesOfDay(await singleTime.read());
    return single == null ? null : [single];
  }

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
    final enableCustomTaskReminders = await _enableCustomTaskReminders.read();
    final dayStartTime = NotificationTime.fromMinutesOfDay(await _dayStartTime.read());
    final weekStartTime = NotificationTime.fromMinutesOfDay(await _weekStartTime.read());
    final dailyReminderTimes = await _readTimes(_dailyReminderTimes, _dailyReminderTime);
    final weeklyReminderTimes = await _readTimes(_weeklyReminderTimes, _weeklyReminderTime);
    final requestInitialPermissions = await _requestInitialPermissions.read();
    final isFirstNotificationShown = await _isFirstNotificationShown.read();
    if (enableDailyTasksNotifications == null &&
        enableWeeklyTasksNotifications == null &&
        enableDailyReminder == null &&
        enableWeeklyReminder == null &&
        enableCustomTaskReminders == null &&
        dayStartTime == null &&
        weekStartTime == null &&
        dailyReminderTimes == null &&
        weeklyReminderTimes == null &&
        requestInitialPermissions == null &&
        isFirstNotificationShown == null) {
      return null;
    }
    return NotificationSettings(
      enableDailyTasksNotifications: enableDailyTasksNotifications,
      enableWeeklyTasksNotifications: enableWeeklyTasksNotifications,
      enableDailyReminder: enableDailyReminder,
      enableWeeklyReminder: enableWeeklyReminder,
      enableCustomTaskReminders: enableCustomTaskReminders,
      dayStartTime: dayStartTime,
      weekStartTime: weekStartTime,
      dailyReminderTimes: dailyReminderTimes,
      weeklyReminderTimes: weeklyReminderTimes,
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
    _enableCustomTaskReminders.remove(),
    _dayStartTime.remove(),
    _weekStartTime.remove(),
    _dailyReminderTime.remove(),
    _weeklyReminderTime.remove(),
    _dailyReminderTimes.remove(),
    _weeklyReminderTimes.remove(),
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
    if (value.enableCustomTaskReminders != null) {
      await _enableCustomTaskReminders.set(value.enableCustomTaskReminders!);
    }
    if (value.dayStartTime != null) {
      await _dayStartTime.set(value.dayStartTime!.minutesOfDay);
    }
    if (value.weekStartTime != null) {
      await _weekStartTime.set(value.weekStartTime!.minutesOfDay);
    }
    if (value.dailyReminderTimes case final times?) {
      await _dailyReminderTimes.set([for (final time in times) '${time.minutesOfDay}']);
    }
    if (value.weeklyReminderTimes case final times?) {
      await _weeklyReminderTimes.set([for (final time in times) '${time.minutesOfDay}']);
    }
    if (value.requestInitialPermissions != null) {
      await _requestInitialPermissions.set(value.requestInitialPermissions!);
    }
    if (value.isFirstNotificationShown != null) {
      await _isFirstNotificationShown.set(value.isFirstNotificationShown!);
    }
  }
}
