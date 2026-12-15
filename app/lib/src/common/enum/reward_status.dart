/// {@template reward_status}
/// Status of a reward relative to the weights of the current tasks.
/// {@endtemplate}
enum RewardStatus {
  /// Goal is not reached yet but can be with the current tasks.
  active,

  /// Weight of the completed tasks reached the goal.
  completed,

  /// Total weight of all tasks is below the goal.
  unreachable;

  /// {@macro reward_status}
  static RewardStatus of({
    required int goalWeight,
    required int totalWeight,
    required int completedWeight,
  }) {
    if (completedWeight >= goalWeight) return RewardStatus.completed;
    if (totalWeight < goalWeight) return RewardStatus.unreachable;
    return RewardStatus.active;
  }
}
