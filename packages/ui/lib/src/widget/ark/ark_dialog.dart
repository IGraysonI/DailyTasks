import 'package:material_ui/material_ui.dart';
import 'package:ui/src/const/ark_font.dart';
import 'package:ui/src/widget/ark/ark_action_button.dart';

/// {@template ark_dialog}
/// Dialog frame: dark header with an accent marker and a close button, scrolling content and a row of actions.
/// {@endtemplate}
class ArkDialog extends StatelessWidget {
  /// {@macro ark_dialog}
  const ArkDialog({
    required this.title,
    required this.actions,
    required this.child,
    super.key,
  });

  /// Dialog title.
  final String title;

  /// Buttons under the content, the main one last.
  final List<ArkAction> actions;

  /// Dialog content; scrolls when it does not fit, for example above the keyboard.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Dialog(
      insetPadding: const EdgeInsets.all(24),
      clipBehavior: Clip.antiAlias,
      shape: BeveledRectangleBorder(
        side: BorderSide(color: colors.outlineVariant),
        borderRadius: const BorderRadius.only(topRight: Radius.circular(16)),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Header(title: title),
            Flexible(
              child: SingleChildScrollView(padding: const EdgeInsets.all(20), child: child),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Wrap(
                alignment: WrapAlignment.end,
                spacing: 12,
                runSpacing: 8,
                children: [for (final action in actions) ArkActionButton(action: action)],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ColoredBox(
      color: colors.secondary,
      child: Row(
        children: [
          const SizedBox(width: 20),
          SizedBox(
            width: 4,
            height: 22,
            child: ColoredBox(color: colors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                title.toUpperCase(),
                style: TextStyle(
                  fontFamily: arkFontFamily,
                  color: colors.onSecondary,
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 1,
                ),
              ),
            ),
          ),
          // The ink of the button is painted on a Material; the header color would hide the one of the dialog.
          Material(
            type: MaterialType.transparency,
            child: IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close),
              color: colors.onSecondary,
              tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
    );
  }
}
