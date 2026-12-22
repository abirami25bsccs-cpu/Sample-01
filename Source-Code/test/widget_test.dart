import 'package:aquapet/app.dart';
import 'package:aquapet/services/aquapet_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('AquapetApp renders dashboard shell', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final repo = await AquapetRepository.create();

    await tester.pumpWidget(AquapetApp(repository: repo));
    await tester.pumpAndSettle();

    expect(find.text('Aquapet'), findsWidgets);
    expect(find.text('Dashboard'), findsWidgets);
    expect(find.text('Parameters'), findsWidgets);
    expect(find.text('Schedules'), findsWidgets);
    expect(find.text('Compatibility'), findsWidgets);
    expect(find.text('Living Room Community'), findsWidgets);
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}