import 'package:daily_tasks/src/common/model/dependencies.dart';
import 'package:daily_tasks/src/feature/custom_tasks/controller/custom_tasks_controller.dart';
import 'package:flutter/widgets.dart';

/// {@template custom_tasks_scope}
/// CustomTasksScope provides the [CustomTasksController] and owns its lifecycle.
/// {@endtemplate}
class CustomTasksScope extends StatefulWidget {
  /// {@macro custom_tasks_scope}
  const CustomTasksScope({required this.child, super.key});

  /// The widget below this widget in the tree.
  final Widget child;

  /// Get the [CustomTasksController] instance; its state is listened to with a `StateConsumer`.
  static CustomTasksController controller(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_InheritedCustomTasks>()?.controller ??
      Dependencies.of(context).customTasksController;

  @override
  State<CustomTasksScope> createState() => _CustomTasksScopeState();
}

class _CustomTasksScopeState extends State<CustomTasksScope> {
  late final CustomTasksController _controller = Dependencies.of(context).customTasksController;

  @override
  void initState() {
    super.initState();
    _controller.fetch();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _InheritedCustomTasks(controller: _controller, child: widget.child);
}

class _InheritedCustomTasks extends InheritedWidget {
  const _InheritedCustomTasks({required this.controller, required super.child});

  final CustomTasksController controller;

  @override
  bool updateShouldNotify(_InheritedCustomTasks oldWidget) => !identical(controller, oldWidget.controller);
}
