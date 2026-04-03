import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bharat_pay_kit_example/main.dart';

void main() {
  testWidgets('BharatPayKit example app smoke test',
      (WidgetTester tester) async {
    await tester.pumpWidget(const BharatPayKitExampleApp());
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
