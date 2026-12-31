/// {@template task_cycle}
/// Cycle in which tasks are active: tasks are reset at the start of each cycle.
/// {@endtemplate}
enum TaskCycle {
  /// A day, from 00:00.
  daily,

  /// A week, from Monday 00:00.
  weekly,
}
