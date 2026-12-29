@TestOn('windows')
library;

import 'dart:io' as io;

import 'package:daily_tasks/src/feature/initialization/platform/notification_launch.dart';
import 'package:flutter_test/flutter_test.dart';

// Belongs to no application.
const _guid = '5e1f0c5a-7d0b-4c0e-9a53-0d7a1c0be7e5';
const _key = 'HKCU\\Software\\Classes\\CLSID\\{$_guid}';

void main() {
  tearDown(() => io.Process.runSync('reg', ['delete', _key, '/f']));

  test('registers the quoted path of the executable and replaces it after a move', () {
    String registered() => io.Process.runSync('reg', ['query', '$_key\\LocalServer32', '/ve']).stdout as String;

    registerNotificationLaunch(_guid, executable: r'C:\My Apps\daily_tasks.exe');
    expect(registered(), contains(r'REG_SZ    "C:\My Apps\daily_tasks.exe"'));

    registerNotificationLaunch(_guid, executable: r'D:\daily_tasks.exe');
    expect(registered(), contains(r'REG_SZ    "D:\daily_tasks.exe"'));
    expect(registered(), isNot(contains('My Apps')));
  });
}
