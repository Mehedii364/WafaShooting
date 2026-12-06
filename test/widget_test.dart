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
    for (final title in <String>[
      'উড়ন্ত পাখি',
      'মেমোরি ম্যাচ',
      'নিশানা',
      'রেসিং',
      '২০৪৮',
      'টিক ট্যাক টো',
    ]) {
      await tester.scrollUntilVisible(find.text(title), 120);
      await tester.pump();
      expect(find.text(title), findsOneWidget);
    }
  });
}
