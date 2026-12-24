import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui/ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the license of the bundled font is on the license page', () async {
    registerArkFontLicense();

    final licenses = await LicenseRegistry.licenses.where((entry) => entry.packages.contains('Oswald')).toList();

    expect(licenses.single.paragraphs.map((paragraph) => paragraph.text).join(' '), contains('SIL Open Font License'));
  });
}
