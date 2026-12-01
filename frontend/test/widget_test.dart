import 'package:flutter_test/flutter_test.dart';
import 'package:raastalink_frontend/main.dart';

void main() {
  testWidgets('RaastaLink smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const RaastaLinkApp());
    expect(find.text('RaastaLink'), findsWidgets);
  });
}