// ignore_for_file: experimental_member_use

import 'package:daily_tasks/src/feature/notification/widget/notifications_scope.dart';
import 'package:localization/localization.dart' show Localization;
import 'package:material_ui/material_ui.dart';
import 'package:octopus/octopus.dart';
import 'package:ui/ui.dart';

/// {@template notification_request_dialog}
/// NotificationRequestDialog widget.
/// {@endtemplate}
class NotificationRequestDialog extends StatelessWidget {
  /// {@macro notification_request_dialog}
  const NotificationRequestDialog({
    super.key, // ignore: unused_element_parameter
  });

  static Future<void> show(BuildContext context) =>
      Octopus.instance.showDialog<void>((context) => const NotificationRequestDialog());

  @override
  Widget build(BuildContext context) {
    final l = Localization.of(context);
    return ArkDialog(
      title: l.notificationRequestTitle,
      actions: [
        ArkAction(
          icon: Icons.close,
          label: l.notificationRequestLater,
          onPressed: () => Navigator.of(context).pop(),
        ),
        ArkAction(
          icon: Icons.notifications_active_outlined,
          label: l.notificationRequestAllow,
          tone: ArkTone.primary,
          onPressed: () {
            NotificationsScope.controllerOf(context, listen: false).requestNotificationPermissions();
            Navigator.of(context).pop();
          },
        ),
      ],
      child: Text(l.notificationRequestMessage),
    );
  }
}
