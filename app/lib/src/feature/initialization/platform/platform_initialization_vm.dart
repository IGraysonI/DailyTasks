import 'dart:io' as io;
import 'dart:ui' as ui;

import 'package:daily_tasks/src/feature/initialization/platform/notification_launch.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:l/l.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart' show Config;
import 'package:window_manager/window_manager.dart';

/// Initializes the platform-specific settings.
Future<void> $platformInitialization() =>
    io.Platform.isAndroid || io.Platform.isIOS ? _mobileInitialization() : _desktopInitialization();

/// Initializes the mobile platform-specific settings.
Future<void> _mobileInitialization() async {
  // Set the app to be full-screen (no buttons, bar or notifications on top).
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  // Set the preferred orientation of the app to landscape only.
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
}

Future<void> _desktopInitialization() async {
  // A debug build would register its own path and break the installed application.
  if (io.Platform.isWindows && kReleaseMode) {
    try {
      registerNotificationLaunch(Config.windowsGuid);
    } on Object catch (error, stackTrace) {
      l.w('Notifications cannot open the closed application: $error', stackTrace);
    }
  }
  final platform = ui.PlatformDispatcher.instance;
  // Must add this line.
  await windowManager.ensureInitialized();
  final windowOptions = WindowOptions(
    minimumSize: const Size(320, 480),
    size: const Size(960, 800),
    // maximumSize: const Size(1440, 1080),
    center: true,
    windowButtonVisibility: false,
    backgroundColor: platform.platformBrightness == Brightness.dark
        ? ThemeData.dark().colorScheme.surface
        : ThemeData.light().colorScheme.surface,
    skipTaskbar: false,
    titleBarStyle: TitleBarStyle.hidden,
    alwaysOnTop: false,
    fullScreen: false,
    title: 'Daily Tasks',
  );
  await windowManager.waitUntilReadyToShow(windowOptions, () async {
    if (io.Platform.isMacOS) await windowManager.setMovable(true);
    await windowManager.setMaximizable(true);
    await windowManager.show();
    await windowManager.focus();
  });
}
