import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:again_rewards/app/app.dart';

void main() {
  testWidgets('App launches successfully', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: AgainApp(),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(MaterialApp), findsWidgets);
  });
}
