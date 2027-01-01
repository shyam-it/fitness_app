import 'package:flutter_test/flutter_test.dart';
import 'package:fitness_app/main.dart';

void main() {
  testWidgets('FitnessApp smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const FitnessApp());

    // Verify that the initial Home screen text is shown.
    expect(find.text('Home Dashboard Screen'), findsOneWidget);
  });
}
