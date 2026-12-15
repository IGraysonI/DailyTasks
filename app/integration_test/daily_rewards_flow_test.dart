import 'package:daily_tasks/main.dart';
import 'package:database/database.dart' show SqlDatabase;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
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

    // A reward with goal 2 and no tasks cannot be reached.
    await tester.tap(find.byTooltip('Add reward'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Название награды'), 'Coffee');
    await tester.enterText(find.widgetWithText(TextFormField, 'Цель награды'), '2');
    await tester.tap(find.text('Добавить'));
    await tester.pumpAndSettle();

    expect(find.text('Coffee'), findsOneWidget);
    expect(_rewardStamp('Unreachable'), findsOneWidget);

    // A task of weight 2 makes the goal reachable.
    await tester.tap(find.byTooltip('Add'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Название задачи'), 'Read');
    await tester.tap(find.byType(DropdownButtonFormField<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Добавить'));
    await tester.pumpAndSettle();

    expect(find.text('Read'), findsOneWidget);
    expect(_rewardStamp('Unreachable'), findsNothing);
    expect(_rewardStamp('Completed'), findsNothing);

    // Completing the task reaches the goal.
    await tester.tap(find.text('Complete'));
    await tester.pumpAndSettle();

    expect(_rewardStamp('Completed'), findsOneWidget);
  });
}

/// The status stamp on a reward card; the task card's own "Completed" button is excluded.
Finder _rewardStamp(String text) => find.descendant(of: find.byType(ArkRewardCard), matching: find.text(text));

/// On a fresh install the app asks for the notification permission once; the flow does not depend on it.
Future<void> _dismissPermissionRequest(WidgetTester tester) async {
  final notNow = find.text('Not Now');
  if (notNow.evaluate().isEmpty) return;
  await tester.tap(notNow);
  await tester.pumpAndSettle();
}
