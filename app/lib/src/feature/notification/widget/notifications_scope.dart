import 'package:control/control.dart';
import 'package:daily_tasks/src/common/model/dependencies.dart';
import 'package:daily_tasks/src/feature/notification/controller/notification_settings_controller.dart';
import 'package:daily_tasks/src/feature/notification/model/notification_settings.dart';
import 'package:daily_tasks/src/feature/notification/widget/notification_request_dialog.dart';
import 'package:material_ui/material_ui.dart';

/// {@template notifications_scope}
/// NotificationsScope widget for managing notifications within the application.
/// {@endtemplate}
class NotificationsScope extends StatefulWidget {
  /// {@macro notifications_scope}
  const NotificationsScope({
    required this.child,
    super.key, // ignore: unused_element_parameter
  });

  /// The child widget
  final Widget child;

  /// Get the [NotificationSettingsController] instance.
  static NotificationSettingsController controllerOf(BuildContext context, {bool listen = true}) =>
      _InheritedNotifications.maybeOf(context, listen: listen)?.controller ??
      Dependencies.of(context).notificationSettingsController;

  /// Get the [NotificationSettings] instance.
  static NotificationSettings settingsOf(BuildContext context, {bool listen = true}) =>
      _InheritedNotifications.maybeOf(context, listen: listen)?.notificationSettings ??
      Dependencies.of(context).notificationSettingsController.state.notificationSettings;

  @override
  State<NotificationsScope> createState() => _NotificationsScopeState();
}

/// State for widget NotificationsScope.
class _NotificationsScopeState extends State<NotificationsScope> {
  late final NotificationSettingsController _notificationSettingsController;

  /* #region Lifecycle */
  @override
  void initState() {
    super.initState();
    _notificationSettingsController = Dependencies.of(context).notificationSettingsController
      ..checkNotificationPermissions();
  }

  @override
  void didUpdateWidget(covariant NotificationsScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Widget configuration changed
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The configuration of InheritedWidgets has changed
    // Also called after initState but before build
  }

  /* #endregion */

  @override
  Widget build(BuildContext context) => StateConsumer<NotificationSettingsController, NotificationSettingsState>(
    controller: _notificationSettingsController,
    listener: (context, controller, previous, current) {
      if (current.isIdle &&
          (current.notificationSettings.shouldRequestPermission != null &&
              current.notificationSettings.shouldRequestPermission!))
        NotificationRequestDialog.show(this.context);
    },
    builder: (context, state, child) => _InheritedNotifications(
      controller: _notificationSettingsController,
      notificationSettings: state.notificationSettings,
      child: widget.child,
    ),
  );
}

/// {@template notifications_scope}
/// _InheritedNotifications widget.
/// {@endtemplate}
class _InheritedNotifications extends InheritedWidget {
  /// {@macro notifications_scope}
  const _InheritedNotifications({
    required this.controller,
    required this.notificationSettings,
    required super.child,
    super.key, // ignore: unused_element_parameter
  });

  final NotificationSettingsController controller;
  final NotificationSettings notificationSettings;

  static _InheritedNotifications? maybeOf(BuildContext context, {bool listen = true}) => listen
      ? context.dependOnInheritedWidgetOfExactType<_InheritedNotifications>()
      : context.getInheritedWidgetOfExactType<_InheritedNotifications>();

  @override
  bool updateShouldNotify(covariant _InheritedNotifications oldWidget) =>
      !identical(oldWidget.notificationSettings, notificationSettings);
}
