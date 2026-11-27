import 'package:flutter_test/flutter_test.dart';
import 'package:duolingo_app/main.dart';

void main() {
  testWidgets('App loads home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const CodeDuolingoApp());
    expect(find.text('منصة البرمجة التفاعلية'), findsOneWidget);
  });
}
