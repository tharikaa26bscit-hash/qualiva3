import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qualiva/app.dart';
import 'package:qualiva/screens/eligibility_checker_screen.dart';
import 'package:qualiva/screens/home_shell.dart';
import 'package:qualiva/services/qualiva_store.dart';

void main() {
  testWidgets('Bottom navigation switches between Home, Services, Activities, Profile',
      (WidgetTester tester) async {
    final QualivaStore store = QualivaStore();
    await tester.pumpWidget(MaterialApp(home: HomeShell(store: store)));

    expect(find.text('Government Services'), findsWidgets);

    await tester.tap(find.text('Services'));
    await tester.pumpAndSettle();
    expect(find.text('Income Certificate'), findsOneWidget);

    await tester.tap(find.text('Activities'));
    await tester.pumpAndSettle();
    expect(find.text('Awareness Quiz'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Account Settings'), findsOneWidget);
  });

  testWidgets('Eligibility checker validates input and displays results',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: EligibilityCheckerScreen()),
    );

    await tester.tap(find.text('Check Eligibility'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Results ('), findsOneWidget);
    expect(find.text('Public Health Insurance Card'), findsOneWidget);
  });

  testWidgets('QualivaApp launches on SplashScreen', (WidgetTester tester) async {
    await tester.pumpWidget(const QualivaApp());
    expect(find.text('Qualiva'), findsOneWidget);
  });
}
