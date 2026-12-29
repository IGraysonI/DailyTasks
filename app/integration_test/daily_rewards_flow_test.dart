import 'package:daily_tasks/main.dart';
import 'package:daily_tasks/src/common/model/dependencies.dart';
import 'package:daily_tasks/src/feature/notification/controller/notification_settings_controller.dart';
import 'package:daily_tasks/src/feature/settings/widget/settings_button.dart';
import 'package:database/database.dart' show SqlDatabase;
import 'package:drift/native.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:localization/localization.dart' show Localization;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ui/ui.dart';

/// Own notification app id on Windows, so the test does not replace the schedule of the installed application.
/// Android has no such separation: there the application restores its schedule on its next start.
const _windowsAppId = 'com.grayson.dailytasks.integration_test';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('completing daily tasks reaches the daily reward goal', (tester) async {
    // Fresh storage: in-memory preferences and database, so the user's data is never touched.
    SharedPreferences.setMockInitialValues({});
    await runDailyTasks(
      openDatabase: () => SqlDatabase.forTesting(NativeDatabase.memory()),
      windowsAppId: _windowsAppId,
    );
    await tester.pumpAndSettle();
    final notifications = Dependencies.of(tester.element(find.byType(ArkTabBar))).notificationSettingsController;
    addTearDown(() => _removeScheduledNotifications(notifications));
    await _dismissPermissionRequest(tester);
    // Texts come from the translations of the language in use.
    final l = Localization.of(tester.element(find.byType(ArkTabBar)));

    // A reward with goal 2 and no tasks cannot be reached.
    await tester.tap(find.byTooltip(l.rewardsAdd));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, l.rewardDialogTitleLabel), 'Coffee');
    await tester.enterText(find.widgetWithText(TextFormField, l.rewardDialogGoalLabel), '2');
    await tester.tap(_dialogButton(l.commonAdd));
    await tester.pumpAndSettle();

    expect(find.text('Coffee'), findsOneWidget);
    expect(_rewardStamp(l.rewardUnreachable), findsOneWidget);

    // A task of weight 2 makes the goal reachable.
    await tester.tap(find.byTooltip(l.commonAdd));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, l.taskDialogTitleLabel), 'Read');
    await tester.tap(find.descendant(of: find.byType(ArkSegmentedField), matching: find.text('2')));
    await tester.pumpAndSettle();
    await tester.tap(_dialogButton(l.commonAdd));
    await tester.pumpAndSettle();

    expect(find.text('Read'), findsOneWidget);
    expect(_rewardStamp(l.rewardUnreachable), findsNothing);
    expect(_rewardStamp(l.rewardCompleted), findsNothing);

    // Completing the task reaches the goal.
    await tester.tap(find.text(l.taskComplete));
    await tester.pumpAndSettle();

    expect(_rewardStamp(l.rewardCompleted), findsOneWidget);

    // A custom task with a new category goes through all layers.
    await tester.tap(find.text(l.homeCustomTab));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(l.customTasksAddTask));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Milk');
    await tester.tap(find.byType(DropdownButtonFormField<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.customTaskDialogNewCategory).last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).last, 'Shopping');
    await tester.tap(_dialogButton(l.commonAdd));
    await tester.pumpAndSettle();
    expect(find.text('Milk'), findsOneWidget);
    expect(find.text('SHOPPING'), findsOneWidget);

    // The licenses are reachable from the settings.
    await tester.tap(find.byType(SettingsButton));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text(l.settingsLicenses), 200);
    // The row is found as soon as it is built, which can be below the edge of the window.
    await tester.ensureVisible(find.text(l.settingsLicenses));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.settingsLicenses));
    // The page shows a progress indicator while it loads, so the animations do not settle.
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(LicensePage), findsOneWidget);
  });
}

/// The application schedules real notifications; without this they would arrive in the days after the test.
Future<void> _removeScheduledNotifications(NotificationSettingsController controller) async {
  while (controller.isProcessing) {
    await Future<void>.delayed(const Duration(milliseconds: 50));
  }
  await FlutterLocalNotificationsPlugin().cancelAll();
}

/// A button of the open dialog; the screen under it has buttons with the same labels.
Finder _dialogButton(String label) =>
    find.descendant(of: find.byType(ArkDialog), matching: find.widgetWithText(ArkActionButton, label.toUpperCase()));

/// The status stamp on a reward card; the task card's own "Completed" button is excluded.
Finder _rewardStamp(String text) => find.descendant(of: find.byType(ArkRewardCard), matching: find.text(text));

/// On a fresh install the app asks for the notification permission once; the flow does not depend on it.
Future<void> _dismissPermissionRequest(WidgetTester tester) async {
  final notNow = _dialogButton(Localization.of(tester.element(find.byType(ArkTabBar))).notificationRequestLater);
  if (notNow.evaluate().isEmpty) return;
  await tester.tap(notNow);
  await tester.pumpAndSettle();
}
