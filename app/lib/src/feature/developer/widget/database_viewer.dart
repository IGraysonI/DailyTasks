import 'package:database/database.dart';
import 'package:material_ui/material_ui.dart';

/// {@template database_viewer}
/// Content of the [database] in the theme of the application.
/// {@endtemplate}
class DatabaseViewer extends StatelessWidget {
  /// {@macro database_viewer}
  const DatabaseViewer({required this.database, super.key});

  /// Database to show.
  final SqlDatabase database;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Theme(
      // The viewer draws its filter buttons in `secondary`, which is dark grey in the dark theme.
      data: theme.copyWith(colorScheme: colors.copyWith(secondary: colors.primary)),
      // drift_db_viewer still uses package:flutter/material, which does not see the theme of material_ui.
      // Remove the bridge once drift_db_viewer migrates to material_ui.
      // ignore: deprecated_member_use
      child: MaterialUiCompatibilityBridge(child: DriftDbViewer(database)),
    );
  }
}
