import 'dart:async';
import 'dart:ui' show Locale;

import 'package:control/control.dart';
import 'package:daily_tasks/src/common/controller/state_base.dart';
import 'package:daily_tasks/src/feature/notification/data/notification_repository.dart';
import 'package:daily_tasks/src/feature/notification/enum/notification_channel.dart';
import 'package:daily_tasks/src/feature/notification/enum/notification_target.dart';
import 'package:daily_tasks/src/feature/notification/enum/reminder_start.dart';
import 'package:daily_tasks/src/feature/notification/enum/scheduled_notification.dart';
import 'package:daily_tasks/src/feature/notification/enum/task_cycle.dart';
import 'package:daily_tasks/src/feature/notification/enum/task_reminder_kind.dart';
import 'package:daily_tasks/src/feature/notification/model/notification_settings.dart';
import 'package:daily_tasks/src/feature/notification/model/notification_time.dart';
import 'package:daily_tasks/src/feature/notification/model/task_reminder.dart';
import 'package:flutter/foundation.dart';
import 'package:localization/localization.dart' show Localization, lookupLocalization;

part 'notification_settings_state.dart';

/// {@template notification_settings_controller}
/// Controller for managing notification settings.
/// {@endtemplate}
final class NotificationSettingsController extends StateController<NotificationSettingsState>
    with SequentialControllerHandler {
  /// {@macro notification_settings_controller}
  NotificationSettingsController({
    required NotificationRepository notificationRepository,
    DateTime Function() now = DateTime.now,
    super.initialState = const NotificationSettingsState.idle(
      notificationSettings: NotificationSettings.defaultSettings,
      isPermissionGranted: false,
      message: 'Initializing notification permissions',
    ),
  }) : _notificationRepository = notificationRepository,
       _now = now;

  /// Day of the reminder about incomplete weekly tasks: the last day of the weekly cycle.
  static const weeklyReminderWeekday = DateTime.sunday;

  final NotificationRepository _notificationRepository;
  final DateTime Function() _now;

  /// The last reported reminder start per cycle; a cycle that was not reported yet counts as incomplete.
  final Map<TaskCycle, ReminderStart> _reminderStarts = {};

  /// The last reported reminders about custom tasks; `null` until they are reported, so the queued ones are kept.
  List<TaskReminder>? _taskReminders;

  /// Whether the stored settings were loaded; nothing is scheduled for reported progress before that.
  bool _areSettingsLoaded = false;

  /// Texts of the scheduled notifications: Russian, the fallback language, until the language of the application is
  /// reported with [updateLocale].
  Localization _texts = lookupLocalization(const Locale('ru'));

  StreamSubscription<NotificationTarget>? _tapSubscription;

  /// Open the tasks of the notification whose tap launched the application, then of every tap on a notification
  /// while the application runs (see [NotificationSettingsState.openTarget]).
  /// Only the first call has an effect.
  void listenToTaps() => handle(
    () async {
      if (_tapSubscription != null) return;
      _tapSubscription = _notificationRepository.taps.listen(
        (target) => handle(() async => _openTarget(target)),
      );
      final target = await _notificationRepository.getLaunchTarget();
      if (target != null) _openTarget(target);
    },
    error: (error, _) async => setState(
      NotificationSettingsState.idle(
        notificationSettings: state.notificationSettings,
        isPermissionGranted: state.isPermissionGranted,
        error: kDebugMode ? 'Failed to read the launch notification: $error' : 'Failed to read the launch notification',
        message: 'Failed to read the launch notification',
      ),
    ),
  );

  void _openTarget(NotificationTarget target) => setState(
    NotificationSettingsState.idle(
      notificationSettings: state.notificationSettings,
      isPermissionGranted: state.isPermissionGranted,
      openTarget: target,
      message: 'Opening ${target.name} tasks',
    ),
  );

  @override
  void dispose() {
    _tapSubscription?.cancel().ignore();
    super.dispose();
  }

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
        shouldRequest =
            stored?.enableDailyTasksNotifications == true ||
            stored?.enableWeeklyTasksNotifications == true ||
            stored?.enableDailyReminder == true ||
            stored?.enableWeeklyReminder == true ||
            stored?.enableCustomTaskReminders == true;
      }
      // Stored values replace the current ones; values that are not stored keep the current ones.
      final notificationSettings = state.notificationSettings.copyWith(
        enableDailyTasksNotifications: stored?.enableDailyTasksNotifications,
        enableWeeklyTasksNotifications: stored?.enableWeeklyTasksNotifications,
        enableDailyReminder: stored?.enableDailyReminder,
        enableWeeklyReminder: stored?.enableWeeklyReminder,
        enableCustomTaskReminders: stored?.enableCustomTaskReminders,
        dayStartTime: stored?.dayStartTime,
        weekStartTime: stored?.weekStartTime,
        dailyReminderTimes: stored?.dailyReminderTimes,
        weeklyReminderTimes: stored?.weeklyReminderTimes,
        requestInitialPermissions: requestInitialPermissions,
      );
      _areSettingsLoaded = true;
      if (!_notificationRepository.isAvailable) {
        // Nothing can be shown or scheduled, so the permission is not asked for.
        setState(
          NotificationSettingsState.idle(
            notificationSettings: notificationSettings,
            isPermissionGranted: false,
            message: 'Notifications are not available on this device',
          ),
        );
        return;
      }
      setState(
        NotificationSettingsState.idle(
          notificationSettings: notificationSettings,
          isPermissionGranted: isGranted,
          // A granted permission is never requested again.
          shouldRequestPermission: shouldRequest && !isGranted,
          message: 'Notification permissions checked',
        ),
      );
      if (_notificationRepository.requiresFirstNotification && stored?.isFirstNotificationShown != true) {
        await _showFirstNotification();
      }
      // Runs on every application start: Windows needs its occurrences scheduled again.
      await _syncSchedules(notificationSettings);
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

  /// Show the notification the platform needs before scheduled ones, once per install. A failure is not remembered,
  /// so the next application start tries again.
  Future<void> _showFirstNotification() async {
    await _notificationRepository.showNotification(
      title: _texts.notificationFirstTitle,
      body: _texts.notificationFirstBody,
      channel: NotificationChannel.general,
    );
    await _notificationRepository.setNotificationSettings(const NotificationSettings(isFirstNotificationShown: true));
  }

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

  /// Store the given values; values that are not given stay unchanged.
  /// The values are merged into the settings current when the operation runs, so queued updates do not overwrite
  /// each other.
  /// Turning a notification on checks the permission again and asks for it when it is not granted.
  void updateNotificationSettings({
    bool? enableDailyTasksNotifications,
    bool? enableWeeklyTasksNotifications,
    bool? enableDailyReminder,
    bool? enableWeeklyReminder,
    bool? enableCustomTaskReminders,
    NotificationTime? dayStartTime,
    NotificationTime? weekStartTime,
  }) => _update(
    (_) => NotificationSettings(
      enableDailyTasksNotifications: enableDailyTasksNotifications,
      enableWeeklyTasksNotifications: enableWeeklyTasksNotifications,
      enableDailyReminder: enableDailyReminder,
      enableWeeklyReminder: enableWeeklyReminder,
      enableCustomTaskReminders: enableCustomTaskReminders,
      dayStartTime: dayStartTime,
      weekStartTime: weekStartTime,
    ),
  );

  /// Change the reminder times of [cycle]: [remove] one, [add] one, or both to move one.
  /// The times stay in ascending order without duplicates. A change that would leave no time, or more times than the
  /// cycle has reminders, does nothing: the reminder is turned off with its switch.
  void updateReminderTimes(TaskCycle cycle, {NotificationTime? remove, NotificationTime? add}) => _update((current) {
    final times = {...current.reminderTimesOf(cycle)}..remove(remove);
    if (add != null) times.add(add);
    if (times.isEmpty || times.length > ScheduledNotification.remindersOf(cycle).length) {
      return const NotificationSettings();
    }
    final sorted = times.toList()..sort((a, b) => a.minutesOfDay.compareTo(b.minutesOfDay));
    return switch (cycle) {
      TaskCycle.daily => NotificationSettings(dailyReminderTimes: sorted),
      TaskCycle.weekly => NotificationSettings(weeklyReminderTimes: sorted),
    };
  });

  /// Store the non-null fields of the settings [changesOf] returns for the current settings.
  void _update(NotificationSettings Function(NotificationSettings current) changesOf) => handle(
    () async {
      final previous = state.notificationSettings;
      setState(
        NotificationSettingsState.processing(
          notificationSettings: previous,
          isPermissionGranted: state.isPermissionGranted,
          message: 'Updating settings',
        ),
      );
      final changes = changesOf(previous);
      // The DataSource writes only non-null fields.
      await _notificationRepository.setNotificationSettings(changes);
      final notificationSettings = previous.copyWith(
        enableDailyTasksNotifications: changes.enableDailyTasksNotifications,
        enableWeeklyTasksNotifications: changes.enableWeeklyTasksNotifications,
        enableDailyReminder: changes.enableDailyReminder,
        enableWeeklyReminder: changes.enableWeeklyReminder,
        enableCustomTaskReminders: changes.enableCustomTaskReminders,
        dayStartTime: changes.dayStartTime,
        weekStartTime: changes.weekStartTime,
        dailyReminderTimes: changes.dailyReminderTimes,
        weeklyReminderTimes: changes.weeklyReminderTimes,
      );
      final turnedOn =
          (changes.enableDailyTasksNotifications == true && previous.enableDailyTasksNotifications != true) ||
          (changes.enableWeeklyTasksNotifications == true && previous.enableWeeklyTasksNotifications != true) ||
          (changes.enableDailyReminder == true && previous.enableDailyReminder != true) ||
          (changes.enableWeeklyReminder == true && previous.enableWeeklyReminder != true) ||
          (changes.enableCustomTaskReminders == true && previous.enableCustomTaskReminders != true);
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
      await _syncSchedules(notificationSettings);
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

  /// Use the texts of [locale], the language the application shows, for the scheduled notifications.
  /// Notifications that are already scheduled are scheduled again with the new texts; a language reported before the
  /// stored settings are loaded is only remembered, because loading them schedules the notifications.
  void updateLocale(Locale locale) => handle(
    () async {
      final texts = lookupLocalization(locale);
      if (texts.localeName == _texts.localeName) return;
      _texts = texts;
      if (!_areSettingsLoaded) return;
      setState(
        NotificationSettingsState.processing(
          notificationSettings: state.notificationSettings,
          isPermissionGranted: state.isPermissionGranted,
          message: 'Changing the language of notifications',
        ),
      );
      await _syncSchedules(state.notificationSettings);
      setState(
        NotificationSettingsState.idle(
          notificationSettings: state.notificationSettings,
          isPermissionGranted: state.isPermissionGranted,
          message: 'Notification language changed',
        ),
      );
    },
    error: (error, _) async => setState(
      NotificationSettingsState.idle(
        notificationSettings: state.notificationSettings,
        isPermissionGranted: state.isPermissionGranted,
        error: kDebugMode
            ? 'Failed to change the language of notifications: $error'
            : 'Failed to change the language of notifications',
        message: 'Failed to change the language of notifications',
      ),
    ),
  );

  /// Report the completion state of [cycle]: [completed] of [total] tasks.
  /// The reminder of the cycle is rescheduled only when the reminder start changes (see [ReminderStart]).
  /// Progress reported before the stored settings are loaded is only remembered: loading them schedules the reminders.
  void updateCycleProgress(TaskCycle cycle, {required int total, required int completed}) => handle(
    () async {
      final start = switch (total) {
        0 => ReminderStart.none,
        _ when completed >= total => ReminderStart.nextCycle,
        _ => ReminderStart.currentCycle,
      };
      if (_reminderStarts[cycle] == start) return;
      if (!_areSettingsLoaded) {
        _reminderStarts[cycle] = start;
        return;
      }
      setState(
        NotificationSettingsState.processing(
          notificationSettings: state.notificationSettings,
          isPermissionGranted: state.isPermissionGranted,
          message: 'Rescheduling reminder',
        ),
      );
      await _syncReminder(cycle, state.notificationSettings, start);
      // Stored only after scheduling succeeded, so a failed attempt is repeated on the next report.
      _reminderStarts[cycle] = start;
      setState(
        NotificationSettingsState.idle(
          notificationSettings: state.notificationSettings,
          isPermissionGranted: state.isPermissionGranted,
          message: 'Reminder rescheduled',
        ),
      );
    },
    error: (error, _) async => setState(
      NotificationSettingsState.idle(
        notificationSettings: state.notificationSettings,
        isPermissionGranted: state.isPermissionGranted,
        error: kDebugMode ? 'Failed to reschedule reminder: $error' : 'Failed to reschedule reminder',
        message: 'Failed to reschedule reminder',
      ),
    ),
  );

  /// Report the [reminders] about custom tasks; they replace the ones reported before.
  /// Reminders reported before the stored settings are loaded are only remembered: loading them schedules the reminders.
  void updateTaskReminders(List<TaskReminder> reminders) => handle(
    () async {
      if (listEquals(_taskReminders, reminders)) return;
      if (!_areSettingsLoaded) {
        _taskReminders = reminders;
        return;
      }
      setState(
        NotificationSettingsState.processing(
          notificationSettings: state.notificationSettings,
          isPermissionGranted: state.isPermissionGranted,
          message: 'Rescheduling custom task reminders',
        ),
      );
      await _syncTaskReminders(state.notificationSettings, reminders);
      // Stored only after scheduling succeeded, so a failed attempt is repeated on the next report.
      _taskReminders = reminders;
      setState(
        NotificationSettingsState.idle(
          notificationSettings: state.notificationSettings,
          isPermissionGranted: state.isPermissionGranted,
          message: 'Custom task reminders rescheduled',
        ),
      );
    },
    error: (error, _) async => setState(
      NotificationSettingsState.idle(
        notificationSettings: state.notificationSettings,
        isPermissionGranted: state.isPermissionGranted,
        error: kDebugMode
            ? 'Failed to reschedule custom task reminders: $error'
            : 'Failed to reschedule custom task reminders',
        message: 'Failed to reschedule custom task reminders',
      ),
    ),
  );

  /// Schedule [reminders] about custom tasks, or cancel all of them when they are turned off.
  Future<void> _syncTaskReminders(NotificationSettings settings, List<TaskReminder> reminders) {
    final dayStart = settings.dayStartTime ?? NotificationSettings.defaultDayStartTime;
    return _notificationRepository.scheduleTaskNotifications([
      if (settings.enableCustomTaskReminders ?? true)
        for (final reminder in reminders)
          switch (reminder.kind) {
            TaskReminderKind.task => (
              at: reminder.at,
              title: reminder.title,
              body: reminder.description ?? _texts.notificationTaskBody,
            ),
            TaskReminderKind.categoryEnd => (
              at: DateTime(reminder.at.year, reminder.at.month, reminder.at.day, dayStart.hour, dayStart.minute),
              title: reminder.title,
              body: _texts.notificationCategoryEndBody,
            ),
          },
    ]);
  }

  /// Schedule the reminders of [cycle], one for each reminder time, from the cycle given by [start].
  /// Reminders without a time are cancelled, and all of them when they are turned off or the cycle has no tasks.
  Future<void> _syncReminder(TaskCycle cycle, NotificationSettings settings, ReminderStart start) async {
    final isEnabled = switch (cycle) {
      TaskCycle.daily => settings.enableDailyReminder ?? true,
      TaskCycle.weekly => settings.enableWeeklyReminder ?? true,
    };
    final times = isEnabled && start != ReminderStart.none
        ? settings.reminderTimesOf(cycle)
        : const <NotificationTime>[];
    for (final (index, reminder) in ScheduledNotification.remindersOf(cycle).indexed) {
      if (index < times.length) {
        await _scheduleReminder(reminder, times[index], start);
      } else {
        await _notificationRepository.cancelScheduled(reminder);
      }
    }
  }

  Future<void> _scheduleReminder(ScheduledNotification reminder, NotificationTime time, ReminderStart start) async {
    final now = _now();
    switch (reminder.cycle) {
      case TaskCycle.daily:
        await _notificationRepository.scheduleDaily(
          reminder,
          title: _texts.notificationDailyReminderTitle,
          body: _texts.notificationDailyReminderBody,
          hour: time.hour,
          minute: time.minute,
          // Tomorrow 00:00: the start of the next daily cycle.
          notBefore: start == ReminderStart.nextCycle ? DateTime(now.year, now.month, now.day + 1) : null,
        );
      case TaskCycle.weekly:
        await _notificationRepository.scheduleWeekly(
          reminder,
          title: _texts.notificationWeeklyReminderTitle,
          body: _texts.notificationWeeklyReminderBody,
          weekday: weeklyReminderWeekday,
          hour: time.hour,
          minute: time.minute,
          // Next Monday 00:00: the start of the next weekly cycle.
          notBefore: start == ReminderStart.nextCycle
              ? DateTime(now.year, now.month, now.day - (now.weekday - DateTime.monday) + DateTime.daysPerWeek)
              : null,
        );
    }
  }

  /// Schedule the start of day and start of week notifications and the reminders that are enabled
  /// and cancel the others.
  /// Scheduling does not depend on the permission: without it the system does not show the notification,
  /// and the schedule starts working once the permission is granted.
  Future<void> _syncSchedules(NotificationSettings settings) async {
    // Settings that are not stored count as enabled, as in the settings screen.
    if (settings.enableDailyTasksNotifications ?? true) {
      final time = settings.dayStartTime ?? NotificationSettings.defaultDayStartTime;
      await _notificationRepository.scheduleDaily(
        ScheduledNotification.dayStart,
        title: _texts.notificationDayStartTitle,
        body: _texts.notificationDayStartBody,
        hour: time.hour,
        minute: time.minute,
      );
    } else {
      await _notificationRepository.cancelScheduled(ScheduledNotification.dayStart);
    }
    if (settings.enableWeeklyTasksNotifications ?? true) {
      final time = settings.weekStartTime ?? NotificationSettings.defaultWeekStartTime;
      await _notificationRepository.scheduleWeekly(
        ScheduledNotification.weekStart,
        title: _texts.notificationWeekStartTitle,
        body: _texts.notificationWeekStartBody,
        weekday: DateTime.monday,
        hour: time.hour,
        minute: time.minute,
      );
    } else {
      await _notificationRepository.cancelScheduled(ScheduledNotification.weekStart);
    }
    for (final cycle in TaskCycle.values) {
      await _syncReminder(cycle, settings, _reminderStarts[cycle] ?? ReminderStart.currentCycle);
    }
    if (_taskReminders case final reminders?) await _syncTaskReminders(settings, reminders);
  }
}
