import 'package:material_ui/material_ui.dart';
import 'package:ui/src/widget/ark/ark_action_button.dart';

/// {@template ark_confirm_dialog}
/// Confirmation dialog for destructive actions.
/// {@endtemplate}
class ArkConfirmDialog extends StatelessWidget {
  /// {@macro ark_confirm_dialog}
  const ArkConfirmDialog({
    required this.title,
    required this.message,
    required this.confirmLabel,
    this.cancelLabel = 'Cancel',
    super.key,
  });

  /// Shows the dialog and resolves to `true` only when the action is confirmed.
  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
    String cancelLabel = 'Cancel',
  }) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => ArkConfirmDialog(
          title: title,
          message: message,
          confirmLabel: confirmLabel,
          cancelLabel: cancelLabel,
        ),
      ) ??
      false;

  /// Dialog title.
  final String title;

  /// Description of the consequences.
  final String message;

  /// Label of the confirming (destructive) action.
  final String confirmLabel;

  /// Label of the cancelling action.
  final String cancelLabel;

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(title),
    content: Text(message),
    actions: [
      ArkActionButton(
        action: ArkAction(
          icon: Icons.close,
          label: cancelLabel,
          onPressed: () => Navigator.of(context).pop(false),
        ),
      ),
      ArkActionButton(
        action: ArkAction(
          icon: Icons.delete_forever_outlined,
          label: confirmLabel,
          tone: ArkTone.danger,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ),
    ],
  );
}
