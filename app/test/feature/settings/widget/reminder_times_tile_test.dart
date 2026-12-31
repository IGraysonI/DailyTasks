import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:daily_tasks/src/feature/notification/model/notification_time.dart';
import 'package:daily_tasks/src/feature/settings/widget/reminder_times_tile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localization/localization.dart' hide GlobalCupertinoLocalizations, GlobalMaterialLocalizations;
import 'package:material_ui/material_ui.dart';

void main() {
  late List<({NotificationTime? remove, NotificationTime? add})> changes;

  setUp(() => changes = []);

  Future<void> pumpTile(WidgetTester tester, List<NotificationTime> times, {bool isEnabled = true}) async {
    // A narrow phone.
    tester.view
      ..physicalSize = const Size(320, 640)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ru'),
        supportedLocales: Localization.supportedLocales,
        localizationsDelegates: const [
          Localization.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Scaffold(
          body: ReminderTimesTile(
            title: 'Напоминание о еженедельных задачах',
            description: 'В воскресенье, пока еженедельные задачи не выполнены.',
            times: times,
            maxTimes: 3,
            isEnabled: isEnabled,
            onEnabledChanged: (_) {},
            onTimesChanged: ({add, remove}) => changes.add((remove: remove, add: add)),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> confirmPicker(WidgetTester tester) async {
    await tester.tap(find.text('ОК'));
    await tester.pumpAndSettle();
  }

  testWidgets('a time is added from the picker', (tester) async {
    await pumpTile(tester, const [NotificationTime(20)]);

    await tester.tap(find.byType(ActionChip));
    await tester.pumpAndSettle();
    await confirmPicker(tester);

    expect(changes, [(remove: null, add: const NotificationTime(20))]);
  });

  testWidgets('a tapped time is replaced by the picked one', (tester) async {
    await pumpTile(tester, const [NotificationTime(14), NotificationTime(20)]);

    await tester.tap(find.text('14:00'));
    await tester.pumpAndSettle();
    await confirmPicker(tester);

    expect(changes, [(remove: const NotificationTime(14), add: const NotificationTime(14))]);
  });

  testWidgets('a time is removed, the last one cannot be', (tester) async {
    await pumpTile(tester, const [NotificationTime(14), NotificationTime(20)]);
    await tester.tap(find.byTooltip('Удалить время').last);
    expect(changes, [(remove: const NotificationTime(20), add: null)]);

    await pumpTile(tester, const [NotificationTime(14)]);
    expect(find.byTooltip('Удалить время'), findsNothing);
  });

  testWidgets('three times leave no button to add one', (tester) async {
    await pumpTile(tester, const [NotificationTime(10), NotificationTime(14), NotificationTime(20)]);

    expect(find.byType(InputChip), findsNWidgets(3));
    expect(find.byType(ActionChip), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a reminder that is turned off does not react', (tester) async {
    await pumpTile(tester, const [NotificationTime(14), NotificationTime(20)], isEnabled: false);

    await tester.tap(find.text('14:00'), warnIfMissed: false);
    await tester.tap(find.byType(ActionChip), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(find.text('ОК'), findsNothing);
    expect(changes, isEmpty);
  });
}
