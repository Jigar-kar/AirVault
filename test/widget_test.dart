import 'package:air_vault/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('AirVault health screen renders', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump(const Duration(seconds: 11));

    expect(find.text('AirVault Services'), findsOneWidget);
    expect(find.text('Check Again'), findsOneWidget);
  });
}
