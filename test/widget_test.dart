import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tripmate/widgets/widgets.dart';

void main() {
  testWidgets('BudgetRing shows 50% when half the budget is spent',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: BudgetRing(spent: 500, budget: 1000)),
    ));
    expect(find.text('50%'), findsOneWidget);
  });

  testWidgets('BudgetRing shows 120% when over budget', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: BudgetRing(spent: 1200, budget: 1000)),
    ));
    expect(find.text('120%'), findsOneWidget);
  });
}
