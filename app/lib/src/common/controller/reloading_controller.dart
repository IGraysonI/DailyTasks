import 'package:control/control.dart';
import 'package:daily_tasks/src/common/controller/enum/change_kind.dart';
import 'package:daily_tasks/src/common/controller/state_base.dart';
import 'package:flutter/foundation.dart';

/// {@template reloading_controller}
/// Base of the controllers that change data in their repository and then load it again.
/// Changes are queued and run one after another.
/// {@endtemplate}
abstract base class ReloadingController<S extends StateBase<S>> extends StateController<S>
    with SequentialControllerHandler {
  /// {@macro reloading_controller}
  ReloadingController({required super.initialState});

  /// The current data in the processing state.
  @protected
  S processing(String message);

  /// The current data in the idle state, with [error] as the kind of change that failed.
  @protected
  S idle(String message, {ChangeKind? error});

  /// Read the data from the repository into an idle state.
  @protected
  Future<S> load(String message);

  /// Run [action] and load the result; after a failure the current data stays. [name] describes the action in the
  /// log, for example `delete daily task`; [kind] selects the message for the user.
  @protected
  void change(String name, Future<void> Function() action, {ChangeKind kind = ChangeKind.save}) {
    var current = kind;
    handle(
      () async {
        setState(processing('Started: $name'));
        await action();
        // The change is stored; from here on only loading can fail.
        current = ChangeKind.load;
        setState(await load('Finished: $name'));
      },
      name: name,
      error: (_, _) async => setState(idle('Failed to $name', error: current)),
    );
  }
}
