import 'dart:io' as io;

import 'package:ffi/ffi.dart';
import 'package:win32/win32.dart';

/// Tell Windows to start [executable] when the user taps a notification while the application is closed.
///
/// The notification plugin registers [guid] for taps, but not the program that belongs to it. The entry is written for
/// the current user on every start, so it follows the application to another folder after one start by hand.
/// Throws a [WindowsException] when the registry cannot be written.
void registerNotificationLaunch(String guid, {String? executable}) => using((arena) {
  // Quoted, because the path may contain spaces and Windows appends an argument to it.
  final command = arena.pcwstr('"${executable ?? io.Platform.resolvedExecutable}"');
  final result = RegSetKeyValue(
    HKEY_CURRENT_USER,
    arena.pcwstr('Software\\Classes\\CLSID\\{$guid}\\LocalServer32'),
    null,
    REG_SZ,
    command,
    // With the terminating zero.
    command.byteLength + 2,
  );
  if (result != ERROR_SUCCESS) throw WindowsException(result.toHRESULT());
});
