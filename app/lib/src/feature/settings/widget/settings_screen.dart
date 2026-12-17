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
        const _DailyNotificationSettings(),
        const _WeeklyNotificationSettings(),
        const _DailyReminderSettings(),
        const _WeeklyReminderSettings(),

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

class _DailyNotificationSettings extends StatelessWidget {
  const _DailyNotificationSettings();

  @override
  Widget build(BuildContext context) {
    final notificationSettings = NotificationsScope.settingsOf(context);
    final notificationSettingsController = NotificationsScope.controllerOf(context);
    return SliverPadding(
      padding: ScaffoldPadding.of(context),
      sliver: SliverToBoxAdapter(
        child: ListTile(
          title: const Text('Daily Notifications'),
          subtitle: const Text(
            'A notification at 09:00 when a new day starts.',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: Switch(
            value: notificationSettings.enableDailyTasksNotifications ?? true,
            onChanged: (value) =>
                notificationSettingsController.updateNotificationSettings(enableDailyTasksNotifications: value),
          ),
        ),
      ),
    );
  }
}

class _WeeklyNotificationSettings extends StatelessWidget {
  const _WeeklyNotificationSettings();

  @override
  Widget build(BuildContext context) {
    final notificationSettings = NotificationsScope.settingsOf(context);
    final notificationSettingsController = NotificationsScope.controllerOf(context);
    return SliverPadding(
      padding: ScaffoldPadding.of(context),
      sliver: SliverToBoxAdapter(
        child: ListTile(
          title: const Text('Weekly Notifications'),
          subtitle: const Text(
            'A notification on Monday at 09:00 when a new week starts.',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: Switch(
            value: notificationSettings.enableWeeklyTasksNotifications ?? true,
            onChanged: (value) =>
                notificationSettingsController.updateNotificationSettings(enableWeeklyTasksNotifications: value),
          ),
        ),
      ),
    );
  }
}

class _DailyReminderSettings extends StatelessWidget {
  const _DailyReminderSettings();

  @override
  Widget build(BuildContext context) {
    final notificationSettings = NotificationsScope.settingsOf(context);
    final notificationSettingsController = NotificationsScope.controllerOf(context);
    return SliverPadding(
      padding: ScaffoldPadding.of(context),
      sliver: SliverToBoxAdapter(
        child: ListTile(
          title: const Text('Daily Reminder'),
          subtitle: const Text(
            'A reminder at 20:00 while daily tasks are unfinished.',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: Switch(
            value: notificationSettings.enableDailyReminder ?? true,
            onChanged: (value) => notificationSettingsController.updateNotificationSettings(enableDailyReminder: value),
          ),
        ),
      ),
    );
  }
}

class _WeeklyReminderSettings extends StatelessWidget {
  const _WeeklyReminderSettings();

  @override
  Widget build(BuildContext context) {
    final notificationSettings = NotificationsScope.settingsOf(context);
    final notificationSettingsController = NotificationsScope.controllerOf(context);
    return SliverPadding(
      padding: ScaffoldPadding.of(context),
      sliver: SliverToBoxAdapter(
        child: ListTile(
          title: const Text('Weekly Reminder'),
          subtitle: const Text(
            'A reminder on Sunday at 18:00 while weekly tasks are unfinished.',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: Switch(
            value: notificationSettings.enableWeeklyReminder ?? true,
            onChanged: (value) =>
                notificationSettingsController.updateNotificationSettings(enableWeeklyReminder: value),
          ),
        ),
      ),
    );
  }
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
