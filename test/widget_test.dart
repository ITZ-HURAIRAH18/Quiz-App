import 'package:flutter_test/flutter_test.dart';

import 'package:ai_quiz_master/main.dart';

void main() {
  testWidgets('App renders smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const AIQuizMasterApp());
    expect(find.byType(AIQuizMasterApp), findsOneWidget);
  });
}
