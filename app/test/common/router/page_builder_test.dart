import 'package:daily_tasks/src/common/router/page_builder.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:octopus/octopus.dart';

enum _Routes with OctopusRoute {
  first('first'),
  second('second');

  const _Routes(this.name);

  @override
  final String name;

  @override
  Widget builder(BuildContext context, OctopusState state, OctopusNode node) => Scaffold(body: Text(name));
}

void main() {
  testWidgets('a page transition on Android paints only the background of the application theme', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    final theme = ThemeData.dark();
    final state = OctopusState.fromNodes([for (final route in _Routes.values) route.node()]);
    Widget app(int pages) => MaterialApp(
      theme: theme,
      home: Builder(
        builder: (context) => Navigator(
          onDidRemovePage: (_) {},
          pages: [
            for (final route in _Routes.values.take(pages)) buildRouterPage(context, route, state, route.node()),
          ],
        ),
      ),
    );
    await tester.pumpWidget(app(2));
    await tester.pumpAndSettle();

    await tester.pumpWidget(app(1));
    final backgrounds = <Color>{};
    for (var frame = 0; frame < 20; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
      backgrounds.addAll([
        for (final box in tester.widgetList<ColoredBox>(find.byType(ColoredBox))) box.color.withValues(alpha: 1),
      ]);
    }
    await tester.pumpAndSettle();
    debugDefaultTargetPlatformOverride = null;

    expect(backgrounds, isNotEmpty);
    expect(backgrounds.where((color) => color.computeLuminance() > 0.5), isEmpty);
  });
}
