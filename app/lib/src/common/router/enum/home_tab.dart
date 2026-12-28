/// {@template home_tab}
/// Tabs of the home screen, selected through the router state argument [argument].
/// {@endtemplate}
enum HomeTab {
  /// Daily tasks and rewards.
  daily,

  /// Weekly tasks and rewards.
  weekly,

  /// Custom tasks and their categories.
  custom;

  /// Router state argument that holds the selected tab name.
  static const argument = 'tab';

  /// The tab named by the router state [arguments]; [daily] when none is named.
  static HomeTab fromArguments(Map<String, String> arguments) =>
      HomeTab.values.asNameMap()[arguments[argument]] ?? HomeTab.daily;
}
