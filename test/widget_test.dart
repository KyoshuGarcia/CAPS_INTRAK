import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intrak/main.dart';
import 'package:intrak/shared/ui.dart';
import 'package:intrak/student/student_dashboard.dart';
import 'package:intrak/student/student_view.dart';
import 'package:intrak/account_access.dart';
import 'package:intrak/auth/auth_controller.dart';
import 'package:intrak/splash/splash_assets.dart';

import 'auth_test_support.dart';

void main() {
  late AuthServerFixture server;
  setUp(() {
    server = AuthServerFixture();
    AuthController.instance = AuthController(server.client);
  });
  tearDown(() async {
    AuthController.instance.dispose();
    await server.client.dispose();
  });
  Future<void> launch(WidgetTester tester, {bool returning = false}) async {
    SharedPreferences.setMockInitialValues({introKey: returning});
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final logo = await tester.runAsync(loadIntrakLogo);
    addTearDown(() => logo!.dispose());
    await tester.pumpWidget(
      Builder(
        builder: (context) => MaterialApp(
          theme: (const MyApp().build(context) as MaterialApp).theme,
          home: Splash(logoLoader: () async => logo!.clone()),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String label) async {
    final target = find.text(label).last;
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  testWidgets('welcome, registration and student preview are connected', (
    tester,
  ) async {
    await launch(tester);
    expect(find.text('Your internship.\nIn one place.'), findsOneWidget);
    await tap(tester, 'Get started');
    for (final entry in {
      'Full name': 'Alex Garcia',
      'Student ID': 'A25-01-01234',
      'Program': 'BSIT',
      'Year & section': '3A',
      'School email': 'alex@vsu.edu.ph',
      'Password': AuthServerFixture.validPassword,
      'Confirm password': AuthServerFixture.validPassword,
    }.entries) {
      final field = find.descendant(
        of: find.widgetWithText(LabeledField, entry.key),
        matching: find.byType(TextFormField),
      );
      await tester.ensureVisible(field);
      await tester.enterText(field, entry.value);
    }
    await tester.ensureVisible(find.byType(CheckboxListTile));
    await tester.tap(find.byType(CheckboxListTile));
    await tap(tester, 'Create account');
    expect(find.text('Check your email'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), '123456');
    await tap(tester, 'Verify email');
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('sample123'), findsNothing);
    expect((await SharedPreferences.getInstance()).getBool(introKey), isTrue);
    await tester.enterText(
      find.byType(TextFormField).last,
      AuthServerFixture.validPassword,
    );
    await tap(tester, 'Sign in');
    expect(find.byType(StudentDashboard), findsOneWidget);
    await tap(tester, 'Attendance');
    expect(find.text('Recent attendance'), findsOneWidget);
    await tap(tester, 'Profile');
    expect(find.text('Alex Garcia'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tap(tester, 'Sign out');
    await tester.enterText(
      find.byType(TextFormField).first,
      'alex@test.invalid',
    );
    await tester.enterText(
      find.byType(TextFormField).last,
      AuthServerFixture.validPassword,
    );
    await tap(tester, 'Sign in');
    expect(find.byType(StudentDashboard), findsOneWidget);
  });

  testWidgets('returning users see sign-in field validation', (tester) async {
    await launch(tester, returning: true);
    await tap(tester, 'Sign in');
    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);
  });

  for (final width in [320.0, 390.0]) {
    testWidgets('all student views fit a $width wide mobile screen', (
      tester,
    ) async {
      AuthController.instance.dispose();
      AuthController.instance = SignedInTestController(AccountRole.student);
      tester.view.physicalSize = Size(width, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      for (final view in StudentView.values) {
        await tester.pumpWidget(
          MaterialApp(
            home: StudentDashboard(key: ValueKey(view), initialView: view),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          tester.takeException(),
          isNull,
          reason: '${view.name} at $width',
        );
        final list = find.byType(ListView).first;
        await tester.drag(list, const Offset(0, -1800));
        await tester.pumpAndSettle();
        expect(
          tester.takeException(),
          isNull,
          reason: '${view.name} scrolled at $width',
        );
      }
    });
  }
}
