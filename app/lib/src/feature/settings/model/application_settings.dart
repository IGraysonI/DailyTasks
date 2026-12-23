// ignore_for_file: avoid_equals_and_hash_code_on_mutable_classes

import 'dart:ui' show Locale;

import 'package:daily_tasks/src/feature/settings/model/application_theme.dart';
import 'package:flutter/foundation.dart';

/// {@template app_settings}
/// Application settings
/// {@endtemplate}
class ApplicationSettings with Diagnosticable {
  /// {@macro app_settings}
  const ApplicationSettings({
    this.applicationTheme,
    this.locale,
    this.textScale,
    this.resetDailyTasksOnNewDayStart,
    this.resetWeeklyTasksOnNewWeekStart,
  });

  /// The default application settings.
  /// No locale: the application follows the device language, and Russian for languages it does not support.
  static const defaultSettings = ApplicationSettings(
    applicationTheme: ApplicationTheme.defaultTheme,
    textScale: 1,
    resetDailyTasksOnNewDayStart: true,
    resetWeeklyTasksOnNewWeekStart: true,
  );

  /// The theme of the app,
  final ApplicationTheme? applicationTheme;

  /// The language chosen by the user; `null` follows the device language.
  final Locale? locale;

  /// The text scale of the app.
  final double? textScale;

  /// Reset daily tasks on new day start.
  final bool? resetDailyTasksOnNewDayStart;

  /// Reset weekly tasks on new day start.
  final bool? resetWeeklyTasksOnNewWeekStart;

  /// Copy the [ApplicationSettings] with new values.
  ApplicationSettings copyWith({
    ApplicationTheme? applicationTheme,
    Locale? locale,
    double? textScale,
    bool? resetDailyTasksOnNewDayStart,
    bool? resetWeeklyTasksOnNewWeekStart,
  }) => ApplicationSettings(
    applicationTheme: applicationTheme ?? this.applicationTheme,
    locale: locale ?? this.locale,
    textScale: textScale ?? this.textScale,
    resetDailyTasksOnNewDayStart: resetDailyTasksOnNewDayStart ?? this.resetDailyTasksOnNewDayStart,
    resetWeeklyTasksOnNewWeekStart: resetWeeklyTasksOnNewWeekStart ?? this.resetWeeklyTasksOnNewWeekStart,
  );

  /// The same settings without a chosen language, so the application follows the device language.
  ApplicationSettings withoutLocale() => ApplicationSettings(
    applicationTheme: applicationTheme,
    textScale: textScale,
    resetDailyTasksOnNewDayStart: resetDailyTasksOnNewDayStart,
    resetWeeklyTasksOnNewWeekStart: resetWeeklyTasksOnNewWeekStart,
  );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ApplicationSettings &&
        other.applicationTheme == applicationTheme &&
        other.locale == locale &&
        other.textScale == textScale &&
        other.resetDailyTasksOnNewDayStart == resetDailyTasksOnNewDayStart &&
        other.resetWeeklyTasksOnNewWeekStart == resetWeeklyTasksOnNewWeekStart;
  }

  @override
  int get hashCode => Object.hash(
    applicationTheme,
    locale,
    textScale,
    resetDailyTasksOnNewDayStart,
    resetWeeklyTasksOnNewWeekStart,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    properties
      ..add(DiagnosticsProperty<ApplicationTheme>('appTheme', applicationTheme))
      ..add(DiagnosticsProperty<Locale>('locale', locale))
      ..add(DoubleProperty('textScale', textScale))
      ..add(DiagnosticsProperty<bool>('resetDailyTasksOnNewDayStart', resetDailyTasksOnNewDayStart))
      ..add(DiagnosticsProperty<bool>('resetWeeklyTasksOnNewWeekStart', resetWeeklyTasksOnNewWeekStart));
    super.debugFillProperties(properties);
  }
}
