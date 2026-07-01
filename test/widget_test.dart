import 'package:flutter_test/flutter_test.dart';
import 'package:agriscore/main.dart';

void main() {
  testWidgets('AgriScore app renders login screen', (WidgetTester tester) async {
    await tester.pumpWidget(const AgriScoreApp());
    expect(find.text('Connexion'), findsOneWidget);
  });
}
