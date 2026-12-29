import 'package:control/control.dart';
import 'package:daily_tasks/src/common/controller/enum/change_kind.dart';
import 'package:daily_tasks/src/common/controller/state_base.dart';
import 'package:daily_tasks/src/common/extensions/change_kind_extension.dart';
import 'package:daily_tasks/src/common/util/snackbar_utils.dart';
import 'package:localization/localization.dart' hide GlobalCupertinoLocalizations, GlobalMaterialLocalizations;
import 'package:material_ui/material_ui.dart';

/// Utility for common state listener patterns.
final class StateListenerUtil {
  const StateListenerUtil._();

  /// Default state listener that handles errors by showing a snackbar.
  ///
  /// This listener:
  /// - Ignores processing states
  /// - Shows a snackbar when [next.error] is not null: the translated text of a [ChangeKind], other errors as they are
  ///
  /// Use this as the default listener for [StateConsumer] widgets:
  /// ```dart
  /// StateConsumer<MyController, MyState>(
  ///   controller: controller,
  ///   listener: StateListenerUtil.defaultStateListener,
  ///   builder: (context, state, child) => MyWidget(),
  /// )
  /// ```
  ///
  /// Works with any state that extends [StateBase].
  static void defaultStateListener<S extends StateController<StateType>, StateType extends StateBase<StateType>>(
    BuildContext context,
    S controller,
    StateType prev,
    StateType next,
  ) {
    if (next.isProcessing) return;
    final text = switch (next.error) {
      null => null,
      final ChangeKind kind => kind.errorText(Localization.of(context)),
      final error => '$error',
    };
    if (text != null) {
      SnackbarUtils.showSnackBar(
        context,
        SnackBar(
          content: Text(text, style: TextStyle(color: Theme.of(context).colorScheme.onError)),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }
}
