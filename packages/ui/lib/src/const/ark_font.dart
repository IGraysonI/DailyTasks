import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Font of headings, tabs, buttons, stamps and numbers. Descriptions and entered text keep the system font.
const arkFontFamily = 'packages/ui/Oswald';

/// Adds the license of the bundled font to the license page of the application.
void registerArkFontLicense() => LicenseRegistry.addLicense(() async* {
  yield LicenseEntryWithLineBreaks(const ['Oswald'], await rootBundle.loadString('packages/ui/assets/fonts/OFL.txt'));
});
