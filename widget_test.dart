import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis/main.dart'; // 🔴 CHANGE to your app name

void main() {
  testWidgets('JARVIS app loads correctly', (WidgetTester tester) async {
    // Build the app
    await tester.pumpWidget(const JarvisApp());

    // Verify JARVIS title is shown
    expect(find.text('J A R V I S'), findsOneWidget);

    // Verify initial greeting text
    expect(
      find.textContaining('JARVIS'),
      findsOneWidget,
    );

    // Verify mic icon exists
    expect(find.byIcon(Icons.mic_none), findsOneWidget);
  });

  testWidgets('Mic button tap does not crash app',
      (WidgetTester tester) async {
    await tester.pumpWidget(const JarvisApp());

    // Tap the mic button
    await tester.tap(find.byIcon(Icons.mic_none));
    await tester.pump();

    // App should still be running
    expect(find.byType(Scaffold), findsOneWidget);
  });
}
