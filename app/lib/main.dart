import 'package:daily_tasks/src/common/util/app_zone.dart';
import 'package:daily_tasks/src/common/util/error_util.dart';
import 'package:daily_tasks/src/common/widget/application.dart';
import 'package:daily_tasks/src/common/widget/application_error.dart' deferred as app_error;
import 'package:daily_tasks/src/constants/windows_app_id.dart';
import 'package:daily_tasks/src/feature/initialization/initialization.dart' deferred as initialization;
import 'package:daily_tasks/src/feature/settings/widget/application_settings_scope.dart';
import 'package:database/database.dart' show SqlDatabase;
import 'package:material_ui/material_ui.dart';
import 'package:octopus/octopus.dart';
import 'package:platform_info/platform_info.dart';

void main() => appZone(runDailyTasks);

/// Initializes and runs the app.
/// [openDatabase] opens the application database; integration tests pass an in-memory one.
/// [windowsAppId] is the notification app id on Windows; integration tests pass their own, so the schedule of the
/// installed application is not replaced.
Future<void> runDailyTasks({
  SqlDatabase Function() openDatabase = SqlDatabase.defaults,
  String windowsAppId = defaultWindowsAppId,
}) async {
  final initializationProgress = ValueNotifier<({int progress, String message})>((progress: 0, message: ''));
  await initialization.loadLibrary();
  await initialization.$initializeApp(
    openDatabase: openDatabase,
    windowsAppId: windowsAppId,
    onProgress: (progress, message) => initializationProgress.value = (progress: progress, message: message),
    onSuccess: (dependencies) async => runApp(
      dependencies.inject(
        child: ApplicationSettingsScope(
          child: NoAnimationScope(
            noAnimation: platform.js || platform.desktop,
            child: const Application(),
          ),
        ),
      ),
    ),
    onError: (error, stackTrace) async {
      await app_error.loadLibrary();
      runApp(app_error.ApplicationError(error: error));
      ErrorUtil.logError(error, stackTrace).ignore();
    },
  );
}
