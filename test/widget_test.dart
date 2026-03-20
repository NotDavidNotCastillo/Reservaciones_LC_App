import 'package:flutter_test/flutter_test.dart';
import 'package:rlc_app/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ReservacionesApp());
    expect(find.text('Reservaciones'), findsWidgets);
  });
}
