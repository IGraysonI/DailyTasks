import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:daily_tasks/src/common/controller/enum/change_kind.dart';
import 'package:daily_tasks/src/common/util/state_listener_util.dart';
import 'package:daily_tasks/src/feature/daily_tasks/controller/daily_tasks_controller.dart';
import 'package:daily_tasks/src/feature/daily_tasks/data/daily_tasks_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localization/localization.dart' hide GlobalCupertinoLocalizations, GlobalMaterialLocalizations;
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _MockDailyTasksRepository extends Mock implements DailyTasksRepository {}

void main() {
  const texts = {
    'ru': {
      ChangeKind.load: 'Не удалось загрузить данные',
      ChangeKind.save: 'Не удалось сохранить изменения',
      ChangeKind.delete: 'Не удалось удалить',
    },
    'en': {
      ChangeKind.load: "Couldn't load the data",
      ChangeKind.save: "Couldn't save the changes",
      ChangeKind.delete: "Couldn't delete",
    },
  };

  Future<void> listen(WidgetTester tester, String language, DailyTasksState next) async {
    final controller = DailyTasksController(dailyTasksRepository: _MockDailyTasksRepository());
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        locale: Locale(language),
        supportedLocales: Localization.supportedLocales,
        localizationsDelegates: const [
          Localization.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const Scaffold(body: SizedBox.shrink()),
      ),
    );
    await tester.pumpAndSettle();
    StateListenerUtil.defaultStateListener(
      tester.element(find.byType(SizedBox).first),
      controller,
      controller.state,
      next,
    );
    await tester.pumpAndSettle();
  }

  for (final MapEntry(key: language, value: messages) in texts.entries) {
    for (final MapEntry(key: kind, value: text) in messages.entries) {
      testWidgets('$language: a failed ${kind.name} shows its message', (tester) async {
        await listen(tester, language, DailyTasksState.idle(dailyTasks: const [], error: kind));
        expect(find.widgetWithText(SnackBar, text), findsOneWidget);
      });
    }
  }

  testWidgets('without an error nothing is shown', (tester) async {
    await listen(tester, 'ru', const DailyTasksState.idle(dailyTasks: []));
    expect(find.byType(SnackBar), findsNothing);
  });
}
