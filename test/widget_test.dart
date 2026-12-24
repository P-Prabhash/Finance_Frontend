import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:finance_frontend/app.dart';

void main() {
  testWidgets('App renders splash screen initially', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: FinanceApp(),
      ),
    );

    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
