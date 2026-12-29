/// Kind of a change in a controller; the user sees a message for the kind that failed.
enum ChangeKind {
  /// Reading the data.
  load,

  /// Creating or changing something.
  save,

  /// Deleting something.
  delete,
}
