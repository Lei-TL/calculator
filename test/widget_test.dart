import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart';

import 'package:calculator/main.dart';

void main() {
  testWidgets('calculator basic operations', (WidgetTester tester) async {
    await tester.pumpWidget(const CalculatorApp());

    final displayFinder = find.byKey(const ValueKey('display'));
    expect(displayFinder, findsOneWidget);
    expect(tester.widget<Text>(displayFinder).data, '0');

    await tester.tap(find.byKey(const ValueKey('btn_1')));
    await tester.pump();
    expect(tester.widget<Text>(displayFinder).data, '1');

    await tester.tap(find.byKey(const ValueKey('btn_+')));
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey('btn_2')));
    await tester.pump();
    expect(tester.widget<Text>(displayFinder).data, '2');

    await tester.tap(find.byKey(const ValueKey('btn_=')));
    await tester.pump();
    expect(tester.widget<Text>(displayFinder).data, '3');
  });
}
