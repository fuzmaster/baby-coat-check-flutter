import 'package:flutter_test/flutter_test.dart';

import 'package:baby_coat_check/main.dart';

void main() {
  testWidgets('renders Baby Coat Check essentials', (WidgetTester tester) async {
    await tester.pumpWidget(const BabyCoatCheckApp());

    expect(find.text('Baby Coat Check'), findsOneWidget);
    expect(find.text('Should baby wear a coat?'), findsOneWidget);
    expect(find.text('Child age'), findsOneWidget);
    expect(find.text('ZIP code'), findsOneWidget);
    expect(find.text('Check outfit'), findsOneWidget);
  });
}
