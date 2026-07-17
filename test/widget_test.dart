import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nekopaws/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  testWidgets('NekoPaws app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: NekoPawsApp(),
      ),
    );
    // Verify app starts without crashing
    expect(find.byType(MaterialApp), findsNothing); // MaterialApp.router used
    expect(find.byType(ProviderScope), findsOneWidget);
  });
}
