// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:hospital_app/main.dart';
import 'package:hospital_app/services/preferences_service.dart';

void main() {
  testWidgets('App loads with preferences service', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefsService = await PreferencesService.init();

    await tester.pumpWidget(MyApp(prefsService: prefsService));
    await tester.pumpAndSettle();

    expect(find.text('دليل معهد الكبد القومي'), findsOneWidget);
  });
}
