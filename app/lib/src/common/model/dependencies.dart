import 'package:daily_tasks/src/common/model/app_metadata.dart';
import 'package:daily_tasks/src/feature/daily_task_rewards/controller/daily_task_rewards_controller.dart';
import 'package:daily_tasks/src/feature/daily_tasks/controller/daily_tasks_controller.dart';
import 'package:daily_tasks/src/feature/daily_tasks/service/daily_tasks_reset_service.dart';
import 'package:daily_tasks/src/feature/developer/controller/logs_controller.dart';
import 'package:daily_tasks/src/feature/notification/controller/notification_settings_controller.dart';
import 'package:daily_tasks/src/feature/settings/controller/application_settings_controller.dart';
import 'package:daily_tasks/src/feature/weekly_task_rewards/controller/weekly_task_rewards_controller.dart';
import 'package:daily_tasks/src/feature/weekly_tasks/controller/weekly_tasks_controller.dart';
import 'package:daily_tasks/src/feature/weekly_tasks/service/weekly_tasks_reset_service.dart';
import 'package:database/database.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// {@template dependencies}
/// Application dependencies.
/// {@endtemplate}
class Dependencies {
  /// {@macro dependencies}
  Dependencies();

  /// The state from the closest instance of this class.
  ///
  /// {@macro dependencies}
  factory Dependencies.of(BuildContext context) => InheritedDependencies.of(context);

  /// Injest dependencies to the widget tree.
  Widget inject({required Widget child, Key? key}) => InheritedDependencies(dependencies: this, key: key, child: child);

  /// App metadata
  late final AppMetadata appMetadata;

  /// Shared preferences
  late final SharedPreferences sharedPreferences;

  /// Sql database
  late final SqlDatabase database;

  /// Logs Controller
  late final LogsController logsController;

  /// Application Settings Controller
  late final ApplicationSettingsController applicationSettingsController;

  /// Daily Tasks Controller
  late final DailyTasksController dailyTasksController;

  /// Daily Tasks Reset Service
  late final DailyTasksResetService dailyTasksResetService;

  /// Daily Task Rewards Controller
  late final DailyTaskRewardsController dailyTaskRewardsController;

  /// Weekly Tasks Controller
  late final WeeklyTasksController weeklyTasksController;

  /// Weekly Task Rewards Controller
  late final WeeklyTaskRewardsController weeklyTaskRewardsController;

  /// Weekly Tasks Reset Service
  late final WeeklyTasksResetService weeklyTasksResetService;

  /// Local Notification Plugin
  late final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin;

  /// Notification Settings Controller
  late final NotificationSettingsController notificationSettingsController;

  @override
  String toString() => 'Dependencies{}';
}

/// Fake Dependencies
@visibleForTesting
class FakeDependencies extends Dependencies {
  FakeDependencies();

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

/// {@template inherited_dependencies}
/// InheritedDependencies widget.
/// {@endtemplate}
class InheritedDependencies extends InheritedWidget {
  /// {@macro inherited_dependencies}
  const InheritedDependencies({required this.dependencies, required super.child, super.key});

  final Dependencies dependencies;

  /// The state from the closest instance of this class
  /// that encloses the given context, if any.
  static Dependencies? maybeOf(BuildContext context) =>
      (context.getElementForInheritedWidgetOfExactType<InheritedDependencies>()?.widget as InheritedDependencies?)
          ?.dependencies;

  static Never _notFoundInheritedWidgetOfExactType() => throw ArgumentError(
    'Out of scope, not found inherited widget '
        'a InheritedDependencies of the exact type',
    'out_of_scope',
  );

  /// The state from the closest instance of this class
  /// that encloses the given context.
  static Dependencies of(BuildContext context) => maybeOf(context) ?? _notFoundInheritedWidgetOfExactType();

  @override
  bool updateShouldNotify(covariant InheritedDependencies oldWidget) => false;
}
