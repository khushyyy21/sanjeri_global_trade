import 'package:flutter_test/flutter_test.dart';
import 'package:sanjeri_global_trade/main.dart';

void main() {
  testWidgets('App loads smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const SanjeriGlobalTradeApp());
    expect(find.byType(SanjeriGlobalTradeApp), findsOneWidget);
  });
}
