import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:daily_tasks/src/feature/developer/widget/database_viewer.dart';
import 'package:daily_tasks/src/feature/settings/model/application_theme.dart';
import 'package:database/database.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
// The viewer reads the theme of Flutter's own Material library.
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as legacy show Scaffold, Theme;
import 'package:flutter_test/flutter_test.dart';
import 'package:localization/localization.dart' hide GlobalCupertinoLocalizations, GlobalMaterialLocalizations;
import 'package:material_ui/material_ui.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('the viewer uses the ${brightness.name} theme of the application', (tester) async {
      final theme = ApplicationTheme.defaultTheme.buildThemeData(brightness);
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('ru'),
          supportedLocales: Localization.supportedLocales,
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: theme,
          home: Dialog(child: DatabaseViewer(database: SqlDatabase.forTesting(NativeDatabase.memory()))),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('DailyTasks'), findsOneWidget);
      final colors = legacy.Theme.of(tester.element(find.byType(legacy.Scaffold))).colorScheme;
      expect(colors.brightness, brightness);
      expect(colors.surface, theme.colorScheme.surface);
      expect(colors.onSurface, theme.colorScheme.onSurface);
      expect(colors.secondary, theme.colorScheme.primary);
    });
  }
}
