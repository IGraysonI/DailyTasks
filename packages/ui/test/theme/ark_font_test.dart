import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the bundled variable font renders its weights and Cyrillic', () async {
    final bytes = File('assets/fonts/Oswald.ttf').readAsBytesSync();
    await (FontLoader('Oswald')..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    double width(String text, FontWeight weight) {
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(fontFamily: 'Oswald', fontSize: 40, fontWeight: weight),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      addTearDown(painter.dispose);
      return painter.width;
    }

    for (final text in ['Tasks', 'Задачи']) {
      expect(width(text, FontWeight.w500), greaterThan(width(text, FontWeight.w400)));
      expect(width(text, FontWeight.w700), greaterThan(width(text, FontWeight.w500)));
    }
    // A font without Cyrillic falls back to square test glyphs, 40 px each.
    expect(width('Задачи', FontWeight.w400), lessThan(6 * 40 * .75));
  });
}
