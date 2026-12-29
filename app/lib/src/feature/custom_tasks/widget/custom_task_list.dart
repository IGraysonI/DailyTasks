import 'package:daily_tasks/src/feature/custom_tasks/widget/custom_task_dialog.dart';
import 'package:daily_tasks/src/feature/custom_tasks/widget/custom_task_time.dart';
import 'package:daily_tasks/src/feature/custom_tasks/widget/custom_tasks_scope.dart';
import 'package:database/database.dart' show CustomTaskModel;
import 'package:localization/localization.dart' show Localization;
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart';

/// {@template custom_task_list}
/// Unfinished tasks followed by a collapsed section with the completed ones. It does not scroll itself.
/// {@endtemplate}
class CustomTaskList extends StatelessWidget {
  /// {@macro custom_task_list}
  const CustomTaskList({required this.tasks, this.maxVisible, super.key});

  /// Tasks to show.
  final List<CustomTaskModel> tasks;

  /// Number of unfinished tasks above the "Show more" section; `null` shows all.
  final int? maxVisible;

  Future<void> _deleteCompleted(BuildContext context, List<CustomTaskModel> completed) async {
    final controller = CustomTasksScope.controller(context);
    final l = Localization.of(context);
    final isConfirmed = await ArkConfirmDialog.show(
      context,
      title: l.customTasksDeleteCompleted,
      message: l.customTasksDeleteCompletedMessage(completed.length),
      confirmLabel: l.commonDelete,
      cancelLabel: l.commonCancel,
    );
    if (isConfirmed) controller.deleteTasks([for (final task in completed) task.id]);
  }

  @override
  Widget build(BuildContext context) {
    final l = Localization.of(context);
    final open = tasks.where((task) => !task.isCompleted).toList();
    final completed = tasks.where((task) => task.isCompleted).toList();
    final visible = maxVisible ?? open.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (tasks.isEmpty) ArkEmptyState(text: l.tasksEmpty),
        for (final task in open.take(visible)) _TaskRow(task, key: ValueKey(task.id)),
        if (open.length > visible)
          CustomTasksSection(
            title: l.customTasksShowMore(open.length - visible),
            children: [for (final task in open.skip(visible)) _TaskRow(task, key: ValueKey(task.id))],
          ),
        if (completed.isNotEmpty)
          CustomTasksSection(
            title: l.customTasksCompleted(completed.length),
            children: [
              for (final task in completed) _TaskRow(task, key: ValueKey(task.id)),
              Align(
                alignment: Alignment.centerRight,
                child: ArkActionButton(
                  action: ArkAction(
                    icon: Icons.delete_sweep_outlined,
                    label: l.customTasksDeleteCompleted,
                    tone: ArkTone.danger,
                    onPressed: () => _deleteCompleted(context, completed),
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

/// Task with a checkbox and a menu.
class _TaskRow extends StatelessWidget {
  const _TaskRow(this.task, {super.key});

  final CustomTaskModel task;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final l = Localization.of(context);
    void toggle() => CustomTasksScope.controller(context).toggleTask(task.id);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: colors.surfaceContainerLow,
        shape: RoundedRectangleBorder(side: BorderSide(color: colors.outlineVariant)),
        child: InkWell(
          onTap: toggle,
          child: Opacity(
            opacity: task.isCompleted ? .55 : 1,
            child: Row(
              children: [
                Checkbox(value: task.isCompleted, onChanged: (_) => toggle()),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          task.title,
                          style: TextStyle(
                            fontFamily: arkFontFamily,
                            fontSize: 16,
                            color: colors.onSurface,
                            decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                          ),
                        ),
                        if (task.description case final description?)
                          Text(
                            description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: colors.onSurfaceVariant, fontSize: 12),
                          ),
                        if (task.dueAt case final dueAt?)
                          Text(
                            formatTaskTime(context, dueAt),
                            style: TextStyle(
                              fontFamily: arkFontFamily,
                              fontSize: 13,
                              color: !task.isCompleted && !dueAt.isAfter(DateTime.now())
                                  ? colors.error
                                  : colors.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                PopupMenuButton<void>(
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      child: Text(l.commonEdit),
                      onTap: () => CustomTaskDialog.show(context, task: task),
                    ),
                    PopupMenuItem(
                      child: Text(l.commonDelete),
                      onTap: () => CustomTasksScope.controller(context).deleteTasks([task.id]),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// {@template custom_tasks_section}
/// Section that shows its [children] after a tap on the [title].
/// {@endtemplate}
class CustomTasksSection extends StatefulWidget {
  /// {@macro custom_tasks_section}
  const CustomTasksSection({required this.title, required this.children, super.key});

  /// Always visible title.
  final String title;

  /// Content of the open section.
  final List<Widget> children;

  @override
  State<CustomTasksSection> createState() => _CustomTasksSectionState();
}

class _CustomTasksSectionState extends State<CustomTasksSection> {
  bool _isOpen = false;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () => setState(() => _isOpen = !_isOpen),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Icon(_isOpen ? Icons.expand_more : Icons.chevron_right, size: 20),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(widget.title, style: const TextStyle(fontFamily: arkFontFamily, letterSpacing: .5)),
                ),
              ],
            ),
          ),
        ),
      ),
      if (_isOpen) ...widget.children,
    ],
  );
}
