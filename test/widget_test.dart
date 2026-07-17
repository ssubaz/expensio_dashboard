import 'package:flutter_test/flutter_test.dart';

import 'package:expensio_viewer/screens/home_screen.dart';
import 'package:flutter/material.dart';

void main() {
  testWidgets('Home screen shows Dashboard and Export actions', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Export'), findsOneWidget);
    expect(find.text('Add'), findsNothing);
    expect(find.text('Import'), findsNothing);
  });
}
