import 'dart:ui' show Locale;

import 'package:daily_tasks/src/feature/settings/data/application_settings_datasource.dart';
import 'package:daily_tasks/src/feature/settings/model/application_settings.dart';
import 'package:daily_tasks/src/feature/settings/model/application_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences sharedPreferences;
  late ApplicationSettingsDatasource datasource;

  Future<void> createDatasource([Map<String, Object> initialValues = const {}]) async {
    SharedPreferences.setMockInitialValues(initialValues);
    sharedPreferences = await SharedPreferences.getInstance();
    datasource = ApplicationSettingsDatasourceImpl(sharedPreferences);
  }

  setUp(createDatasource);

  group('ApplicationSettingsDatasource', () {
    test('returns null when nothing is stored', () async {
      expect(await datasource.getApplicationSettings(), isNull);
    });

    test('stores and reads all settings', () async {
      const settings = ApplicationSettings(
        applicationTheme: ApplicationTheme(themeMode: ThemeMode.dark),
        locale: Locale('ru', 'RU'),
        textScale: 1.2,
        resetDailyTasksOnNewDayStart: false,
        resetWeeklyTasksOnNewWeekStart: true,
      );

      await datasource.setApplicationSettings(settings);

      expect(await datasource.getApplicationSettings(), settings);
    });

    test('reads partially stored settings and leaves the rest null', () async {
      await datasource.setApplicationSettings(const ApplicationSettings(resetDailyTasksOnNewDayStart: false));

      final settings = await datasource.getApplicationSettings();
      expect(settings?.resetDailyTasksOnNewDayStart, isFalse);
      expect(settings?.applicationTheme, isNull);
      expect(settings?.locale, isNull);
      expect(settings?.textScale, isNull);
      expect(settings?.resetWeeklyTasksOnNewWeekStart, isNull);
    });

    test('removeLocale forgets the language and keeps the other settings', () async {
      await datasource.setApplicationSettings(const ApplicationSettings(locale: Locale('ru', 'RU'), textScale: 1.5));

      await datasource.removeLocale();

      final settings = await datasource.getApplicationSettings();
      expect(settings?.locale, isNull);
      expect(settings?.textScale, 1.5);
    });

    test('keeps stored values that the new settings leave null', () async {
      await datasource.setApplicationSettings(const ApplicationSettings(textScale: 1.5));

      await datasource.setApplicationSettings(
        const ApplicationSettings(applicationTheme: ApplicationTheme(themeMode: ThemeMode.light)),
      );

      final settings = await datasource.getApplicationSettings();
      expect(settings?.textScale, 1.5);
      expect(settings?.applicationTheme?.themeMode, ThemeMode.light);
    });

    test('removes the legacy seed color when a theme is stored', () async {
      await createDatasource({'settings.seedColor': 0xFF0000FF});

      await datasource.setApplicationSettings(
        const ApplicationSettings(applicationTheme: ApplicationTheme(themeMode: ThemeMode.dark)),
      );

      expect(sharedPreferences.containsKey('settings.seedColor'), isFalse);
    });
  });
}
