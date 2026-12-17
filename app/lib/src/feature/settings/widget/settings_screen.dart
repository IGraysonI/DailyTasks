import 'package:daily_tasks/src/feature/notification/model/notification_settings.dart';
import 'package:daily_tasks/src/feature/notification/model/notification_time.dart';
import 'package:daily_tasks/src/feature/notification/widget/notifications_scope.dart';
import 'package:daily_tasks/src/feature/settings/widget/application_settings_scope.dart';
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
        const SliverAppBar(
          // TODO: Add localization
          // title: Text(Localization.of(context).settings),
          title: Text('Settings'),
          pinned: true,
          floating: true,
          snap: true,
        ),

        // --- Theme --- //
        const GroupSeparator(title: 'Theme'),
        const _ThemeModeSelector(),

        // --- Locale --- //
        const GroupSeparator(title: 'Locale'),
        const _LocaleSelector(),
        SliverPadding(
          padding: ScaffoldPadding.of(context),
          sliver: SliverToBoxAdapter(
            child: ListTile(
              title: Text('Locale test: ${Sheet1Localization.of(context).yes}'),
            ),
          ),
        ),

        // --- Notifications --- //
        const GroupSeparator(title: 'Notifications'),
        const _NotificationSettings(),

        // --- Tasks reset --- //
        const GroupSeparator(title: 'Tasks reset'),
        const _DailyTasksResetToggle(),
        const _WeeklyTasksResetToggle(),
      ],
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
          title: const Text('Theme mode'),
          subtitle: Text(
            // MaterialLocalizations.of(context).licensesPageTitle,
            'Selected theme mode: ${Theme.of(context).brightness.name}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: DropdownButtonHideUnderline(
            child: DropdownButton<ThemeMode>(
              value: ApplicationSettingsScope.settingsOf(context).applicationTheme!.themeMode,
              focusColor: Theme.of(context).colorScheme.surface,
              items: ThemeMode.values
                  .map(
                    (value) => DropdownMenuItem<ThemeMode>(
                      value: value,
                      child: Text(value.name),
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

class _LocaleSelector extends StatefulWidget {
  const _LocaleSelector();

  @override
  State<_LocaleSelector> createState() => _LocaleSelectorState();
}

class _LocaleSelectorState extends State<_LocaleSelector> {
  @override
  Widget build(BuildContext context) {
    final applicationSettingsController = ApplicationSettingsScope.controllerOf(context);
    return SliverPadding(
      padding: ScaffoldPadding.of(context),
      sliver: SliverToBoxAdapter(
        child: ListTile(
          title: const Text('Language'),
          subtitle: const Text(
            'Choose your preferred language for the application.',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: DropdownButtonHideUnderline(
            child: DropdownButton(
              value: Sheet1Localization.of(context).localeName,
              focusColor: Theme.of(context).colorScheme.surface,
              items: Sheet1Localization.supportedLocales
                  .map(
                    (locale) => DropdownMenuItem(
                      value: locale.languageCode,
                      onTap: () => applicationSettingsController.updateApplicationSettings(locale: locale),
                      child: Text(locale.toLanguageTag()),
                    ),
                  )
                  .toList(),
              onChanged: (value) => setState(() {}),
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
            title: 'Daily Notifications',
            description: (time) => 'A notification at $time when a new day starts.',
            time: settings.dayStartTime ?? NotificationSettings.defaultDayStartTime,
            isEnabled: settings.enableDailyTasksNotifications ?? true,
            onEnabledChanged: (value) => controller.updateNotificationSettings(enableDailyTasksNotifications: value),
            onTimeChanged: (time) => controller.updateNotificationSettings(dayStartTime: time),
          ),
          _NotificationSettingTile(
            title: 'Weekly Notifications',
            description: (time) => 'A notification on Monday at $time when a new week starts.',
            time: settings.weekStartTime ?? NotificationSettings.defaultWeekStartTime,
            isEnabled: settings.enableWeeklyTasksNotifications ?? true,
            onEnabledChanged: (value) => controller.updateNotificationSettings(enableWeeklyTasksNotifications: value),
            onTimeChanged: (time) => controller.updateNotificationSettings(weekStartTime: time),
          ),
          _NotificationSettingTile(
            title: 'Daily Reminder',
            description: (time) => 'A reminder at $time while daily tasks are unfinished.',
            time: settings.dailyReminderTime ?? NotificationSettings.defaultDailyReminderTime,
            isEnabled: settings.enableDailyReminder ?? true,
            onEnabledChanged: (value) => controller.updateNotificationSettings(enableDailyReminder: value),
            onTimeChanged: (time) => controller.updateNotificationSettings(dailyReminderTime: time),
          ),
          _NotificationSettingTile(
            title: 'Weekly Reminder',
            description: (time) => 'A reminder on Sunday at $time while weekly tasks are unfinished.',
            time: settings.weeklyReminderTime ?? NotificationSettings.defaultWeeklyReminderTime,
            isEnabled: settings.enableWeeklyReminder ?? true,
            onEnabledChanged: (value) => controller.updateNotificationSettings(enableWeeklyReminder: value),
            onTimeChanged: (time) => controller.updateNotificationSettings(weeklyReminderTime: time),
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
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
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
          title: const Text('Reset Daily Tasks'),
          subtitle: const Text(
            'Reset daily tasks when a new day starts.',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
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
          title: const Text('Reset Weekly Tasks'),
          subtitle: const Text(
            'Reset weekly tasks when a new week starts.',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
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
