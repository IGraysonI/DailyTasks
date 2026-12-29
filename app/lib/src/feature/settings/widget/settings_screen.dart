import 'package:daily_tasks/src/constants/pubspec.yaml.g.dart';
import 'package:daily_tasks/src/feature/notification/enum/scheduled_notification.dart';
import 'package:daily_tasks/src/feature/notification/enum/task_cycle.dart';
import 'package:daily_tasks/src/feature/notification/model/notification_settings.dart';
import 'package:daily_tasks/src/feature/notification/model/notification_time.dart';
import 'package:daily_tasks/src/feature/notification/widget/notifications_scope.dart';
import 'package:daily_tasks/src/feature/settings/widget/application_settings_scope.dart';
import 'package:daily_tasks/src/feature/settings/widget/reminder_times_tile.dart';
import 'package:localization/localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart';

/// {@template settings_screen}
/// SettingsScreen widget.
/// {@endtemplate}
class SettingsScreen extends StatefulWidget {
  /// {@macro settings_screen}
  const SettingsScreen({
    super.key, // ignore: unused_element
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

/// State for widget SettingsScreen.
class _SettingsScreenState extends State<SettingsScreen> {
  /* #region Lifecycle */
  @override
  void initState() {
    super.initState();
    // Initial state initialization
  }

  @override
  void didUpdateWidget(covariant SettingsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Widget configuration changed
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The configuration of InheritedWidgets has changed
    // Also called after initState but before build
  }

  @override
  void dispose() {
    // Permanent removal of a tree stent
    super.dispose();
  }
  /* #endregion */

  @override
  Widget build(BuildContext context) => Scaffold(
    body: CustomScrollView(
      slivers: [
        // --- App bar --- //
        SliverAppBar(
          title: Text(Localization.of(context).settingsTitle),
          pinned: true,
          floating: true,
          snap: true,
        ),

        // --- Theme --- //
        GroupSeparator(title: Localization.of(context).settingsThemeGroup),
        const _ThemeModeSelector(),

        // --- Locale --- //
        GroupSeparator(title: Localization.of(context).settingsLanguageGroup),
        const _LocaleSelector(),

        // --- Notifications --- //
        GroupSeparator(title: Localization.of(context).settingsNotificationsGroup),
        const _NotificationSettings(),

        // --- Tasks reset --- //
        GroupSeparator(title: Localization.of(context).settingsResetGroup),
        const _DailyTasksResetToggle(),
        const _WeeklyTasksResetToggle(),

        // --- About --- //
        GroupSeparator(title: Localization.of(context).settingsAboutGroup),
        const _LicensesTile(),
      ],
    ),
  );
}

/// Opens the licenses of the bundled libraries and fonts.
class _LicensesTile extends StatelessWidget {
  const _LicensesTile();

  @override
  Widget build(BuildContext context) => SliverPadding(
    padding: ScaffoldPadding.of(context),
    sliver: SliverToBoxAdapter(
      child: ListTile(
        title: Text(Localization.of(context).settingsLicenses),
        subtitle: Text(Localization.of(context).settingsLicensesDescription),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => showLicensePage(
          context: context,
          applicationName: Localization.of(context).title,
          applicationVersion: Pubspec.version.representation,
        ),
      ),
    ),
  );
}

class _ThemeModeSelector extends StatelessWidget {
  const _ThemeModeSelector();

  @override
  Widget build(BuildContext context) {
    final applicationSettings = ApplicationSettingsScope.settingsOf(context);
    final applicationSettingsController = ApplicationSettingsScope.controllerOf(context);
    return SliverPadding(
      padding: ScaffoldPadding.of(context),
      sliver: SliverToBoxAdapter(
        child: ListTile(
          title: Text(Localization.of(context).settingsThemeMode),
          subtitle: Text(
            Localization.of(context).settingsThemeModeCurrent(switch (Theme.of(context).brightness) {
              Brightness.light => Localization.of(context).settingsThemeModeLight,
              Brightness.dark => Localization.of(context).settingsThemeModeDark,
            }),
          ),
          trailing: DropdownButtonHideUnderline(
            child: DropdownButton<ThemeMode>(
              value: ApplicationSettingsScope.settingsOf(context).applicationTheme!.themeMode,
              focusColor: Theme.of(context).colorScheme.surface,
              items: ThemeMode.values
                  .map(
                    (value) => DropdownMenuItem<ThemeMode>(
                      value: value,
                      child: Text(switch (value) {
                        ThemeMode.system => Localization.of(context).settingsThemeModeSystem,
                        ThemeMode.light => Localization.of(context).settingsThemeModeLight,
                        ThemeMode.dark => Localization.of(context).settingsThemeModeDark,
                      }),
                    ),
                  )
                  .toList(),
              onChanged: (value) => applicationSettingsController.updateApplicationSettings(
                applicationTheme: applicationSettings.applicationTheme!.copyWith(themeMode: value),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Language choice: the device language (no stored locale) or one of the supported languages, each named in itself.
class _LocaleSelector extends StatelessWidget {
  const _LocaleSelector();

  @override
  Widget build(BuildContext context) {
    final applicationSettingsController = ApplicationSettingsScope.controllerOf(context);
    // Entries are language codes; `null` is the device language, also for a stored language without a translation.
    final storedLanguage = ApplicationSettingsScope.settingsOf(context).locale?.languageCode;
    final chosenLanguage = Localization.supportedLocales.any((locale) => locale.languageCode == storedLanguage)
        ? storedLanguage
        : null;
    return SliverPadding(
      padding: ScaffoldPadding.of(context),
      sliver: SliverToBoxAdapter(
        child: ListTile(
          title: Text(Localization.of(context).settingsLanguage),
          subtitle: Text(
            Localization.of(context).settingsLanguageDescription,
          ),
          trailing: DropdownButtonHideUnderline(
            child: DropdownButton<String?>(
              value: chosenLanguage,
              focusColor: Theme.of(context).colorScheme.surface,
              items: [
                DropdownMenuItem(child: Text(Localization.of(context).settingsLanguageSystem)),
                for (final locale in Localization.supportedLocales)
                  DropdownMenuItem(
                    value: locale.languageCode,
                    child: Text(lookupLocalization(locale).languageName),
                  ),
              ],
              onChanged: (languageCode) => languageCode == null
                  ? applicationSettingsController.followDeviceLanguage()
                  : applicationSettingsController.updateApplicationSettings(locale: Locale(languageCode)),
            ),
          ),
        ),
      ),
    );
  }
}

class _NotificationSettings extends StatelessWidget {
  const _NotificationSettings();

  @override
  Widget build(BuildContext context) {
    final settings = NotificationsScope.settingsOf(context);
    final controller = NotificationsScope.controllerOf(context);
    return SliverPadding(
      padding: ScaffoldPadding.of(context),
      sliver: SliverList.list(
        children: [
          _NotificationSettingTile(
            title: Localization.of(context).settingsDayStart,
            description: Localization.of(context).settingsDayStartDescription,
            time: settings.dayStartTime ?? NotificationSettings.defaultDayStartTime,
            isEnabled: settings.enableDailyTasksNotifications ?? true,
            onEnabledChanged: (value) => controller.updateNotificationSettings(enableDailyTasksNotifications: value),
            onTimeChanged: (time) => controller.updateNotificationSettings(dayStartTime: time),
          ),
          _NotificationSettingTile(
            title: Localization.of(context).settingsWeekStart,
            description: Localization.of(context).settingsWeekStartDescription,
            time: settings.weekStartTime ?? NotificationSettings.defaultWeekStartTime,
            isEnabled: settings.enableWeeklyTasksNotifications ?? true,
            onEnabledChanged: (value) => controller.updateNotificationSettings(enableWeeklyTasksNotifications: value),
            onTimeChanged: (time) => controller.updateNotificationSettings(weekStartTime: time),
          ),
          ReminderTimesTile(
            title: Localization.of(context).settingsDailyReminder,
            description: Localization.of(context).settingsDailyReminderDescription,
            times: settings.reminderTimesOf(TaskCycle.daily),
            maxTimes: ScheduledNotification.remindersOf(TaskCycle.daily).length,
            isEnabled: settings.enableDailyReminder ?? true,
            onEnabledChanged: (value) => controller.updateNotificationSettings(enableDailyReminder: value),
            onTimesChanged: ({add, remove}) =>
                controller.updateReminderTimes(TaskCycle.daily, remove: remove, add: add),
          ),
          ReminderTimesTile(
            title: Localization.of(context).settingsWeeklyReminder,
            description: Localization.of(context).settingsWeeklyReminderDescription,
            times: settings.reminderTimesOf(TaskCycle.weekly),
            maxTimes: ScheduledNotification.remindersOf(TaskCycle.weekly).length,
            isEnabled: settings.enableWeeklyReminder ?? true,
            onEnabledChanged: (value) => controller.updateNotificationSettings(enableWeeklyReminder: value),
            onTimesChanged: ({add, remove}) =>
                controller.updateReminderTimes(TaskCycle.weekly, remove: remove, add: add),
          ),
          ListTile(
            title: Text(Localization.of(context).settingsCustomReminders),
            subtitle: Text(Localization.of(context).settingsCustomRemindersDescription),
            trailing: Switch(
              value: settings.enableCustomTaskReminders ?? true,
              onChanged: (value) => controller.updateNotificationSettings(enableCustomTaskReminders: value),
            ),
          ),
        ],
      ),
    );
  }
}

/// Switch of one notification; a tap on the tile changes the time while the notification is enabled.
class _NotificationSettingTile extends StatelessWidget {
  const _NotificationSettingTile({
    required this.title,
    required this.description,
    required this.time,
    required this.isEnabled,
    required this.onEnabledChanged,
    required this.onTimeChanged,
  });

  final String title;

  /// Builds the description from the time formatted for the device.
  final String Function(String time) description;
  final NotificationTime time;
  final bool isEnabled;
  final ValueChanged<bool> onEnabledChanged;
  final ValueChanged<NotificationTime> onTimeChanged;

  Future<void> _pickTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: time.hour, minute: time.minute),
    );
    if (picked != null) onTimeChanged(NotificationTime(picked.hour, picked.minute));
  }

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(title),
    subtitle: Text(
      description(TimeOfDay(hour: time.hour, minute: time.minute).format(context)),
    ),
    onTap: isEnabled ? () => _pickTime(context).ignore() : null,
    trailing: Switch(value: isEnabled, onChanged: onEnabledChanged),
  );
}

class _DailyTasksResetToggle extends StatelessWidget {
  const _DailyTasksResetToggle();

  @override
  Widget build(BuildContext context) {
    final applicationSettings = ApplicationSettingsScope.settingsOf(context);
    final applicationSettingsController = ApplicationSettingsScope.controllerOf(context);
    return SliverPadding(
      padding: ScaffoldPadding.of(context),
      sliver: SliverToBoxAdapter(
        child: ListTile(
          title: Text(Localization.of(context).settingsResetDaily),
          subtitle: Text(
            Localization.of(context).settingsResetDailyDescription,
          ),
          trailing: Switch(
            value: applicationSettings.resetDailyTasksOnNewDayStart ?? true,
            onChanged: (value) {
              applicationSettingsController.updateApplicationSettings(resetDailyTasksOnNewDayStart: value);
            },
          ),
        ),
      ),
    );
  }
}

class _WeeklyTasksResetToggle extends StatelessWidget {
  const _WeeklyTasksResetToggle();

  @override
  Widget build(BuildContext context) {
    final applicationSettings = ApplicationSettingsScope.settingsOf(context);
    final applicationSettingsController = ApplicationSettingsScope.controllerOf(context);
    return SliverPadding(
      padding: ScaffoldPadding.of(context),
      sliver: SliverToBoxAdapter(
        child: ListTile(
          title: Text(Localization.of(context).settingsResetWeekly),
          subtitle: Text(
            Localization.of(context).settingsResetWeeklyDescription,
          ),
          trailing: Switch(
            value: applicationSettings.resetWeeklyTasksOnNewWeekStart ?? true,
            onChanged: (value) {
              applicationSettingsController.updateApplicationSettings(resetWeeklyTasksOnNewWeekStart: value);
            },
          ),
        ),
      ),
    );
  }
}
