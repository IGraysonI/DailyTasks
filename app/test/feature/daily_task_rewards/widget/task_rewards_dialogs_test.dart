import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:daily_tasks/src/common/model/dependencies.dart';
import 'package:daily_tasks/src/feature/daily_task_rewards/controller/daily_task_rewards_controller.dart';
import 'package:daily_tasks/src/feature/daily_task_rewards/data/daily_task_rewards_repository.dart';
import 'package:daily_tasks/src/feature/daily_task_rewards/widget/daily_task_rewards_dialog.dart';
import 'package:daily_tasks/src/feature/daily_tasks/controller/daily_tasks_controller.dart';
import 'package:daily_tasks/src/feature/daily_tasks/data/daily_tasks_repository.dart';
import 'package:daily_tasks/src/feature/weekly_task_rewards/controller/weekly_task_rewards_controller.dart';
import 'package:daily_tasks/src/feature/weekly_task_rewards/data/weekly_task_rewards_repository.dart';
import 'package:daily_tasks/src/feature/weekly_task_rewards/widget/weekly_task_rewards_dialog.dart';
import 'package:daily_tasks/src/feature/weekly_tasks/controller/weekly_tasks_controller.dart';
import 'package:daily_tasks/src/feature/weekly_tasks/data/weekly_tasks_repository.dart';
import 'package:database/database.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:localization/localization.dart' hide GlobalCupertinoLocalizations, GlobalMaterialLocalizations;
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _MockDailyTasksRepository extends Mock implements DailyTasksRepository {}

class _MockWeeklyTasksRepository extends Mock implements WeeklyTasksRepository {}

class _MockDailyTaskRewardsRepository extends Mock implements DailyTaskRewardsRepository {}

class _MockWeeklyTaskRewardsRepository extends Mock implements WeeklyTaskRewardsRepository {}

/// Daily tasks weigh 5 and weekly tasks 7 in total.
Dependencies _dependencies() => FakeDependencies()
  ..dailyTasksController = DailyTasksController(
    dailyTasksRepository: _MockDailyTasksRepository(),
    initialState: DailyTasksState.idle(
      dailyTasks: [
        DailyTaskModel.create(title: 'Read', description: null, weight: 2),
        DailyTaskModel.create(title: 'Run', description: null, weight: 3),
      ],
      message: '',
    ),
  )
  ..weeklyTasksController = WeeklyTasksController(
    weeklyTasksRepository: _MockWeeklyTasksRepository(),
    initialState: WeeklyTasksState.idle(
      weeklyTasks: [
        WeeklyTaskModel.create(title: 'Clean', description: null, weight: 5),
        WeeklyTaskModel.create(title: 'Swim', description: null, weight: 2),
      ],
      message: '',
    ),
  )
  ..dailyTaskRewardsController = DailyTaskRewardsController(
    dailyTaskRewardsRepository: _MockDailyTaskRewardsRepository(),
  )
  ..weeklyTaskRewardsController = WeeklyTaskRewardsController(
    weeklyTaskRewardsRepository: _MockWeeklyTaskRewardsRepository(),
  );

void main() {
  final l = lookupLocalization(const Locale('ru'));

  for (final (cycle, dialog, totalWeight) in const [
    ('daily', DailyTaskRewardDialog(), 5),
    ('weekly', WeeklyTaskRewardDialog(), 7),
  ]) {
    testWidgets('the $cycle reward dialog shows the total weight of the $cycle tasks', (tester) async {
      await tester.pumpWidget(
        InheritedDependencies(
          dependencies: _dependencies(),
          child: MaterialApp(
            locale: const Locale('ru'),
            supportedLocales: Localization.supportedLocales,
            localizationsDelegates: const [
              Localization.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: dialog,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(l.rewardDialogTotalWeight(totalWeight)), findsOneWidget);
    });
  }
}
