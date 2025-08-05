import 'package:flutter_test/flutter_test.dart';

import 'package:card_customization/main.dart';

void main() {
  testWidgets('Card customization app loads', (WidgetTester tester) async {
    await tester.pumpWidget(const CardCustomizationApp());

    expect(find.text('Customize Your Card'), findsOneWidget);
    expect(find.text('Save Card Design'), findsOneWidget);
  });
}
