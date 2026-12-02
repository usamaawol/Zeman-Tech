import 'package:flutter_test/flutter_test.dart';
import 'package:zeman_tech/main.dart';

void main() {
  testWidgets('ZemanTechApp smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ZemanTechApp());

    // Verify app title or home screen elements appear.
    expect(find.text('Zeman Tech'), findsWidgets);
  });
}
