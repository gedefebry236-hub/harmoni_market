import 'package:flutter_test/flutter_test.dart';
import 'package:harmoni_market/main.dart';

void main() {
  testWidgets('HarmoniMarketApp renders title', (WidgetTester tester) async {
    await tester.pumpWidget(const HarmoniMarketApp());

    expect(find.text('Harmoni Market'), findsOneWidget);
    expect(find.text('HM'), findsOneWidget);
  });
}
