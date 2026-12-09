import 'package:daily_tasks/src/common/router/enum/routes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:octopus/octopus.dart';
import 'package:ui/ui.dart';

/// {@template developer_button}
/// DeveloperButton widget for navigating to the developer screen.
/// {@endtemplate}
class DeveloperButton extends StatelessWidget {
  /// {@macro developer_button}
  const DeveloperButton({super.key});

  @override
  Widget build(BuildContext context) => ArkNavSlot(
    icon: Icons.developer_mode,
    tooltip: 'Developer Button',
    onPressed: () => Octopus.of(context).push(Routes.developer),
  );
}
