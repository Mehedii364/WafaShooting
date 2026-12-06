import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wafa_shooting/main.dart';

void main() {
  testWidgets('games hub shows WAFA GAMES and ten games',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await tester.pumpWidget(const WafaShootingApp());
    await tester.pump();
    expect(find.text('WAFA GAMES'), findsOneWidget);
    expect(find.text('WAFA Shooting'), findsOneWidget);
    expect(find.text('সাপের খেলা'), findsOneWidget);
    expect(find.text('ইট ভাঙা'), findsOneWidget);
    expect(find.text('তারা ধরো'), findsOneWidget);
    expect(find.text('উড়ন্ত পাখি'), findsOneWidget);
    expect(find.text('মেমোরি ম্যাচ'), findsOneWidget);
    expect(find.text('নিশানা'), findsOneWidget);
    expect(find.text('রেসিং'), findsOneWidget);
    expect(find.text('২০৪৮'), findsOneWidget);
    expect(find.text('টিক ট্যাক টো'), findsOneWidget);
  });
}
