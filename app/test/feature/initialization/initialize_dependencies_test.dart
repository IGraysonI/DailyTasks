import 'package:daily_tasks/src/common/model/dependencies.dart';
import 'package:daily_tasks/src/feature/initialization/initialize_dependencies.dart';
import 'package:database/database.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _display = {
  'id': '0',
  'size': {'width': 1920.0, 'height': 1080.0},
  'visiblePosition': {'dx': 0.0, 'dy': 0.0},
};

/// Delays updates, so tasks read without waiting for a reset are read before it.
class _SlowUpdates extends QueryInterceptor {
  @override
  Future<int> runUpdate(QueryExecutor executor, String statement, List<Object?> args) async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    return super.runUpdate(executor, statement, args);
  }
}

/// Matches no platform implementation, so the plugin does nothing.
class _FakeNotificationsPlatform extends FlutterLocalNotificationsPlatform {}

/// The Android plugin when its setup fails, as with a notification icon missing from a release build.
class _FailingAndroidNotifications extends AndroidFlutterLocalNotificationsPlugin {
  @override
  Future<bool> initialize({
    required AndroidInitializationSettings settings,
    DidReceiveNotificationResponseCallback? onDidReceiveNotificationResponse,
    DidReceiveBackgroundNotificationResponseCallback? onDidReceiveBackgroundNotificationResponse,
  }) => throw PlatformException(code: 'invalid_icon');
}

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();

  late SqlDatabase database;

  setUp(() {
    database = SqlDatabase.forTesting(NativeDatabase.memory().interceptWith(_SlowUpdates()));
    // The desktop window is set up before the dependencies; unit tests have neither a window nor a display.
    binding.defaultBinaryMessenger
      ..setMockMethodCallHandler(
        const MethodChannel('window_manager'),
        (call) async => switch (call.method) {
          'getBounds' => {'x': 0.0, 'y': 0.0, 'width': 960.0, 'height': 800.0},
          final method when method.startsWith('is') => false,
          _ => null,
        },
      )
      ..setMockMethodCallHandler(
        const MethodChannel('dev.leanflutter.plugins/screen_retriever'),
        (call) async => switch (call.method) {
          'getPrimaryDisplay' => _display,
          'getAllDisplays' => {
            'displays': [_display],
          },
          _ => {'dx': 0.0, 'dy': 0.0},
        },
      );
    FlutterLocalNotificationsPlatform.instance = _FakeNotificationsPlatform();
  });

  tearDown(() => database.close());

  /// Start the application with one completed task per cycle, last reset at [lastReset].
  Future<Dependencies> start({required DateTime lastReset}) async {
    SharedPreferences.setMockInitialValues({
      'daily_tasks.last_reset_date': lastReset.millisecondsSinceEpoch,
      'weekly_tasks.last_reset_date': lastReset.millisecondsSinceEpoch,
    });
    final source = SqlDatabaseSource.forTesting(database);
    await source.dao<DailyTasksDao>().insertTask(
      DailyTaskModel.create(title: 'Daily', description: null, weight: 1, isCompleted: true),
    );
    await source.dao<WeeklyTasksDao>().insertTask(
      WeeklyTaskModel.create(title: 'Weekly', description: null, weight: 1, isCompleted: true),
    );
    final dependencies = await $initializeDependencies(openDatabase: () => database);
    addTearDown(() {
      dependencies.dailyTasksResetService.dispose();
      dependencies.weeklyTasksResetService.dispose();
    });
    await pumpEventQueue();
    return dependencies;
  }

  group(r'$initializeDependencies', () {
    test('loads the tasks of both cycles without any screen', () async {
      final dependencies = await start(lastReset: DateTime.now());

      expect(dependencies.dailyTasksController.state.dailyTasks.single.isCompleted, isTrue);
      expect(dependencies.weeklyTasksController.state.weeklyTasks.single.isCompleted, isTrue);
    });

    test('loads the tasks after the reset of a new cycle', () async {
      final dependencies = await start(lastReset: DateTime.now().subtract(const Duration(days: 8)));

      expect(dependencies.dailyTasksController.state.dailyTasks.single.isCompleted, isFalse);
      expect(dependencies.weeklyTasksController.state.weeklyTasks.single.isCompleted, isFalse);
    });

    test('starts without notifications when the notification plugin fails', () async {
      FlutterLocalNotificationsPlatform.instance = _FailingAndroidNotifications();

      final dependencies = await start(lastReset: DateTime.now());

      expect(dependencies.notificationSettingsController.isProcessing, isFalse);
      expect(dependencies.dailyTasksController.state.dailyTasks, hasLength(1));
      expect(dependencies.weeklyTasksController.state.weeklyTasks, hasLength(1));
    });

    test('stores no language on a fresh install, so the application follows the device language', () async {
      final dependencies = await start(lastReset: DateTime.now());

      expect(dependencies.applicationSettingsController.state.applicationSettings?.locale, isNull);
      final preferences = await SharedPreferences.getInstance();
      expect(preferences.getKeys().where((key) => key.contains('locale')), isEmpty);
    });

    test('loads the tasks again after a reset while the application runs', () async {
      final dependencies = await start(lastReset: DateTime.now());
      // A new cycle started while the application was in the background.
      final weekAgo = DateTime.now().subtract(const Duration(days: 8)).millisecondsSinceEpoch;
      final preferences = await SharedPreferences.getInstance();
      await preferences.setInt('daily_tasks.last_reset_date', weekAgo);
      await preferences.setInt('weekly_tasks.last_reset_date', weekAgo);

      await dependencies.dailyTasksResetService.resume();
      await dependencies.weeklyTasksResetService.resume();
      await pumpEventQueue();

      expect(dependencies.dailyTasksController.state.dailyTasks.single.isCompleted, isFalse);
      expect(dependencies.weeklyTasksController.state.weeklyTasks.single.isCompleted, isFalse);
    });
  });
}
