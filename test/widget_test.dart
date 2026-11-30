// Basic smoke test for the TEENIGHT app.

import 'package:flutter_test/flutter_test.dart';

import 'package:mobilefe/main.dart';

void main() {
  testWidgets('shows app title', (WidgetTester tester) async {
    await tester.pumpWidget(const TeenightApp());
    await tester.pumpAndSettle();

    expect(find.text('TEENIGHT'), findsWidgets);
  });
}
