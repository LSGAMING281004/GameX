import 'package:flutter_test/flutter_test.dart';

import 'package:gamex/main.dart';

void main() {
  testWidgets('Offline Game Hub smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MultiGameApp());

    // Verify that the Home Screen is loaded with the App Bar title
    expect(find.text('Offline Game Hub'), findsOneWidget);
    
    // Verify that Tic-Tac-Toe is in the list
    expect(find.text('Tic-Tac-Toe'), findsOneWidget);
  });
}
