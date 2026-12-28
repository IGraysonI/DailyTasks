import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// {@template no_data_widget}
/// Universal no data widget for the application
/// {@endtemplate}
class NoDataWidget extends StatelessWidget {
  /// {@macro no_data_widget}
  const NoDataWidget({
    required this.text,
    this.showPic = true,
    this.showButton = true,
    this.onPressed,
    this.buttonText,
    super.key,
  });

  /// Primary text for the widget
  final String text;

  /// Show image in the widget
  final bool showPic;

  /// Show button in the widget
  final bool showButton;

  /// On button pressed callback. Only works if [showButton] is true
  final VoidCallback? onPressed;

  /// Button text. Only works if [showButton] is true
  final String? buttonText;

  /// Maximum size of the picture, so it stays proportionate on large screens.
  static const double _maxPictureSize = 320;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final theme = Theme.of(context);
      // Inside scrollables the height is unbounded, so fall back to the width.
      final shortestSide = constraints.maxHeight.isFinite
          ? math.min(constraints.maxWidth, constraints.maxHeight)
          : constraints.maxWidth;
      final pictureSize = (shortestSide * .6).clamp(0.0, _maxPictureSize);
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showPic)
            Padding(
              padding: const EdgeInsets.all(8),
              child: SizedBox.square(
                dimension: pictureSize,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: theme.colorScheme.primary.withValues(alpha: .1),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(pictureSize * .1),
                    child: Image.asset('packages/ui/assets/images/empty_data.png', fit: BoxFit.contain),
                  ),
                ),
              ),
            ),
          Text(text, textAlign: TextAlign.center, style: theme.textTheme.titleLarge),
          if (showButton)
            Padding(
              padding: const EdgeInsets.all(8),
              child: TextButton(
                onPressed: onPressed,
                child: Text(
                  buttonText ?? 'Try Again',
                  style: theme.textTheme.titleMedium!.copyWith(color: theme.colorScheme.primary),
                ),
              ),
            ),
        ],
      );
    },
  );
}
