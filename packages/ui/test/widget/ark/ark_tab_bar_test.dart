import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui/ui.dart';

void main() {
  testWidgets('ArkTabBar marks the new tab as soon as a swipe passes the middle', (tester) async {
    final controller = TabController(length: 2, vsync: tester);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              ArkTabBar(
                controller: controller,
                items: const [
                  ArkTabItem(label: 'First', icon: Icons.today),
                  ArkTabItem(label: 'Second', icon: Icons.date_range),
                ],
              ),
              Expanded(
                child: TabBarView(controller: controller, children: const [SizedBox.expand(), SizedBox.expand()]),
              ),
            ],
          ),
        ),
      ),
    );
    Color? textColor(String label) => tester.widget<Text>(find.text(label)).style?.color;
    final active = textColor('First');
    final inactive = textColor('Second');
    expect(active, isNot(inactive));

    // The finger is still down, so the controller has not changed its index yet.
    final gesture = await tester.startGesture(tester.getCenter(find.byType(TabBarView)));
    await gesture.moveBy(const Offset(-30, 0));
    await gesture.moveBy(const Offset(-500, 0));
    await tester.pump();

    expect(controller.index, 0);
    expect(textColor('Second'), active);
    expect(textColor('First'), inactive);

    await gesture.up();
    await tester.pumpAndSettle();
    expect(controller.index, 1);
  });
}
