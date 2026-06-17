import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/main.dart';

void main() {
  testWidgets('Smoke test', (WidgetTester tester) async {
    // Basic test to verify the app builds
    await tester.pumpWidget(const EprApp());
    expect(find.byType(EprApp), findsOneWidget);
  });
}
