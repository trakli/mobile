import 'package:flutter_test/flutter_test.dart';
import 'package:trakli/gen/translations/codegen_loader.g.dart';
import 'package:trakli/presentation/plans/plans_screen.dart';

void main() {
  test('a plan interval is shown through the app translations', () {
    expect(planIntervalKey('month'), LocaleKeys.intervalMonth);
    expect(planIntervalKey('year'), LocaleKeys.intervalYear);
  });

  test('an interval the app does not know is shown as sent', () {
    expect(planIntervalKey('week'), isNull);
    expect(planIntervalLabel('week'), 'week');
  });
}
