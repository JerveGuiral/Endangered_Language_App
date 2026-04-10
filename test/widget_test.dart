import 'package:flutter_test/flutter_test.dart';
import 'package:minna_lproc/main.dart';

void main() {
  testWidgets('App starts and displays title', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MinNaLProcApp());

    // Verify that the title is displayed.
    expect(find.text('Voices of Mindanao'), findsWidgets);
  });
}
