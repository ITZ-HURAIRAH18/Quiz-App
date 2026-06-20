import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ai_quiz_master/main.dart';

void main() {
  testWidgets('App renders smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: AIQuizMasterApp()));
    expect(find.byType(AIQuizMasterApp), findsOneWidget);
  });
}
