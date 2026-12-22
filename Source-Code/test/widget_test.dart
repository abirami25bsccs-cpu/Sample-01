import 'package:aquapet/app.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('AquapetApp renders shell', (WidgetTester tester) async {
    await tester.pumpWidget(const AquapetApp());
    expect(find.text('Aquapet'), findsOneWidget);
  });
}
