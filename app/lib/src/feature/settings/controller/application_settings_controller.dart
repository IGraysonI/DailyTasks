import 'dart:ui' show Locale;

import 'package:control/control.dart';
import 'package:daily_tasks/src/common/controller/state_base.dart';
import 'package:daily_tasks/src/feature/settings/data/application_settings_repository.dart';
import 'package:daily_tasks/src/feature/settings/model/application_settings.dart';
import 'package:daily_tasks/src/feature/settings/model/application_theme.dart';
import 'package:flutter/foundation.dart';

part 'application_settings_state.dart';

/// {@template application_settings_controller}
/// A [Controller] that manages the application settings.
/// {@endtemplate}
final class ApplicationSettingsController extends StateController<ApplicationSettingsState>
    with SequentialControllerHandler {
  /// {@macro application_settings_controller}
  ApplicationSettingsController({
    required ApplicationSettingsRepository applicationSettingsRepository,
    super.initialState = const ApplicationSettingsState.idle(),
  }) : _applicationSettingsRepository = applicationSettingsRepository;

  final ApplicationSettingsRepository _applicationSettingsRepository;

  /// Store the given values; values that are not given stay unchanged.
  /// The values are merged into the settings current when the operation runs, so queued updates do not overwrite
  /// each other.
  void updateApplicationSettings({
    ApplicationTheme? applicationTheme,
    Locale? locale,
    double? textScale,
  }) => handle(
    () async {
      setState(
        ApplicationSettingsState.processing(
          applicationSettings: state.applicationSettings,
          message: 'Updating settings',
        ),
      );
      final applicationSettings = (state.applicationSettings ?? const ApplicationSettings()).copyWith(
        applicationTheme: applicationTheme,
        locale: locale,
        textScale: textScale,
      );

      await _applicationSettingsRepository.setApplicationSettings(applicationSettings);
      setState(
        ApplicationSettingsState.idle(
          applicationSettings: applicationSettings,
          message: 'Settings updated',
        ),
      );
    },
    error: (error, _) async => setState(
      ApplicationSettingsState.idle(
        applicationSettings: state.applicationSettings,
        error: kDebugMode ? 'Failed to update settings: $error' : 'Failed to update settings',
        message: 'Failed to update settings',
      ),
    ),
  );

  /// Forget the chosen language, so the application follows the device language again.
  void followDeviceLanguage() => handle(
    () async {
      setState(
        ApplicationSettingsState.processing(
          applicationSettings: state.applicationSettings,
          message: 'Following the device language',
        ),
      );
      final applicationSettings = (state.applicationSettings ?? const ApplicationSettings()).withoutLocale();
      await _applicationSettingsRepository.removeLocale();
      setState(
        ApplicationSettingsState.idle(
          applicationSettings: applicationSettings,
          message: 'Settings updated',
        ),
      );
    },
    error: (error, _) async => setState(
      ApplicationSettingsState.idle(
        applicationSettings: state.applicationSettings,
        error: kDebugMode ? 'Failed to update settings: $error' : 'Failed to update settings',
        message: 'Failed to update settings',
      ),
    ),
  );
}
