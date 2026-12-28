import 'dart:async';

import 'package:control/control.dart';
import 'package:daily_tasks/src/common/controller/controller_observer.dart';
import 'package:daily_tasks/src/common/model/app_metadata.dart';
import 'package:daily_tasks/src/common/model/dependencies.dart';
import 'package:daily_tasks/src/common/util/screen_util.dart';
import 'package:daily_tasks/src/constants/pubspec.yaml.g.dart';
import 'package:daily_tasks/src/constants/windows_app_id.dart';
import 'package:daily_tasks/src/feature/custom_tasks/controller/custom_tasks_controller.dart';
import 'package:daily_tasks/src/feature/custom_tasks/data/custom_tasks_datasource.dart';
import 'package:daily_tasks/src/feature/custom_tasks/data/custom_tasks_repository.dart';
import 'package:daily_tasks/src/feature/daily_task_rewards/controller/daily_task_rewards_controller.dart';
import 'package:daily_tasks/src/feature/daily_task_rewards/data/daily_task_rewards_datasource.dart';
import 'package:daily_tasks/src/feature/daily_task_rewards/data/daily_task_rewards_repository.dart';
import 'package:daily_tasks/src/feature/daily_tasks/controller/daily_tasks_controller.dart';
import 'package:daily_tasks/src/feature/daily_tasks/data/daily_tasks_datasource.dart';
import 'package:daily_tasks/src/feature/daily_tasks/data/daily_tasks_repository.dart';
import 'package:daily_tasks/src/feature/daily_tasks/service/daily_tasks_reset_service.dart';
import 'package:daily_tasks/src/feature/developer/controller/logs_controller.dart';
import 'package:daily_tasks/src/feature/developer/data/logs_datasource.dart';
import 'package:daily_tasks/src/feature/developer/data/logs_repository.dart';
import 'package:daily_tasks/src/feature/developer/service/logs_collector.dart';
import 'package:daily_tasks/src/feature/initialization/platform/platform_initialization.dart';
import 'package:daily_tasks/src/feature/notification/controller/notification_settings_controller.dart';
import 'package:daily_tasks/src/feature/notification/data/notification_platform_datasource.dart';
import 'package:daily_tasks/src/feature/notification/data/notification_repository.dart';
import 'package:daily_tasks/src/feature/notification/data/notification_settings_datasource.dart';
import 'package:daily_tasks/src/feature/notification/enum/task_cycle.dart';
import 'package:daily_tasks/src/feature/settings/controller/application_settings_controller.dart';
import 'package:daily_tasks/src/feature/settings/data/application_settings_datasource.dart';
import 'package:daily_tasks/src/feature/settings/data/application_settings_repository.dart';
import 'package:daily_tasks/src/feature/settings/model/application_settings.dart';
import 'package:daily_tasks/src/feature/weekly_task_rewards/controller/weekly_task_rewards_controller.dart';
import 'package:daily_tasks/src/feature/weekly_task_rewards/data/weekly_task_rewards_datasource.dart';
import 'package:daily_tasks/src/feature/weekly_task_rewards/data/weekly_task_rewards_repository.dart';
import 'package:daily_tasks/src/feature/weekly_tasks/controller/weekly_tasks_controller.dart';
import 'package:daily_tasks/src/feature/weekly_tasks/data/weekly_tasks_datasource.dart';
import 'package:daily_tasks/src/feature/weekly_tasks/data/weekly_tasks_repository.dart';
import 'package:daily_tasks/src/feature/weekly_tasks/service/weekly_tasks_reset_service.dart';
import 'package:database/database.dart';
import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:l/l.dart';
import 'package:platform_info/platform_info.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import 'package:ui/ui.dart';

typedef _InitializationStep = FutureOr<void> Function(Dependencies dependencies);

/// Initializes the app and returns a [Dependencies] object
/// [openDatabase] opens the application database; tests pass an in-memory one.
/// [windowsAppId] is the notification app id on Windows; tests pass their own.
Future<Dependencies> $initializeDependencies({
  void Function(int progress, String message)? onProgress,
  SqlDatabase Function() openDatabase = SqlDatabase.defaults,
  String windowsAppId = defaultWindowsAppId,
}) async {
  final initializationSteps = _initializationSteps(openDatabase, windowsAppId);
  final dependencies = Dependencies();
  final totalSteps = initializationSteps.length;
  var currentStep = 0;
  for (final step in initializationSteps.entries) {
    try {
      currentStep++;
      final percent = (currentStep * 100 ~/ totalSteps).clamp(0, 100);
      onProgress?.call(percent, step.key);
      l.v6('Initialization | $currentStep/$totalSteps ($percent%) | "${step.key}"');
      await step.value(dependencies);
    } on Object catch (error, stackTrace) {
      l.e('Initialization failed at step "${step.key}": $error', stackTrace);
      Error.throwWithStackTrace('Initialization failed at step "${step.key}": $error', stackTrace);
    }
  }
  return dependencies;
}

