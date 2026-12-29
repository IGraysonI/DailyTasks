import 'package:daily_tasks/src/common/controller/enum/change_kind.dart';
import 'package:localization/localization.dart';

/// Texts for a [ChangeKind].
extension ChangeKindExtension on ChangeKind {
  /// Message for the user that a change of this kind failed.
  String errorText(Localization l) => switch (this) {
    ChangeKind.load => l.errorLoad,
    ChangeKind.save => l.errorSave,
    ChangeKind.delete => l.errorDelete,
  };
}
