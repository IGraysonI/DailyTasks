import 'package:daily_tasks/src/common/enum/reward_status.dart';
import 'package:ui/ui.dart';

/// Maps the domain [RewardStatus] to the UI [ArkRewardStatus].
extension RewardStatusExtension on RewardStatus {
  /// [ArkRewardStatus] shown by the reward card.
  ArkRewardStatus toArk() => switch (this) {
    RewardStatus.active => ArkRewardStatus.active,
    RewardStatus.completed => ArkRewardStatus.completed,
    RewardStatus.unreachable => ArkRewardStatus.unreachable,
  };
}
