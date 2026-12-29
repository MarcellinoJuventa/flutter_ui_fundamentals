import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ui_fundamentals/main.dart';

void main() {
  testWidgets('KosFinder renders LoginPage with student identity', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const KosFinderApp(initialLoggedIn: false));
    await tester.pumpAndSettle();

    expect(find.text('Login KosFinder'), findsOneWidget);
    expect(
      find.text('2415051060 - Marcellino Juventa Kurniantara'),
      findsOneWidget,
    );
  });
}
