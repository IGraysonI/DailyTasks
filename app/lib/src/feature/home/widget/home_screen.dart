import 'package:daily_tasks/src/common/router/enum/home_tab.dart';
import 'package:daily_tasks/src/feature/custom_tasks/widget/custom_tasks_screen.dart';
import 'package:daily_tasks/src/feature/daily_task_rewards/widget/daily_task_rewards_panel.dart';
import 'package:daily_tasks/src/feature/daily_tasks/widget/daily_tasks_screen.dart';
import 'package:daily_tasks/src/feature/developer/widget/developer_button.dart';
import 'package:daily_tasks/src/feature/settings/widget/settings_button.dart';
import 'package:daily_tasks/src/feature/weekly_task_rewards/widget/weekly_task_rewards_panel.dart';
import 'package:daily_tasks/src/feature/weekly_tasks/widget/weekly_tasks_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:l/l.dart';
import 'package:localization/localization.dart' show Localization;
import 'package:material_ui/material_ui.dart';
import 'package:octopus/octopus.dart';
import 'package:ui/ui.dart';

/// {@template home_screen}
/// HomeScreen widget with daily, weekly and custom tasks tabs.
/// {@endtemplate}
class HomeScreen extends StatefulWidget {
  /// {@macro home_screen}
  const HomeScreen({
    super.key, // ignore: unused_element_parameter
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    l.v('Welcome to HomeScreen');
    _tabController = TabController(
      length: HomeTab.values.length,
      initialIndex: HomeTab.fromArguments(Octopus.instance.state.arguments).index,
      vsync: this,
    )..addListener(_onTabChanged);
    Octopus.instance.observer.addListener(_onRouterChanged);
  }

  /// The router state argument selects the tab, e.g. after a tap on a notification.
  void _onRouterChanged() {
    final tab = HomeTab.fromArguments(Octopus.instance.state.arguments);
    if (_tabController.index != tab.index) _tabController.animateTo(tab.index);
  }

  /// A tab selected by the user is written back to the router state, so the next selection
  /// through the router is a change even when it names the previous tab.
  void _onTabChanged() {
    if (_tabController.indexIsChanging) return;
    final tab = HomeTab.values[_tabController.index];
    if (HomeTab.fromArguments(Octopus.instance.state.arguments) == tab) return;
    Octopus.instance.setArguments((arguments) => arguments[HomeTab.argument] = tab.name).ignore();
  }

  @override
  void dispose() {
    Octopus.instance.observer.removeListener(_onRouterChanged);
    _tabController
      ..removeListener(_onTabChanged)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Row(
              children: [
                const ArkNavBlock(children: [SettingsButton(), ArkNavSlot()]),
                const SizedBox(width: 16),
                Expanded(
                  child: ArkTabBar(
                    controller: _tabController,
                    items: [
                      ArkTabItem(label: Localization.of(context).homeDailyTab, icon: Icons.today),
                      ArkTabItem(label: Localization.of(context).homeWeeklyTab, icon: Icons.date_range),
                      ArkTabItem(label: Localization.of(context).homeCustomTab, icon: Icons.checklist),
                    ],
                  ),
                ),
                if (kDebugMode) ...const [
                  SizedBox(width: 16),
                  ArkNavBlock(children: [DeveloperButton()]),
                ],
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _MissionsPage(
                  rewardsBuilder: (context, axis) => DailyTaskRewardsPanel(axis: axis),
                  tasks: const DailyTasksScreen(),
                ),
                _MissionsPage(
                  rewardsBuilder: (context, axis) => WeeklyTaskRewardsPanel(axis: axis),
                  tasks: const WeeklyTasksScreen(),
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: CustomTasksScreen(),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

/// Missions tab kept alive so that switching tabs preserves scroll positions and avoids refetching.
class _MissionsPage extends StatefulWidget {
  const _MissionsPage({required this.rewardsBuilder, required this.tasks});

  final Widget Function(BuildContext context, Axis axis) rewardsBuilder;
  final Widget tasks;

  @override
  State<_MissionsPage> createState() => _MissionsPageState();
}

class _MissionsPageState extends State<_MissionsPage> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: ArkMissionsLayout(rewardsBuilder: widget.rewardsBuilder, tasks: widget.tasks),
    );
  }
}
