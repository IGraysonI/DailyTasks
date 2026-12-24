import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';
import 'package:ui/src/const/ark_font.dart';

/// Narrowest segment width at which the bar is still drawn segmented.
const _minSegmentWidth = 10.0;

/// {@template segmented_linear_progress_indicator}
/// A linear progress indicator that is segmented into multiple parts for easier visualization.
///
/// When [maxValue] is too large for the segments to stay readable in the available width,
/// the bar is drawn continuously with a marker at every reward goal.
/// {@endtemplate}
class SegmentedLinearProgressIndicator extends StatelessWidget {
  /// {@macro segmented_linear_progress_indicator}
  const SegmentedLinearProgressIndicator({
    required this.maxValue,
    required this.currentValue,
    this.filledColor,
    this.emptyColor,
    this.rewardColor,
    this.rewardSegments,
    this.height = 20,
    super.key,
  });

  /// The maximum value of the progress indicator.
  final int maxValue;

  /// The current value of the progress indicator.
  final int currentValue;

  /// The color of the filled segments. Defaults to [ColorScheme.primary].
  final Color? filledColor;

  /// The color of the empty segments. Defaults to [ColorScheme.surfaceContainerHighest].
  final Color? emptyColor;

  /// The color of the reward segment borders. Defaults to [ColorScheme.tertiary].
  final Color? rewardColor;

  /// List of reward segments that would be marked on the progress indicator.
  final List<int>? rewardSegments;

  /// Height of the bar.
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _ProgressPainter(
          maxValue: maxValue,
          currentValue: currentValue,
          rewardSegments: rewardSegments ?? const <int>[],
          filledColor: filledColor ?? colors.primary,
          emptyColor: emptyColor ?? colors.surfaceContainerHighest,
          rewardColor: rewardColor ?? colors.tertiary,
          onFilledColor: colors.onPrimary,
          onEmptyColor: colors.onSurface,
        ),
      ),
    );
  }
}

class _ProgressPainter extends CustomPainter {
  const _ProgressPainter({
    required this.maxValue,
    required this.currentValue,
    required this.rewardSegments,
    required this.filledColor,
    required this.emptyColor,
    required this.rewardColor,
    required this.onFilledColor,
    required this.onEmptyColor,
  });

  final int maxValue;
  final int currentValue;
  final List<int> rewardSegments;
  final Color filledColor;
  final Color emptyColor;
  final Color rewardColor;
  final Color onFilledColor;
  final Color onEmptyColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (maxValue <= 0 || size.width <= 0) return;
    final segmentWidth = size.width / maxValue;
    if (segmentWidth >= _minSegmentWidth) {
      _paintSegmented(canvas, size, segmentWidth);
    } else {
      _paintContinuous(canvas, size);
    }
  }

  /// Parallelogram spanning [left]..[right] with the bar's slant.
  Path _parallelogram(double left, double right, double height, double slant) => Path()
    ..moveTo(left, height)
    ..lineTo(left + slant, 0)
    ..lineTo(right, 0)
    ..lineTo(right - slant, height)
    ..close();

  void _paintSegmented(Canvas canvas, Size size, double segmentWidth) {
    final slant = segmentWidth * .2;
    final rewardPaint = Paint()
      ..color = rewardColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    for (var index = 0; index < maxValue; index++) {
      final isFilled = index < currentValue;
      final left = index * segmentWidth;
      final path = _parallelogram(left, left + segmentWidth, size.height, slant);
      canvas.drawPath(path, Paint()..color = isFilled ? filledColor : emptyColor);
      final rewardsInSegment = rewardSegments.where((segment) => segment == index + 1).length;
      if (rewardsInSegment == 0) continue;
      canvas.drawPath(path, rewardPaint);
      if (rewardsInSegment > 1) {
        _paintLabel(
          canvas,
          '$rewardsInSegment',
          Offset(left + segmentWidth / 2, size.height / 2),
          isFilled ? onFilledColor : onEmptyColor,
          size.height,
        );
      }
    }
  }

  void _paintContinuous(Canvas canvas, Size size) {
    final slant = size.height * .5;
    canvas.drawPath(_parallelogram(0, size.width, size.height, slant), Paint()..color = emptyColor);
    final progress = (currentValue / maxValue).clamp(0.0, 1.0);
    if (progress > 0) {
      canvas
        ..save()
        ..clipRect(Rect.fromLTWH(0, 0, size.width * progress, size.height))
        ..drawPath(_parallelogram(0, size.width, size.height, slant), Paint()..color = filledColor)
        ..restore();
    }
    final markerPaint = Paint()
      ..color = rewardColor
      ..strokeWidth = 3;
    for (final goal in rewardSegments.toSet()) {
      if (goal <= 0 || goal > maxValue) continue;
      final x = size.width * goal / maxValue;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), markerPaint);
    }
  }

  void _paintLabel(Canvas canvas, String text, Offset center, Color color, double height) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: arkFontFamily,
          color: color,
          fontSize: height * .65,
          fontWeight: FontWeight.bold,
          height: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, center - Offset(painter.width / 2, painter.height / 2));
  }

  @override
  bool shouldRepaint(covariant _ProgressPainter oldDelegate) =>
      oldDelegate.maxValue != maxValue ||
      oldDelegate.currentValue != currentValue ||
      !listEquals(oldDelegate.rewardSegments, rewardSegments) ||
      oldDelegate.filledColor != filledColor ||
      oldDelegate.emptyColor != emptyColor ||
      oldDelegate.rewardColor != rewardColor ||
      oldDelegate.onFilledColor != onFilledColor ||
      oldDelegate.onEmptyColor != onEmptyColor;
}