Map<String, _InitializationStep> _initializationSteps(SqlDatabase Function() openDatabase, String windowsAppId) =>
    <String, _InitializationStep>{
      'Platform pre-initialization': (_) => $platformInitialization(),
      'Register font license': (_) => registerArkFontLicense(),
      'Creating app metadata': (dependencies) => dependencies.appMetadata = AppMetadata(
        isWeb: platform.js,
        isRelease: platform.buildMode.release,
        appName: Pubspec.name,
        appVersion: Pubspec.version.representation,
        appVersionMajor: Pubspec.version.major,
        appVersionMinor: Pubspec.version.minor,
        appVersionPatch: Pubspec.version.patch,
        appBuildTimestamp: Pubspec.version.build.isNotEmpty
            ? (int.tryParse(Pubspec.version.build.firstOrNull ?? '-1') ?? -1)
            : -1,
        operatingSystem: platform.operatingSystem.name,
        processorsCount: platform.numberOfProcessors,
        appLaunchedTimestamp: DateTime.now(),
        locale: platform.locale,
        deviceVersion: platform.version,
        deviceScreenSize: ScreenUtil.screenSize().representation,
      ),
      'Observer state managment': (_) => Controller.observer = const ControllerObserver(),
      'Initializing analytics': (_) {},
      'Log app open': (_) {},
      'Get remote config': (_) {},
      'Restore settings': (_) {},
      'Initialize shared preferences': (dependencies) async =>
          dependencies.sharedPreferences = await SharedPreferences.getInstance(),
      'Connect to database': (dependencies) async => dependencies.database = openDatabase(),
      'Start logs collection': (dependencies) async {
        final logsRepository = LogsRepositoryImpl(LogsDatasourceImpl(SqlDatabaseSource(dependencies.database)));
        await LogsCollector(logsRepository: logsRepository).start();
        dependencies.logsController = LogsController(logsRepository: logsRepository);
      },
      // 'Migrate app from previous version': (dependencies) => AppMigrator.migrate(dependencies.database),
      'Initialize daily tasks reset service': (dependencies) async =>
          dependencies.dailyTasksResetService = DailyTasksResetService(
            dailyTasksRepository: DailyTasksRepositoryImpl(
              DailyTasksDatasourceImpl(
                SqlDatabaseSource(dependencies.database),
                dependencies.sharedPreferences,
              ),
            ),
          ),
      'Prepare weekly tasks reset service': (dependencies) async =>
          dependencies.weeklyTasksResetService = WeeklyTasksResetService(
            weeklyTasksRepository: WeeklyTasksRepositoryImpl(
              WeeklyTasksDatasourceImpl(
                SqlDatabaseSource(dependencies.database),
                dependencies.sharedPreferences,
              ),
            ),
          ),
      'Prepare application settings controller': (dependencies) async {
        final applicationSettingsRepository = ApplicationSettingsRepositoryImpl(
          ApplicationSettingsDatasourceImpl(dependencies.sharedPreferences),
        );
        ApplicationSettings? applicationSettings;
        applicationSettings = await applicationSettingsRepository.getApplicationSettings();
        if (applicationSettings == null) {
          const defaultApplicationSettings = ApplicationSettings.defaultSettings;
          await applicationSettingsRepository.setApplicationSettings(defaultApplicationSettings);
          applicationSettings = defaultApplicationSettings;
        }
        final initialState = ApplicationSettingsState.idle(applicationSettings: applicationSettings);
        dependencies.applicationSettingsController = ApplicationSettingsController(
          applicationSettingsRepository: applicationSettingsRepository,
          initialState: initialState,
          dailyTasksResetService: dependencies.dailyTasksResetService,
          weeklyTasksResetService: dependencies.weeklyTasksResetService,
        );
        // Tasks are loaded by the later steps and must not be read before the resets have finished.
        await dependencies.applicationSettingsController.fetchServiceStatuses(applicationSettings);
      },
      'Prepare custom tasks controller': (dependencies) => dependencies.customTasksController = CustomTasksController(
        customTasksRepository: CustomTasksRepositoryImpl(
          CustomTasksDatasourceImpl(SqlDatabaseSource(dependencies.database)),
        ),
      ),
      'Prepare daily tasks controller': (dependencies) => dependencies.dailyTasksController = DailyTasksController(
        dailyTasksRepository: DailyTasksRepositoryImpl(
          DailyTasksDatasourceImpl(
            SqlDatabaseSource(dependencies.database),
            dependencies.sharedPreferences,
          ),
        ),
      ),
      'Prepare daily task rewards controller': (dependencies) async {
        dependencies.dailyTaskRewardsController = DailyTaskRewardsController(
          dailyTaskRewardsRepository: DailyTaskRewardsRepositoryImpl(
            DailyTaskRewardsDatasourceImpl(SqlDatabaseSource(dependencies.database)),
          ),
        );
      },
      'Prepare weekly tasks controller': (dependencies) async {
        dependencies.weeklyTasksController = WeeklyTasksController(
          weeklyTasksRepository: WeeklyTasksRepositoryImpl(
            WeeklyTasksDatasourceImpl(
              SqlDatabaseSource(dependencies.database),
              dependencies.sharedPreferences,
            ),
          ),
        );
      },
      'Prepare weekly task rewards controller': (dependencies) async {
        dependencies.weeklyTaskRewardsController = WeeklyTaskRewardsController(
          weeklyTaskRewardsRepository: WeeklyTaskRewardsRepositoryImpl(
            WeeklyTaskRewardsDatasourceImpl(SqlDatabaseSource(dependencies.database)),
          ),
        );
      },
      'Prepare notifications': (dependencies) async {
        // Scheduled notifications are set in local wall clock time.
        tz_data.initializeTimeZones();
        try {
          final timezone = await FlutterTimezone.getLocalTimezone();
          tz.setLocalLocation(tz.getLocation(timezone.identifier));
        } on Object catch (error, stackTrace) {
          // An unknown zone (e.g. "Etc/Unknown" on Windows) keeps UTC: scheduled notifications arrive shifted.
          l.w('Local time zone is not available, scheduled notifications use UTC: $error', stackTrace);
        }
        final platformDatasource = NotificationPlatformDatasourceImpl(
          FlutterLocalNotificationsPlugin(),
          initializationSettings: InitializationSettings(
            android: const AndroidInitializationSettings('ic_notification'),
            windows: WindowsInitializationSettings(
              appName: 'Daily Tasks',
              appUserModelId: windowsAppId,
              guid: Config.windowsGuid,
            ),
          ),
        );
        // A tap that launched the application is read later from the launch details, see `listenToTaps`.
        try {
          await platformDatasource.initialize();
        } on Object catch (error, stackTrace) {
          // Tasks and rewards do not depend on notifications: the application starts without them.
          l.e('Notifications are not available: $error', stackTrace);
        }
        dependencies.notificationSettingsController = NotificationSettingsController(
          notificationRepository: NotificationRepositoryImpl(
            NotificationSettingsDatasourceImpl(dependencies.sharedPreferences),
            platformDatasource,
          ),
        );
      },
      'Connect task lists to resets and reminders': (dependencies) {
        // The task features do not know about notifications: every loaded task list reports its completion state
        // to the notification controller, which decides about the reminders.
        final notificationSettingsController = dependencies.notificationSettingsController;
        final dailyTasksController = dependencies.dailyTasksController;
        final weeklyTasksController = dependencies.weeklyTasksController;
        dailyTasksController.addListener(() {
          final state = dailyTasksController.state;
          if (!state.isIdle) return;
          notificationSettingsController.updateCycleProgress(
            TaskCycle.daily,
            total: state.dailyTasks.length,
            completed: state.dailyTasks.where((task) => task.isCompleted).length,
          );
        });
        weeklyTasksController.addListener(() {
          final state = weeklyTasksController.state;
          if (!state.isIdle) return;
          notificationSettingsController.updateCycleProgress(
            TaskCycle.weekly,
            total: state.weeklyTasks.length,
            completed: state.weeklyTasks.where((task) => task.isCompleted).length,
          );
        });
        // A screen loads its tasks only when its tab is opened; the reminders need both cycles from the start.
        dailyTasksController.fetchDailyTasks();
        weeklyTasksController.fetchWeeklyTasks();
        // A reset changes the tasks in storage; the lists are loaded again, which also reports the new progress.
        final dailyTasksResetService = dependencies.dailyTasksResetService;
        final weeklyTasksResetService = dependencies.weeklyTasksResetService;
        dailyTasksResetService.resets.listen((_) => dailyTasksController.fetchDailyTasks());
        weeklyTasksResetService.resets.listen((_) => weeklyTasksController.fetchWeeklyTasks());
        // A reset timer may be late after the device slept; a due reset happens when the application returns.
        AppLifecycleListener(
          onResume: () {
            dailyTasksResetService.resume().ignore();
            weeklyTasksResetService.resume().ignore();
          },
        );
      },
      'Log app initialized': (_) {},
    };
