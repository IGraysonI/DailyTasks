import 'package:daily_tasks/src/common/router/enum/home_tab.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('HomeTab.fromArguments', () {
    test('returns the tab the arguments name', () {
      expect(HomeTab.fromArguments({HomeTab.argument: 'weekly'}), HomeTab.weekly);
      expect(HomeTab.fromArguments({HomeTab.argument: 'daily'}), HomeTab.daily);
    });

    test('returns the daily tab without a tab argument or for an unknown one', () {
      expect(HomeTab.fromArguments({}), HomeTab.daily);
      expect(HomeTab.fromArguments({HomeTab.argument: 'monthly'}), HomeTab.daily);
    });
  });
}
