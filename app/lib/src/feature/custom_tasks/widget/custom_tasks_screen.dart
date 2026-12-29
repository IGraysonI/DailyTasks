import 'dart:async';
import 'dart:math';

import 'package:control/control.dart';
import 'package:daily_tasks/src/common/util/state_listener_util.dart';
import 'package:daily_tasks/src/feature/custom_tasks/controller/custom_tasks_controller.dart';
import 'package:daily_tasks/src/feature/custom_tasks/widget/custom_task_category_dialog.dart';
import 'package:daily_tasks/src/feature/custom_tasks/widget/custom_task_category_widgets.dart';
import 'package:daily_tasks/src/feature/custom_tasks/widget/custom_task_dialog.dart';
import 'package:daily_tasks/src/feature/custom_tasks/widget/custom_task_list.dart';
import 'package:daily_tasks/src/feature/custom_tasks/widget/custom_tasks_scope.dart';
import 'package:database/database.dart' show CustomTaskCategoryId;
import 'package:localization/localization.dart' show Localization;
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart';

/// {@template custom_tasks_screen}
/// Custom tasks and their categories.
///
/// Landscape: tasks without a category on top, below them a grid of categories with their tasks.
/// Portrait: a strip of categories that filters the list; "All" is grouped by category.
/// {@endtemplate}
class CustomTasksScreen extends StatefulWidget {
  /// {@macro custom_tasks_screen}
  const CustomTasksScreen({super.key});

  @override
  State<CustomTasksScreen> createState() => _CustomTasksScreenState();
}

class _CustomTasksScreenState extends State<CustomTasksScreen> with AutomaticKeepAliveClientMixin {
  late final AppLifecycleListener _lifecycleListener;
  Timer? _refreshTimer;
  DateTime? _refreshAt;
  _Selection _selection = const _All();

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _lifecycleListener = AppLifecycleListener(onResume: _refreshDates);
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _lifecycleListener.dispose();
    super.dispose();
  }

  /// End dates are shown relative to today and a task turns red when its time comes, so both change with time.
  void _refreshDates() {
    _refreshAt = null;
    setState(() {});
  }

  /// Rebuild when the next task becomes due, at the latest at midnight.
  void _scheduleRefresh(CustomTasksState state) {
    final now = DateTime.now();
    final midnight = DateTime(now.year, now.month, now.day + 1);
    final dueAt = state.nextDueAt(now);
    final refreshAt = dueAt != null && dueAt.isBefore(midnight) ? dueAt : midnight;
    if (refreshAt == _refreshAt) return;
    _refreshAt = refreshAt;
    _refreshTimer?.cancel();
    _refreshTimer = Timer(refreshAt.difference(now), _refreshDates);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return StateConsumer<CustomTasksController, CustomTasksState>(
      controller: CustomTasksScope.controller(context),
      listener: StateListenerUtil.defaultStateListener,
      builder: (context, state, _) {
        _scheduleRefresh(state);
        return IgnorePointer(
          ignoring: state.isProcessing,
          child: LayoutBuilder(
            // The same rule as in ArkMissionsLayout.
            builder: (context, constraints) => constraints.maxWidth >= constraints.maxHeight
                ? _Grid(state)
                : _GroupedList(
                    state,
                    selection: _selection,
                    onSelected: (selection) => setState(() => _selection = selection),
                  ),
          ),
        );
      },
    );
  }
}

/// What the list shows in portrait.
sealed class _Selection {
  const _Selection();
}

/// Tasks of every category.
final class _All extends _Selection {
  const _All();
}

/// Tasks of one category; `null` for those without one.
final class _Category extends _Selection {
  const _Category(this.id);

  final CustomTaskCategoryId? id;
}

ArkAction _addTaskAction(BuildContext context, {CustomTaskCategoryId? categoryId}) => ArkAction(
  icon: Icons.add,
  label: Localization.of(context).customTasksAddTask,
  tone: ArkTone.primary,
  onPressed: () => CustomTaskDialog.show(context, categoryId: categoryId),
);

ArkAction _addCategoryAction(BuildContext context) => ArkAction(
  icon: Icons.create_new_folder_outlined,
  label: Localization.of(context).customTasksAddCategory,
  onPressed: () => CustomTaskCategoryDialog.show(context),
);

class _Grid extends StatelessWidget {
  const _Grid(this.state);

  static const _minCardWidth = 320.0;
  static const _maxColumns = 4;

  final CustomTasksState state;

