import 'package:flutter_test/flutter_test.dart';
import 'package:ruang_rasa/main.dart';

void main() {
  testWidgets('RuangRasa splash screen renders title', (tester) async {
    await tester.pumpWidget(const RuangRasaApp());
    expect(find.text('RuangRasa'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
  });
}
