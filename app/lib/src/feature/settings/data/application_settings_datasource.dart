import 'dart:ui';

import 'package:daily_tasks/src/common/util/persisted_entry.dart';
import 'package:daily_tasks/src/feature/settings/data/theme_mode_codec.dart';
import 'package:daily_tasks/src/feature/settings/model/application_settings.dart';
import 'package:daily_tasks/src/feature/settings/model/application_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// {@template app_settings_datasource}
/// [ApplicationSettingsDatasource] sets and gets app settings.
/// {@endtemplate}
abstract interface class ApplicationSettingsDatasource {
  /// Set app settings
  Future<void> setApplicationSettings(ApplicationSettings appSettings);

  /// Load [ApplicationSettings] from the source of truth.
  Future<ApplicationSettings?> getApplicationSettings();

  /// Remove the chosen language, so the application follows the device language.
  /// [setApplicationSettings] keeps stored values that the new settings leave `null`, so it cannot do this.
  Future<void> removeLocale();
}

/// {@macro app_settings_datasource}
final class ApplicationSettingsDatasourceImpl implements ApplicationSettingsDatasource {
  /// {@macro app_settings_datasource}
  ApplicationSettingsDatasourceImpl(this.sharedPreferences);

  /// The instance of [SharedPreferences] used to read and write values.
  final SharedPreferences sharedPreferences;

  late final _applicationSettings = AppSettingsPersistedEntry(
    sharedPreferences: sharedPreferences,
    key: 'settings',
  );

  @override
  Future<ApplicationSettings?> getApplicationSettings() => _applicationSettings.read();

  @override
  Future<void> setApplicationSettings(ApplicationSettings applicationSettings) =>
      _applicationSettings.set(applicationSettings);

  @override
  Future<void> removeLocale() => _applicationSettings.removeLocale();
}

/// Persisted entry for [ApplicationSettings]
class AppSettingsPersistedEntry extends SharedPreferencesEntry<ApplicationSettings> {
  /// Create [AppSettingsPersistedEntry]
  AppSettingsPersistedEntry({
    required super.sharedPreferences,
    required super.key,
  });

  late final _themeMode = StringPreferencesEntry(
    sharedPreferences: sharedPreferences,
    key: '$key.themeMode',
  );

  // The seed color is no longer used; the entry is kept only to remove values stored by older versions.
  late final _legacyThemeSeedColor = IntPreferencesEntry(
    sharedPreferences: sharedPreferences,
    key: '$key.seedColor',
  );

  late final _localeLanguageCode = StringPreferencesEntry(
    sharedPreferences: sharedPreferences,
    key: '$key.locale.languageCode',
  );

  late final _localeCountryCode = StringPreferencesEntry(
    sharedPreferences: sharedPreferences,
    key: '$key.locale.countryCode',
  );

  late final _textScale = DoublePreferencesEntry(
    sharedPreferences: sharedPreferences,
    key: '$key.textScale',
  );

  late final _resetDailyTasksOnNewDayStart = BoolPreferencesEntry(
    sharedPreferences: sharedPreferences,
    key: '$key.resetDailyTasksOnNewDayStart',
  );

  late final _resetWeeklyTasksOnNewWeekStart = BoolPreferencesEntry(
    sharedPreferences: sharedPreferences,
    key: '$key.resetWeeklyTasksOnNewWeekStart',
  );

  @override
  Future<ApplicationSettings?> read() async {
    final themeModeFuture = _themeMode.read();
    final localeLanguageCodeFuture = _localeLanguageCode.read();
    final countryCodeFuture = _localeCountryCode.read();
    final textScale = await _textScale.read();
    final resetDailyTasksOnNewDayStart = await _resetDailyTasksOnNewDayStart.read();
    final resetWeeklyTasksOnNewWeekStart = await _resetWeeklyTasksOnNewWeekStart.read();
    final themeMode = await themeModeFuture;
    final languageCode = await localeLanguageCodeFuture;
    final countryCode = await countryCodeFuture;
    if (themeMode == null &&
        languageCode == null &&
        textScale == null &&
        countryCode == null &&
        resetDailyTasksOnNewDayStart == null &&
        resetWeeklyTasksOnNewWeekStart == null) {
      return null;
    }
    ApplicationTheme? applicationTheme;
    if (themeMode != null) {
      applicationTheme = ApplicationTheme(themeMode: const ThemeModeCodec().decode(themeMode));
    }
    Locale? applicationLocale;
    if (languageCode != null) applicationLocale = Locale(languageCode, countryCode);
    return ApplicationSettings(
      applicationTheme: applicationTheme,
      locale: applicationLocale,
      textScale: textScale,
      resetDailyTasksOnNewDayStart: resetDailyTasksOnNewDayStart,
      resetWeeklyTasksOnNewWeekStart: resetWeeklyTasksOnNewWeekStart,
    );
  }

  @override
  Future<void> remove() async => await (
    _themeMode.remove(),
    _legacyThemeSeedColor.remove(),
    _localeLanguageCode.remove(),
    _localeCountryCode.remove(),
    _textScale.remove(),
    _resetDailyTasksOnNewDayStart.remove(),
    _resetWeeklyTasksOnNewWeekStart.remove(),
  ).wait;

  /// Remove the stored language.
  Future<void> removeLocale() async => await (_localeLanguageCode.remove(), _localeCountryCode.remove()).wait;

  @override
  Future<void> set(ApplicationSettings value) async {
    if (value.applicationTheme != null) {
      await (
        _themeMode.set(const ThemeModeCodec().encode(value.applicationTheme!.themeMode)),
        _legacyThemeSeedColor.remove(),
      ).wait;
    }
    if (value.locale != null) {
      await (
        _localeLanguageCode.set(value.locale!.languageCode),
        _localeCountryCode.set(value.locale!.countryCode ?? ''),
      ).wait;
    }
    if (value.textScale != null) await _textScale.set(value.textScale!);
    if (value.resetDailyTasksOnNewDayStart != null) {
      await _resetDailyTasksOnNewDayStart.set(value.resetDailyTasksOnNewDayStart!);
    }
    if (value.resetWeeklyTasksOnNewWeekStart != null) {
      await _resetWeeklyTasksOnNewWeekStart.set(value.resetWeeklyTasksOnNewWeekStart!);
    }
  }
}
