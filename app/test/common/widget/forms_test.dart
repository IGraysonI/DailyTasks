import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:daily_tasks/src/common/widget/reward_form.dart';
import 'package:daily_tasks/src/common/widget/task_form.dart';
import 'package:daily_tasks/src/feature/settings/model/application_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localization/localization.dart' hide GlobalCupertinoLocalizations, GlobalMaterialLocalizations;
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart';

void main() {
  final l = lookupLocalization(const Locale('ru'));

  /// Opens [form] as a dialog in Russian, whose texts are the longest.
  Future<void> open(WidgetTester tester, Widget form) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ru'),
        supportedLocales: Localization.supportedLocales,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
          Localization.delegate,
        ],
        theme: ApplicationTheme.defaultTheme.buildThemeData(Brightness.light),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showDialog<void>(context: context, builder: (_) => form),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.widgetWithText(TextFormField, label);
  Future<void> press(WidgetTester tester, String label) async {
    await tester.tap(find.widgetWithText(ArkActionButton, label.toUpperCase()));
    await tester.pumpAndSettle();
  }

  group('TaskForm', () {
    testWidgets('returns the entered values and closes', (tester) async {
      final submitted = <TaskFormValues>[];
      await open(tester, TaskForm(onSubmit: submitted.add));

      await tester.enterText(field(l.taskDialogTitleLabel), ' Read ');
      await tester.tap(find.text('3'));
      await press(tester, l.commonAdd);

      expect(submitted, [(title: 'Read', description: null, weight: 3)]);
      expect(find.byType(TaskForm), findsNothing);
    });

    testWidgets('requires a title that is not blank', (tester) async {
      final submitted = <TaskFormValues>[];
      await open(tester, TaskForm(onSubmit: submitted.add));

      await tester.enterText(field(l.taskDialogTitleLabel), '  ');
      await press(tester, l.commonAdd);

      expect(submitted, isEmpty);
      expect(find.text(l.taskDialogTitleRequired), findsOneWidget);
    });

    testWidgets('edits the given values; a cleared description is null', (tester) async {
      final submitted = <TaskFormValues>[];
      await open(
        tester,
        TaskForm(initial: (title: 'Read', description: 'A book', weight: 2), onSubmit: submitted.add),
      );

      await tester.enterText(field(l.taskDialogDescriptionLabel), '');
      await press(tester, l.commonSave);

      expect(submitted, [(title: 'Read', description: null, weight: 2)]);
    });

    testWidgets('offers the weights 1 to 5 and keeps the chosen one when editing', (tester) async {
      final submitted = <TaskFormValues>[];
      await open(tester, TaskForm(onSubmit: submitted.add));
      await tester.enterText(field(l.taskDialogTitleLabel), 'Read');
      for (final weight in [1, 2, 3, 4, 5]) {
        expect(find.text('$weight'), findsOneWidget);
      }
      await tester.tap(find.text('5'));
      await press(tester, l.commonAdd);
      expect(submitted.single.weight, 5);

      await open(tester, TaskForm(initial: submitted.single, onSubmit: submitted.add));
      expect(tester.widget<ArkSegmentedField>(find.byType(ArkSegmentedField)).value, 5);
      await press(tester, l.commonSave);
      expect(submitted.last.weight, 5);
    });

    testWidgets('weights fit a narrow phone and stay easy to tap', (tester) async {
      tester.view
        ..physicalSize = const Size(360, 640)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      // An overflow fails the test.
      await open(tester, TaskForm(onSubmit: (_) {}));

      for (final weight in TaskForm.weights) {
        final button = find.ancestor(of: find.text('$weight'), matching: find.byType(InkWell));
        expect(tester.getSize(button).width, greaterThanOrEqualTo(48), reason: '$weight');
        expect(tester.getSize(button).height, greaterThanOrEqualTo(48), reason: '$weight');
      }
    });

    testWidgets('cancel returns nothing', (tester) async {
      final submitted = <TaskFormValues>[];
      await open(tester, TaskForm(onSubmit: submitted.add));

      await press(tester, l.commonCancel);

      expect(submitted, isEmpty);
      expect(find.byType(TaskForm), findsNothing);
    });
  });

  group('RewardForm', () {
    testWidgets('returns the entered values', (tester) async {
      final submitted = <RewardFormValues>[];
      await open(tester, RewardForm(totalWeight: 12, onSubmit: submitted.add));

      await tester.enterText(field(l.rewardDialogTitleLabel), 'Coffee');
      await tester.enterText(field(l.rewardDialogDescriptionLabel), 'Large');
      await tester.enterText(field(l.rewardDialogGoalLabel), '5');
      await press(tester, l.commonAdd);

      expect(submitted, [(title: 'Coffee', description: 'Large', goalWeight: 5)]);
    });

    testWidgets('rejects a goal that is empty or not a positive whole number', (tester) async {
      final submitted = <RewardFormValues>[];
      await open(tester, RewardForm(totalWeight: 12, onSubmit: submitted.add));
      await tester.enterText(field(l.rewardDialogTitleLabel), 'Coffee');

      await press(tester, l.commonAdd);
      expect(find.text(l.rewardDialogGoalRequired), findsOneWidget);

      for (final goal in ['0', '-1', '1.5', 'x']) {
        await tester.enterText(field(l.rewardDialogGoalLabel), goal);
        await press(tester, l.commonAdd);
        expect(find.text(l.rewardDialogGoalInvalid), findsOneWidget, reason: goal);
      }
      expect(submitted, isEmpty);
    });

    testWidgets('shows the total weight while typing and saves a goal above it', (tester) async {
      final submitted = <RewardFormValues>[];
      await open(tester, RewardForm(totalWeight: 12, onSubmit: submitted.add));
      final reachable = find.text(l.rewardDialogTotalWeight(12));
      final tooHigh = find.text(l.rewardDialogTotalWeightBelowGoal(12));
      expect(reachable, findsOneWidget);

      for (final (goal, isReachable) in [('13', false), ('12', true), ('', true), ('20', false)]) {
        await tester.enterText(field(l.rewardDialogGoalLabel), goal);
        await tester.pumpAndSettle();
        expect(reachable, isReachable ? findsOneWidget : findsNothing, reason: goal);
        expect(tooHigh, isReachable ? findsNothing : findsOneWidget, reason: goal);
      }

      await tester.enterText(field(l.rewardDialogTitleLabel), 'Coffee');
      await press(tester, l.commonAdd);
      expect(submitted.single.goalWeight, 20);
    });

    testWidgets('fits a small phone with the keyboard open', (tester) async {
      tester.view
        ..physicalSize = const Size(320, 568)
        ..devicePixelRatio = 1
        ..viewInsets = const FakeViewPadding(bottom: 260);
      addTearDown(tester.view.reset);

      // An overflow fails the test.
      await open(
        tester,
        RewardForm(totalWeight: 3, initial: (title: 'Coffee', description: null, goalWeight: 5), onSubmit: (_) {}),
      );

      expect(find.widgetWithText(ArkActionButton, l.commonSave.toUpperCase()).hitTestable(), findsOneWidget);
    });
  });
}
