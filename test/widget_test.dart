import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wafa_shooting/main.dart';

void main() {
  testWidgets('games hub shows WAFA GAMES and four games',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await tester.pumpWidget(const WafaShootingApp());
    await tester.pump();
    expect(find.text('WAFA GAMES'), findsOneWidget);
    expect(find.text('WAFA Shooting'), findsOneWidget);
    expect(find.text('সাপের খেলা'), findsOneWidget);
    expect(find.text('ইট ভাঙা'), findsOneWidget);
    expect(find.text('তারা ধরো'), findsOneWidget);
  });
}