  @override
  Widget build(BuildContext context) {
    final categories = state.openCategories(DateTime.now());
    final tasks = state.tasksOf(null);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ArkToolbar(
          leading: CustomTaskCategoryHeader(category: null, tasks: tasks),
          actions: [_addCategoryAction(context), _addTaskAction(context)],
        ),
        const SizedBox(height: 8),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Few categories share the whole width; a single one takes half of it.
              final columns = min(
                (constraints.maxWidth / _minCardWidth).floor().clamp(1, _maxColumns),
                max(2, categories.length),
              );
              return ListView(
                children: [
                  CustomTaskList(tasks: tasks),
                  const SizedBox(height: 12),
                  // Cards have different heights, so each column is filled on its own.
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 12,
                    children: [
                      for (var column = 0; column < columns; column++)
                        Expanded(
                          child: Column(
                            children: [
                              for (var i = column; i < categories.length; i += columns)
                                CustomTaskCategoryTasksCard(
                                  key: ValueKey(categories[i].id),
                                  category: categories[i],
                                  tasks: state.tasksOf(categories[i].id),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  _CompletedCategories(state),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _GroupedList extends StatelessWidget {
  const _GroupedList(this.state, {required this.selection, required this.onSelected});

  final CustomTasksState state;
  final _Selection selection;
  final ValueChanged<_Selection> onSelected;

  @override
  Widget build(BuildContext context) {
    final l = Localization.of(context);
    final categories = state.openCategories(DateTime.now());
    // The selected category may be completed or deleted by now.
    final selection = switch (this.selection) {
      _Category(:final id?) when !categories.any((category) => category.id == id) => const _All(),
      final selection => selection,
    };
    final selected = switch (selection) {
      _All() => null,
      _Category(:final id) => categories.where((category) => category.id == id).firstOrNull,
    };
    final shown = switch (selection) {
      _All() => [null, ...categories],
      _Category() => [selected],
    };
    return ArkMissionsLayout(
      rewardsBuilder: (context, axis) => ArkPanel(
        header: ArkToolbar(
          forceCompact: true,
          leading: Text(
            l.customTasksCategories.toUpperCase(),
            style: const TextStyle(fontFamily: arkFontFamily, letterSpacing: 1.5),
          ),
          actions: [_addCategoryAction(context)],
        ),
        child: ListView(
          scrollDirection: axis,
          children: [
            CustomTaskCategoryCard(
              title: l.customTasksAll,
              tasks: state.openTasks,
              isSelected: selection is _All,
              onTap: () => onSelected(const _All()),
            ),
            CustomTaskCategoryCard(
              title: l.customTasksNoCategory,
              tasks: state.tasksOf(null),
              isSelected: selection is _Category && selection.id == null,
              onTap: () => onSelected(const _Category(null)),
            ),
            for (final category in categories)
              CustomTaskCategoryCard(
                key: ValueKey(category.id),
                title: category.title,
                tasks: state.tasksOf(category.id),
                category: category,
                isSelected: selected?.id == category.id,
                onTap: () => onSelected(_Category(category.id)),
              ),
          ],
        ),
      ),
      tasks: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ArkToolbar(
            leading: selection is _All
                ? Text(
                    l.customTasksAllTitle.toUpperCase(),
                    style: const TextStyle(fontFamily: arkFontFamily, letterSpacing: 1),
                  )
                : CustomTaskCategoryHeader(category: selected, tasks: state.tasksOf(selected?.id)),
            actions: [_addTaskAction(context, categoryId: selected?.id)],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView(
              children: [
                for (final category in shown) ...[
                  if (selection is _All)
                    CustomTaskCategoryHeader(category: category, tasks: state.tasksOf(category?.id)),
                  if (category != null)
                    CustomTaskEndDateBar(category: category, taskCount: state.tasksOf(category.id).length),
                  CustomTaskList(tasks: state.tasksOf(category?.id)),
                  const SizedBox(height: 12),
                ],
                if (selection is _All) _CompletedCategories(state),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Completed categories; each can be reopened or deleted.
class _CompletedCategories extends StatelessWidget {
  const _CompletedCategories(this.state);

  final CustomTasksState state;

  @override
  Widget build(BuildContext context) {
    final l = Localization.of(context);
    final categories = state.completedCategories;
    if (categories.isEmpty) return const SizedBox.shrink();
    return CustomTasksSection(
      title: l.customTasksCompletedCategories(categories.length),
      children: [
        for (final category in categories)
          Row(
            children: [
              const SizedBox(width: 24),
              Expanded(child: Text(category.title)),
              IconButton(
                tooltip: l.customTasksReopen,
                icon: const Icon(Icons.undo),
                onPressed: () =>
                    CustomTasksScope.controller(context).setCategoryCompleted(category.id, isCompleted: false),
              ),
              IconButton(
                tooltip: l.commonDelete,
                icon: const Icon(Icons.delete_outline),
                onPressed: () => CustomTaskCategoryDialog.delete(
                  context,
                  category,
                  taskCount: state.tasksOf(category.id).length,
                ),
              ),
            ],
          ),
      ],
    );
  }
}
