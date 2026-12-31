import 'package:daily_tasks/src/feature/custom_tasks/enum/end_date_status.dart';
import 'package:daily_tasks/src/feature/custom_tasks/widget/custom_task_category_dialog.dart';
import 'package:daily_tasks/src/feature/custom_tasks/widget/custom_task_dialog.dart';
import 'package:daily_tasks/src/feature/custom_tasks/widget/custom_task_list.dart';
import 'package:daily_tasks/src/feature/custom_tasks/widget/custom_tasks_scope.dart';
import 'package:database/database.dart' show CustomTaskCategoryModel, CustomTaskModel;
import 'package:localization/localization.dart' show Localization;
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart';

int _completedOf(List<CustomTaskModel> tasks) => tasks.where((task) => task.isCompleted).length;

/// {@template custom_task_category_header}
/// Name, end date, progress and menu of a category.
/// {@endtemplate}
class CustomTaskCategoryHeader extends StatelessWidget {
  /// {@macro custom_task_category_header}
  const CustomTaskCategoryHeader({required this.category, required this.tasks, super.key});

  /// `null` for the tasks without a category.
  final CustomTaskCategoryModel? category;

  /// Tasks of the category.
  final List<CustomTaskModel> tasks;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final l = Localization.of(context);
    final category = this.category;
    final isDue = EndDateStatus.of(category?.endDate, DateTime.now()).isDue;
    return Row(
      children: [
        SizedBox(
          width: 4,
          height: 20,
          child: ColoredBox(color: isDue ? colors.error : colors.primary),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            (category?.title ?? l.customTasksNoCategory).toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontFamily: arkFontFamily, fontSize: 16, letterSpacing: 1),
          ),
        ),
        const SizedBox(width: 8),
        if (category?.endDate != null) ...[_EndDate(category!), const SizedBox(width: 12)],
        Text(
          '${_completedOf(tasks)} / ${tasks.length}',
          style: const TextStyle(fontFamily: arkFontFamily, fontSize: 14),
        ),
        if (category == null)
          const SizedBox(width: 12, height: 48)
        else
          PopupMenuButton<void>(
            itemBuilder: (_) => [
              PopupMenuItem(
                child: Text(l.customTasksAddTask),
                onTap: () => CustomTaskDialog.show(context, categoryId: category.id),
              ),
              PopupMenuItem(
                child: Text(l.commonEdit),
                onTap: () => CustomTaskCategoryDialog.show(context, category: category),
              ),
              PopupMenuItem(
                child: Text(l.customTasksCompleteCategory),
                onTap: () => CustomTasksScope.controller(context).setCategoryCompleted(category.id, isCompleted: true),
              ),
              PopupMenuItem(
                child: Text(l.commonDelete),
                onTap: () => CustomTaskCategoryDialog.delete(context, category, taskCount: tasks.length),
              ),
            ],
          ),
      ],
    );
  }
}

/// End date of a category: "Today", "Overdue" or the date.
class _EndDate extends StatelessWidget {
  const _EndDate(this.category);

  final CustomTaskCategoryModel category;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final l = Localization.of(context);
    final status = EndDateStatus.of(category.endDate, DateTime.now());
    return Text(
      switch (status) {
        EndDateStatus.none => '',
        EndDateStatus.today => l.customTasksToday,
        EndDateStatus.overdue => l.customTasksOverdue,
        EndDateStatus.upcoming => l.customTasksUntil(
          MaterialLocalizations.of(context).formatShortMonthDay(category.endDate!),
        ),
      },
      style: TextStyle(
        fontFamily: arkFontFamily,
        fontSize: 13,
        color: status.isDue ? colors.error : colors.onSurfaceVariant,
      ),
    );
  }
}

/// {@template custom_task_end_date_bar}
/// Shown from the end date of a category on, until the user completes it, changes the date or deletes it.
/// Empty before that date.
/// {@endtemplate}
class CustomTaskEndDateBar extends StatelessWidget {
  /// {@macro custom_task_end_date_bar}
  const CustomTaskEndDateBar({required this.category, required this.taskCount, super.key});

