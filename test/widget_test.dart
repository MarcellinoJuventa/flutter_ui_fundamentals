import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ui_fundamentals/main.dart';

void main() {
  testWidgets('Learning Dashboard loads student identity and courses', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('Learning Dashboard'), findsOneWidget);
    expect(find.text('NIM: 2415051060'), findsOneWidget);
    expect(find.text('Marcellino Juventa Kurniantara'), findsOneWidget);
    expect(find.text('Git & GitHub'), findsOneWidget);
  });
}
