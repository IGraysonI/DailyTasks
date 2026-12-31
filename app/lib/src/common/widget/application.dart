import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:daily_tasks/src/common/router/router_state_mixin.dart';
import 'package:daily_tasks/src/common/widget/window_scope.dart';
import 'package:daily_tasks/src/feature/custom_tasks/widget/custom_tasks_scope.dart';
import 'package:daily_tasks/src/feature/daily_task_rewards/widget/daily_task_rewards_scope.dart';
import 'package:daily_tasks/src/feature/daily_tasks/widget/daily_tasks_scope.dart';
import 'package:daily_tasks/src/feature/notification/widget/notifications_scope.dart';
import 'package:daily_tasks/src/feature/settings/widget/application_settings_scope.dart';
import 'package:daily_tasks/src/feature/weekly_task_rewards/widget/weekly_task_rewards_scope.dart';
import 'package:daily_tasks/src/feature/weekly_tasks/widget/weekly_tasks_scope.dart';
import 'package:flutter_localizations/flutter_localizations.dart' as flutter_localizations;
import 'package:localization/localization.dart' hide GlobalCupertinoLocalizations, GlobalMaterialLocalizations;
import 'package:material_ui/material_ui.dart';
import 'package:octopus/octopus.dart';

/// {@template app}
/// App widget.
/// {@endtemplate}
class Application extends StatefulWidget {
  /// {@macro app}
  const Application({super.key});

  @override
  State<Application> createState() => _ApplicationState();
}

class _ApplicationState extends State<Application> with RouterStateMixin {
  final Key builderKey = GlobalKey(); // Disable recreate widget tree

  @override
  Widget build(BuildContext context) {
    final applicationSettings = ApplicationSettingsScope.settingsOf(context);
    final locale = applicationSettings.locale;
    final theme = applicationSettings.applicationTheme;
    final lightTheme = theme?.buildThemeData(Brightness.light);
    final darkTheme = theme?.buildThemeData(Brightness.dark);
    final themeMode = theme?.themeMode;
    return MaterialApp.router(
      onGenerateTitle: (context) => Localization.of(context).title,
      // debugShowCheckedModeBanner: !Config.environment.isProduction,
      debugShowCheckedModeBanner: false,

      // Router
      routerConfig: router.config,

      // Localizations
      localizationsDelegates: const <LocalizationsDelegate<Object?>>[
        GlobalMaterialLocalizations.delegate,
        // Octopus (OctopusTools, Octopus.showDialog) still uses package:flutter/material, whose MaterialLocalizations
        // is a different class from material_ui's. Remove once octopus migrates to material_ui.
        // ignore: deprecated_member_use
        flutter_localizations.GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        Localization.delegate,
      ],
      supportedLocales: Localization.supportedLocales,
      // locale: SettingsScope.localOf(context),
      locale: locale,

      // Theme
      // theme: SettingsScope.themeOf(context),
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: themeMode,
      // Scopes
      builder: (context, child) => MediaQuery(
        key: builderKey,
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
        child: WindowScope(
          title: Localization.of(context).title,
          child: OctopusTools(
            octopus: router,
            child: NotificationsScope(
              child: DailyTasksScope(
                child: DailyTaskRewardsScope(
                  child: WeeklyTasksScope(
                    child: WeeklyTaskRewardsScope(
                      child: CustomTasksScope(child: child ?? const SizedBox.shrink()),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