  final CustomTaskCategoryModel category;

  /// Number of tasks in the category.
  final int taskCount;

  @override
  Widget build(BuildContext context) {
    final status = EndDateStatus.of(category.endDate, DateTime.now());
    if (!status.isDue) return const SizedBox.shrink();
    final colors = Theme.of(context).colorScheme;
    final l = Localization.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: DecoratedBox(
        decoration: BoxDecoration(border: Border.all(color: colors.error)),
        child: Padding(
          padding: const EdgeInsets.all(11),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                status == EndDateStatus.today
                    ? l.customTasksEndsToday(category.title)
                    : l.customTasksEnded(
                        category.title,
                        MaterialLocalizations.of(context).formatShortMonthDay(category.endDate!),
                      ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  ArkActionButton(
                    action: ArkAction(
                      icon: Icons.check,
                      label: l.customTasksCompleteCategory,
                      tone: ArkTone.primary,
                      onPressed: () =>
                          CustomTasksScope.controller(context).setCategoryCompleted(category.id, isCompleted: true),
                    ),
                  ),
                  ArkActionButton(
                    action: ArkAction(
                      icon: Icons.event,
                      label: l.customTasksChangeDate,
                      onPressed: () => CustomTaskCategoryDialog.changeEndDate(context, category),
                    ),
                  ),
                  ArkActionButton(
                    action: ArkAction(
                      icon: Icons.delete_outline,
                      label: l.commonDelete,
                      tone: ArkTone.danger,
                      onPressed: () => CustomTaskCategoryDialog.delete(context, category, taskCount: taskCount),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// {@template custom_task_category_card}
/// Summary of a category in the panel; a tap selects it.
/// {@endtemplate}
class CustomTaskCategoryCard extends StatelessWidget {
  /// {@macro custom_task_category_card}
  const CustomTaskCategoryCard({
    required this.title,
    required this.tasks,
    required this.isSelected,
    required this.onTap,
    this.category,
    super.key,
  });

  final String title;
  final List<CustomTaskModel> tasks;

  /// `null` for the cards "All" and "No category".
  final CustomTaskCategoryModel? category;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final l = Localization.of(context);
    final completed = _completedOf(tasks);
    final next = tasks.where((task) => !task.isCompleted).firstOrNull;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: SizedBox(
        width: 210,
        child: Material(
          color: colors.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            side: BorderSide(color: isSelected ? colors.primary : colors.outlineVariant, width: isSelected ? 2 : 1),
          ),
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontFamily: arkFontFamily, fontSize: 16),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text('$completed / ${tasks.length}', style: const TextStyle(fontFamily: arkFontFamily)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  LinearProgressIndicator(value: tasks.isEmpty ? 0 : completed / tasks.length),
                  const SizedBox(height: 6),
                  Text(
                    next == null ? l.customTasksNothingToDo : l.customTasksNext(next.title),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
                  ),
                  if (category?.endDate != null) _EndDate(category!),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// {@template custom_task_category_tasks_card}
/// Category with its tasks, used in the grid.
/// {@endtemplate}
class CustomTaskCategoryTasksCard extends StatelessWidget {
  /// {@macro custom_task_category_tasks_card}
  const CustomTaskCategoryTasksCard({required this.category, required this.tasks, super.key});

  /// Unfinished tasks shown before "Show more", so one category does not push the others away.
  static const _maxVisible = 5;

  final CustomTaskCategoryModel category;
  final List<CustomTaskModel> tasks;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDue = EndDateStatus.of(category.endDate, DateTime.now()).isDue;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surfaceContainer,
          border: Border.all(color: isDue ? colors.error : colors.outlineVariant),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(13, 5, 13, 13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomTaskCategoryHeader(category: category, tasks: tasks),
              LinearProgressIndicator(value: tasks.isEmpty ? 0 : _completedOf(tasks) / tasks.length),
              const SizedBox(height: 12),
              CustomTaskEndDateBar(category: category, taskCount: tasks.length),
              CustomTaskList(tasks: tasks, maxVisible: _maxVisible),
            ],
          ),
        ),
      ),
    );
  }
}
