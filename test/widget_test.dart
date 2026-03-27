import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:howmuch/main.dart';

void main() {
  testWidgets('App loads setup screen smoke test', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(MyApp(prefs: prefs));
    expect(find.text('Welcome to HowMuch!'), findsOneWidget);
    expect(find.text('Start Tracking'), findsOneWidget);
  });
}