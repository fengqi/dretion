import 'package:flutter_test/flutter_test.dart';

import 'package:dretion_frontend/main.dart';

void main() {
  testWidgets('App renders without error', (WidgetTester tester) async {
    await tester.pumpWidget(const DretionApp());
    await tester.pump();
    expect(find.byType(DretionApp), findsOneWidget);
  });
}
