import 'package:daily_tasks/src/common/router/enum/routes.dart';
import 'package:localization/localization.dart' show Localization;
import 'package:material_ui/material_ui.dart';
import 'package:octopus/octopus.dart';
import 'package:ui/ui.dart';

/// {@template settings_button}
/// SettingsButton widget for navigating to the settings screen.
/// {@endtemplate}
class SettingsButton extends StatelessWidget {
  /// {@macro settings_button}
  const SettingsButton({super.key});

  @override
  Widget build(BuildContext context) => ArkNavSlot(
    icon: Icons.settings,
    tooltip: Localization.of(context).settingsTitle,
    onPressed: () => Octopus.of(context).push(Routes.settings),
  );
}
