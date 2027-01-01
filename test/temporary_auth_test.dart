import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intrak/auth/auth_controller.dart';
import 'package:intrak/auth/temporary_auth_controller.dart';
import 'package:intrak/account_access.dart';
import 'package:intrak/admin.dart';
import 'package:intrak/student/auth_pages.dart';
import 'package:intrak/student/student_dashboard.dart';

void main() {
  test(
    'wrong and mixed credentials fail; logout clears preview access',
    () async {
      final auth = TemporaryAuthController();
      addTearDown(auth.dispose);
      for (final credentials in [
        ('Admin1', '1234'),
        ('24-1-00507', '12345'),
        ('', ''),
      ]) {
        await expectLater(
          auth.signIn(credentials.$1, credentials.$2),
          throwsA(isA<AccessFailure>()),
        );
        expect(auth.identity, isNull);
      }
      await auth.signIn('24-1-00507', '1234');
      await auth.refreshAccess();
      expect(auth.identity?.studentId, '24-1-00507');
      await auth.signOut();
      expect(auth.identity, isNull);
    },
  );

  for (final credentials in [('Admin1', '12345'), ('24-1-00507', '1234')]) {
    testWidgets('${credentials.$1} signs in to its role dashboard', (
      tester,
    ) async {
      final previous = AuthController.instance;
      final auth = TemporaryAuthController();
      AuthController.instance = auth;
      addTearDown(() {
        AuthController.instance = previous;
        auth.dispose();
      });
      await tester.pumpWidget(
        const MaterialApp(home: StudentAuth(register: false)),
      );
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), credentials.$1);
      await tester.enterText(fields.at(1), credentials.$2);
      final button = find.widgetWithText(FilledButton, 'Sign in');
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
      final admin = credentials.$1 == 'Admin1';
      expect(
        auth.identity?.role,
        admin ? AccountRole.administrator : AccountRole.student,
      );
      expect(
        find.byType(admin ? AdminDashboard : StudentDashboard),
        findsOneWidget,
      );
      expect(
        find.byType(admin ? StudentDashboard : AdminDashboard),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
