import 'package:material_ui/material_ui.dart';
import 'package:ui/src/const/ark_font.dart';

/// Height of [ArkRewardCard] including its label.
const arkRewardCardHeight = 108.0;

/// Width of [ArkRewardCard] in a horizontal list.
const arkRewardCardWidth = 264.0;

// TODO: Keep one reward status enum: this one or the domain `RewardStatus`
// (app/lib/src/common/enum/reward_status.dart). They duplicate each other and are
// mapped by `RewardStatusExtension.toArk()`.
/// Status of a reward.
enum ArkRewardStatus {
  /// Goal is not reached yet but can be.
  active,

  /// Goal is reached.
  completed,

  /// Goal cannot be reached with the current tasks.
  unreachable,
}

/// {@template ark_reward_card}
/// Reward card with a "reward set" label above it.
/// {@endtemplate}
class ArkRewardCard extends StatelessWidget {
  /// {@macro ark_reward_card}
  const ArkRewardCard({
    required this.label,
    required this.title,
    required this.goal,
    required this.progress,
    required this.status,
    this.description,
    this.menu,
    this.completedLabel = 'Completed',
    this.unreachableLabel = 'Unreachable',
    this.weightUnitLabel = 'WT',
    super.key,
  });

  /// Small label above the card.
  final String label;

  /// Reward title.
  final String title;

  /// Reward description.
  final String? description;

  /// Goal weight.
  final int goal;

  /// Current completed weight.
  final int progress;

  /// Reward status.
  final ArkRewardStatus status;

  /// Trailing menu button.
  final Widget? menu;

  /// Stamp text of a completed reward.
  final String completedLabel;

  /// Stamp text of an unreachable reward.
  final String unreachableLabel;

  /// Short unit under the goal weight.
  final String weightUnitLabel;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isActive = status == ArkRewardStatus.active;
    final foreground = isActive ? colors.onSecondary : colors.onSurface;
    final description = this.description;
    return SizedBox(
      height: arkRewardCardHeight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                label,
                style: TextStyle(
                  fontFamily: arkFontFamily,
                  color: colors.onSurfaceVariant,
                  fontSize: 11,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(width: 4),
              Icon(Icons.arrow_drop_down, size: 16, color: colors.primary),
            ],
          ),
          const SizedBox(height: 2),
          Expanded(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: isActive ? colors.secondary : colors.surfaceContainerHighest,
                boxShadow: isActive
                    ? const [BoxShadow(color: Color(0x40000000), blurRadius: 4, offset: Offset(0, 2))]
                    : null,
              ),
              child: Stack(
                children: [
                  if (status == ArkRewardStatus.unreachable)
                    Positioned.fill(child: CustomPaint(painter: _HatchPainter(colors.error.withValues(alpha: .25)))),
                  Row(
                    children: [
                      Expanded(
                        child: Opacity(
                          opacity: status == ArkRewardStatus.completed ? .45 : 1,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(10, 8, 0, 8),
                            child: Row(
                              children: [
                                _GoalBadge(goal: goal, unit: weightUnitLabel, isActive: isActive),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: foreground,
                                          fontFamily: arkFontFamily,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      if (description != null && description.isNotEmpty)
                                        Text(
                                          description,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(color: foreground.withValues(alpha: .7), fontSize: 12),
                                        ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${progress.clamp(0, goal)} / $goal',
                                        style: TextStyle(
                                          color: isActive ? colors.primary : foreground,
                                          fontFamily: arkFontFamily,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 1,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (menu != null)
                        IconTheme(
                          data: IconThemeData(color: foreground),
                          child: menu!,
                        ),
                    ],
                  ),
                  if (status != ArkRewardStatus.active)
                    Positioned(
                      left: 74,
                      top: 0,
                      bottom: 0,
                      child: Center(
                        child: _Stamp(
                          text: status == ArkRewardStatus.completed ? completedLabel : unreachableLabel,
                          color: status == ArkRewardStatus.completed ? colors.secondary : colors.error,
                          textColor: colors.onSecondary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GoalBadge extends StatelessWidget {
  const _GoalBadge({required this.goal, required this.unit, required this.isActive});

  final int goal;
  final String unit;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SizedBox.square(
      dimension: 52,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isActive ? colors.surfaceContainerLow : colors.outlineVariant,
          border: Border.all(color: isActive ? colors.primary : colors.onSurfaceVariant, width: 3),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$goal',
                style: TextStyle(
                  fontFamily: arkFontFamily,
                  color: colors.onSurface,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  height: 1,
                ),
              ),
              Text(
                unit,
                style: TextStyle(
                  fontFamily: arkFontFamily,
                  color: colors.onSurfaceVariant,
                  fontSize: 9,
                  letterSpacing: 1,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Stamp extends StatelessWidget {
  const _Stamp({required this.text, required this.color, required this.textColor});

  final String text;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      child: Text(
        text,
        style: TextStyle(fontFamily: arkFontFamily, color: textColor, fontSize: 18, fontWeight: FontWeight.w500),
      ),
    ),
  );
}

class _HatchPainter extends CustomPainter {
  const _HatchPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 6;
    canvas.clipRect(Offset.zero & size);
    for (var x = -size.height; x < size.width; x += 16) {
      canvas.drawLine(Offset(x, size.height), Offset(x + size.height, 0), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _HatchPainter oldDelegate) => oldDelegate.color != color;
}
