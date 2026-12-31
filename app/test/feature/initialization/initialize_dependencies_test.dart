import 'package:daily_tasks/src/common/extensions/cycle_start_extension.dart';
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

/// A Thursday.
final _now = DateTime(2026, 12, 31, 10);

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();

  late SqlDatabase database;
  late DateTime now;

  setUp(() {
    database = SqlDatabase.forTesting(NativeDatabase.memory());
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

  /// Start the application at [_now] with one task per cycle, both completed at [completed].
  Future<Dependencies> start({required DateTime completed}) async {
    now = _now;
    SharedPreferences.setMockInitialValues({});
    final source = SqlDatabaseSource.forTesting(database);
    await source.dao<DailyTasksDao>().insertTask(
      DailyTaskModel.create(title: 'Daily', description: null, weight: 1),
    );
    await source.dao<WeeklyTasksDao>().insertTask(
      WeeklyTaskModel.create(title: 'Weekly', description: null, weight: 1),
    );
    await source.dao<DailyTasksDao>().toggleTaskCompletion(1, day: completed);
    await source.dao<WeeklyTasksDao>().toggleTaskCompletion(1, week: completed.startOfWeek);
    final dependencies = await $initializeDependencies(openDatabase: () => database, now: () => now);
    addTearDown(dependencies.newDayService.dispose);
    await pumpEventQueue();
    return dependencies;
  }

  group(r'$initializeDependencies', () {
    test('loads the tasks of both cycles without any screen', () async {
      final dependencies = await start(completed: _now);

      expect(dependencies.dailyTasksController.state.dailyTasks.single.isCompleted, isTrue);
      expect(dependencies.weeklyTasksController.state.weeklyTasks.single.isCompleted, isTrue);
    });

    test('shows tasks completed in an earlier cycle as not completed', () async {
      final dependencies = await start(completed: DateTime(2026, 12, 23));

      expect(dependencies.dailyTasksController.state.dailyTasks.single.isCompleted, isFalse);
      expect(dependencies.weeklyTasksController.state.weeklyTasks.single.isCompleted, isFalse);
    });

    test('starts without notifications when the notification plugin fails', () async {
      FlutterLocalNotificationsPlatform.instance = _FailingAndroidNotifications();

      final dependencies = await start(completed: _now);

      expect(dependencies.notificationSettingsController.isProcessing, isFalse);
      expect(dependencies.dailyTasksController.state.dailyTasks, hasLength(1));
      expect(dependencies.weeklyTasksController.state.weeklyTasks, hasLength(1));
    });

    test('stores no language on a fresh install, so the application follows the device language', () async {
      final dependencies = await start(completed: _now);

      expect(dependencies.applicationSettingsController.state.applicationSettings?.locale, isNull);
      final preferences = await SharedPreferences.getInstance();
      expect(preferences.getKeys().where((key) => key.contains('locale')), isEmpty);
    });

    test('a new day and a new week show the tasks as not completed while the application runs', () async {
      final dependencies = await start(completed: _now);
      // Saturday: a new day in the same week.
      now = DateTime(2027, 1, 2);
      dependencies.newDayService.check();
      await pumpEventQueue();
      expect(dependencies.dailyTasksController.state.dailyTasks.single.isCompleted, isFalse);
      expect(dependencies.weeklyTasksController.state.weeklyTasks.single.isCompleted, isTrue);

      now = DateTime(2027, 1, 4);
      dependencies.newDayService.check();
      await pumpEventQueue();

      expect(dependencies.dailyTasksController.state.dailyTasks.single.isCompleted, isFalse);
      expect(dependencies.weeklyTasksController.state.weeklyTasks.single.isCompleted, isFalse);
    });
  });
}
