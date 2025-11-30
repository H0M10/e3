// Test básico de la aplicación Paquexpress
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:e3/main.dart';

void main() {
  testWidgets('App should build without errors', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const PaquexpressApp());

    // Verify the app starts correctly
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
