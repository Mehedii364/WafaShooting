import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wafa_shooting/main.dart';

void main() {
  testWidgets('menu shows WAFA SHOOTING title and play button',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await tester.pumpWidget(const WafaShootingApp());
    await tester.pump();
    expect(find.text('WAFA SHOOTING'), findsOneWidget);
    expect(find.text('খেলা শুরু করো'), findsOneWidget);
  });
}
