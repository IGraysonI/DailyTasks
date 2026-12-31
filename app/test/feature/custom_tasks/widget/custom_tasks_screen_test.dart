import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:daily_tasks/src/common/model/dependencies.dart';
import 'package:daily_tasks/src/feature/custom_tasks/controller/custom_tasks_controller.dart';
import 'package:daily_tasks/src/feature/custom_tasks/widget/custom_tasks_scope.dart';
import 'package:daily_tasks/src/feature/custom_tasks/widget/custom_tasks_screen.dart';
import 'package:daily_tasks/src/feature/settings/model/application_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localization/localization.dart' hide GlobalCupertinoLocalizations, GlobalMaterialLocalizations;
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart';

import '../fake_custom_tasks_repository.dart';

const _phone = Size(360, 740);
const _desktop = Size(1280, 720);

void main() {
  late FakeCustomTasksRepository repository;

  setUp(() => repository = FakeCustomTasksRepository());

  Future<void> pumpScreen(WidgetTester tester, Size size) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final dependencies = FakeDependencies()
      ..customTasksController = CustomTasksController(customTasksRepository: repository);
    await tester.pumpWidget(
      InheritedDependencies(
        dependencies: dependencies,
        child: CustomTasksScope(
          child: MaterialApp(
            locale: const Locale('ru'),
            supportedLocales: Localization.supportedLocales,
            localizationsDelegates: const [
              Localization.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: ApplicationTheme.defaultTheme.buildThemeData(Brightness.light),
            home: const Scaffold(body: CustomTasksScreen()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder dialogButton(String label) => find.descendant(of: find.byType(ArkDialog), matching: find.text(label));

  for (final size in [_phone, _desktop]) {
    final name = size == _phone ? 'portrait' : 'landscape';

    testWidgets('$name: an empty screen fits and a task is created with a new category', (tester) async {
      await pumpScreen(tester, size);

      await tester.tap(find.byTooltip('Добавить задачу'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).first, ' Молоко ');
      await tester.tap(find.byType(DropdownButtonFormField<int>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('+ Новая категория').last);
      await tester.pumpAndSettle();

      // The name of the new category is required.
      await tester.tap(dialogButton('ДОБАВИТЬ'));
      await tester.pumpAndSettle();
      expect(find.text('Введите название категории'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).last, 'Покупки');
      await tester.tap(dialogButton('ДОБАВИТЬ'));
      await tester.pumpAndSettle();

      expect(find.byType(ArkDialog), findsNothing);
      expect(repository.tasks.single.title, 'Молоко');
      expect(repository.tasks.single.categoryId, repository.categories.single.id);
      expect(find.text('Молоко'), findsOneWidget);
    });

    testWidgets('$name: a time is picked for a new task and removed again', (tester) async {
      await pumpScreen(tester, size);
      await tester.tap(find.byTooltip('Добавить задачу'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).first, 'Молоко');

      Future<void> pickSuggested() async {
        await tester.tap(find.text('Без времени'));
        await tester.pumpAndSettle();
        // The day, then the time.
        for (var i = 0; i < 2; i++) {
          await tester.tap(find.text('ОК'));
          await tester.pumpAndSettle();
        }
        expect(find.text('Без времени'), findsNothing);
      }

      await pickSuggested();
      await tester.tap(find.byTooltip('Убрать время'));
      await tester.pumpAndSettle();
      await pickSuggested();
      await tester.tap(dialogButton('ДОБАВИТЬ'));
      await tester.pumpAndSettle();

      final dueAt = repository.tasks.single.dueAt!;
      expect(dueAt.minute, 0);
      expect(dueAt.isAfter(DateTime.now().subtract(const Duration(days: 1))), isTrue);
    });

    testWidgets('$name: a passed time is red until the task is completed', (tester) async {
      repository.addTask('Молоко', dueAt: DateTime(2020, 1, 2, 15));
      await pumpScreen(tester, size);
      final colors = Theme.of(tester.element(find.byType(CustomTasksScreen))).colorScheme;
      Color? colorOfTime() => tester.widget<Text>(find.textContaining('2020')).style?.color;
      expect(colorOfTime(), colors.error);

      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Выполненные (1)'));
      await tester.pumpAndSettle();
      expect(colorOfTime(), isNot(colors.error));
    });

    testWidgets('$name: an overdue category can be completed and reopened', (tester) async {
      final id = repository.addCategory('Поездка', endDate: DateTime(2020));
      repository.addTask('Билеты', categoryId: id);
      await pumpScreen(tester, size);

      await tester.tap(find.text('ЗАВЕРШИТЬ'));
      await tester.pumpAndSettle();
      expect(repository.categories.single.isCompleted, isTrue);
      expect(repository.tasks.single.isCompleted, isFalse);
      expect(find.text('Билеты'), findsNothing);

      await tester.tap(find.text('Завершённые категории (1)'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Вернуть'));
      await tester.pumpAndSettle();
      expect(find.text('Билеты'), findsOneWidget);
    });

    testWidgets('$name: deleting a category can keep its tasks', (tester) async {
      final id = repository.addCategory('Поездка', endDate: DateTime(2020));
      repository.addTask('Билеты', categoryId: id);
      await pumpScreen(tester, size);

      await tester.tap(find.text('УДАЛИТЬ'));
      await tester.pumpAndSettle();
      await tester.tap(dialogButton('ОСТАВИТЬ ЗАДАЧИ'));
      await tester.pumpAndSettle();

      expect(repository.categories, isEmpty);
      expect(repository.tasks.single.categoryId, isNull);
      expect(find.text('Билеты'), findsOneWidget);
    });
  }

  testWidgets('portrait: a category card filters the list', (tester) async {
    final id = repository.addCategory('Работа');
    repository
      ..addTask('Отчёт', categoryId: id)
      ..addTask('Позвонить');
    await pumpScreen(tester, _phone);
    expect(find.text('Отчёт'), findsOneWidget);
    expect(find.text('Позвонить'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Работа'), 100, scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(find.text('Работа'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Работа'));
    await tester.pumpAndSettle();

    expect(find.text('Отчёт'), findsOneWidget);
    expect(find.text('Позвонить'), findsNothing);
  });

  testWidgets('completed tasks are collapsed and deleted together after a confirmation', (tester) async {
    repository
      ..addTask('Молоко')
      ..addTask('Хлеб', isCompleted: true);
    await pumpScreen(tester, _phone);
    expect(find.text('Хлеб'), findsNothing);

    await tester.tap(find.text('Выполненные (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Хлеб'), findsOneWidget);
    await tester.tap(find.text('УДАЛИТЬ ВЫПОЛНЕННЫЕ'));
    await tester.pumpAndSettle();
    await tester.tap(dialogButton('УДАЛИТЬ'));
    await tester.pumpAndSettle();

    expect(repository.tasks.single.title, 'Молоко');
  });
}
