import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intrak/main.dart';

void main() {
  Future<void> launch(WidgetTester tester, {bool returning = false}) async {
    SharedPreferences.setMockInitialValues({introKey: returning});
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MyApp());
    expect(find.byType(Splash), findsOneWidget);
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String title) async {
    final item = find.text(title).last;
    await tester.pumpAndSettle();
    await tester.ensureVisible(item);
    await tester.pumpAndSettle();
    await tester.tap(item);
    await tester.pumpAndSettle();
  }

  testWidgets(
    'First visit leads through the guide and registration into login',
    (tester) async {
      await launch(tester);
      expect(find.text('Track Your Internship'), findsOneWidget);
      await tap(tester, 'Next');
      await tap(tester, 'Next');
      await tap(tester, 'Get Started');
      await tap(tester, 'Faculty Coordinator');
      await tap(tester, 'Continue');
      expect(find.text('Role: Faculty Coordinator'), findsOneWidget);
      expect(find.text('Confirm password'), findsOneWidget);
      for (final entry in {
        'Full name': 'A Reyes',
        'Email address': 'intern@example.com',
        'Password': 'sample123',
        'Confirm password': 'sample123',
      }.entries) {
        await tester.enterText(find.byKey(ValueKey(entry.key)), entry.value);
      }
      await tap(tester, 'Create account');
      expect(find.text('Sign In'), findsWidgets);
      expect(find.text('intern@example.com'), findsOneWidget);
      expect(find.text('sample123'), findsNothing);
      expect((await SharedPreferences.getInstance()).getBool(introKey), isTrue);
    },
  );

  testWidgets('Returning visit opens login and validates empty fields', (
    tester,
  ) async {
    await launch(tester, returning: true);
    await tap(tester, 'Sign In');
    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);
  });
}
