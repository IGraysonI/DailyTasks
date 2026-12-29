import 'package:control/control.dart';
import 'package:daily_tasks/src/common/model/dependencies.dart';
import 'package:daily_tasks/src/common/router/enum/home_tab.dart';
import 'package:daily_tasks/src/feature/notification/controller/notification_settings_controller.dart';
import 'package:daily_tasks/src/feature/notification/enum/notification_target.dart';
import 'package:daily_tasks/src/feature/notification/model/notification_settings.dart';
import 'package:daily_tasks/src/feature/notification/widget/notification_request_dialog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:octopus/octopus.dart';
import 'package:platform_info/platform_info.dart';
import 'package:window_manager/window_manager.dart';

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

  /// Whether the platform currently allows the application to show notifications.
  static bool isPermissionGrantedOf(BuildContext context, {bool listen = true}) =>
      _InheritedNotifications.maybeOf(context, listen: listen)?.isPermissionGranted ??
      Dependencies.of(context).notificationSettingsController.state.isPermissionGranted;

  @override
  State<NotificationsScope> createState() => _NotificationsScopeState();
}

/// State for widget NotificationsScope.
class _NotificationsScopeState extends State<NotificationsScope> {
  late final NotificationSettingsController _notificationSettingsController;

  /// The user may change the permission in the system settings while the application is in the background.
  late final AppLifecycleListener _lifecycleListener;

  /// Whether the stored settings were requested; it happens once, after the first language report.
  bool _isStarted = false;

  /* #region Lifecycle */
  @override
  void initState() {
    super.initState();
    _notificationSettingsController = Dependencies.of(context).notificationSettingsController..listenToTaps();
    _lifecycleListener = AppLifecycleListener(onResume: _notificationSettingsController.refreshPermissionStatus);
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant NotificationsScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Widget configuration changed
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Called after initState and on every language change: a choice in the settings or a device language change.
    // The language is reported before the stored settings are loaded, so the first schedule already uses it.
    _notificationSettingsController.updateLocale(Localizations.localeOf(context));
    if (!_isStarted) {
      _isStarted = true;
      _notificationSettingsController.checkNotificationPermissions();
    }
  }

  /* #endregion */

  /// Return to the home screen, closing screens and dialogs above it, and select the tab of [target].
  /// On desktop the window comes to the front first, also when it is minimized.
  void _openTasks(NotificationTarget target) {
    final tab = switch (target) {
      NotificationTarget.daily => HomeTab.daily,
      NotificationTarget.weekly => HomeTab.weekly,
      NotificationTarget.custom => HomeTab.custom,
    };
    if (platform.desktop) windowManager.focus().ignore();
    final octopus = Octopus.instance;
    Future<void>(() async {
      await octopus.popAll();
      await octopus.setArguments((arguments) => arguments[HomeTab.argument] = tab.name);
    }).ignore();
  }

  @override
  Widget build(BuildContext context) => StateConsumer<NotificationSettingsController, NotificationSettingsState>(
    controller: _notificationSettingsController,
    listener: (context, controller, previous, current) {
      if (current.isIdle && current.shouldRequestPermission) NotificationRequestDialog.show(this.context);
      if (current.openTarget case final target?) _openTasks(target);
    },
    builder: (context, state, child) => _InheritedNotifications(
      controller: _notificationSettingsController,
      notificationSettings: state.notificationSettings,
      isPermissionGranted: state.isPermissionGranted,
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
    required this.isPermissionGranted,
    required super.child,
    super.key, // ignore: unused_element_parameter
  });

  final NotificationSettingsController controller;
  final NotificationSettings notificationSettings;
  final bool isPermissionGranted;

  static _InheritedNotifications? maybeOf(BuildContext context, {bool listen = true}) => listen
      ? context.dependOnInheritedWidgetOfExactType<_InheritedNotifications>()
      : context.getInheritedWidgetOfExactType<_InheritedNotifications>();

  @override
  bool updateShouldNotify(covariant _InheritedNotifications oldWidget) =>
      !identical(oldWidget.notificationSettings, notificationSettings) ||
      oldWidget.isPermissionGranted != isPermissionGranted;
}
