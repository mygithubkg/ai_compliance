// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ai_compilance/main.dart';

void main() {
  testWidgets('Sentinel app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const SentinelApp());

    // Verify that the app loads with Dashboard screen
    expect(find.text('Command Center'), findsOneWidget);
    expect(find.text('Dashboard'), findsOneWidget);

    // Verify bottom navigation has all items
    expect(find.text('Auditor'), findsOneWidget);
    expect(find.text('Deepfake'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });
}
