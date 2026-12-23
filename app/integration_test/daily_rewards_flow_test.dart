import 'package:daily_tasks/main.dart';
import 'package:database/database.dart' show SqlDatabase;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:localization/localization.dart' show Localization;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ui/ui.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('completing daily tasks reaches the daily reward goal', (tester) async {
    // Fresh storage: in-memory preferences and database, so the user's data is never touched.
    SharedPreferences.setMockInitialValues({});
    await runDailyTasks(openDatabase: () => SqlDatabase.forTesting(NativeDatabase.memory()));
    await tester.pumpAndSettle();
    await _dismissPermissionRequest(tester);
    // Texts come from the translations of the language in use.
    final l = Localization.of(tester.element(find.byType(ArkTabBar)));

    // A reward with goal 2 and no tasks cannot be reached.
    await tester.tap(find.byTooltip(l.rewardsAdd));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, l.rewardDialogTitleHint), 'Coffee');
    await tester.enterText(find.widgetWithText(TextFormField, l.rewardDialogGoalHint), '2');
    await tester.tap(find.widgetWithText(TextButton, l.commonAdd));
    await tester.pumpAndSettle();

    expect(find.text('Coffee'), findsOneWidget);
    expect(_rewardStamp(l.rewardUnreachable), findsOneWidget);

    // A task of weight 2 makes the goal reachable.
    await tester.tap(find.byTooltip(l.commonAdd));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, l.taskDialogTitleHint), 'Read');
    await tester.tap(find.byType(DropdownButtonFormField<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, l.commonAdd));
    await tester.pumpAndSettle();

    expect(find.text('Read'), findsOneWidget);
    expect(_rewardStamp(l.rewardUnreachable), findsNothing);
    expect(_rewardStamp(l.rewardCompleted), findsNothing);

    // Completing the task reaches the goal.
    await tester.tap(find.text(l.taskComplete));
    await tester.pumpAndSettle();

    expect(_rewardStamp(l.rewardCompleted), findsOneWidget);
  });
}

/// The status stamp on a reward card; the task card's own "Completed" button is excluded.
Finder _rewardStamp(String text) => find.descendant(of: find.byType(ArkRewardCard), matching: find.text(text));

/// On a fresh install the app asks for the notification permission once; the flow does not depend on it.
Future<void> _dismissPermissionRequest(WidgetTester tester) async {
  final notNow = find.text(Localization.of(tester.element(find.byType(ArkTabBar))).notificationRequestLater);
  if (notNow.evaluate().isEmpty) return;
  await tester.tap(notNow);
  await tester.pumpAndSettle();
}
