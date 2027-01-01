import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intrak/account_access.dart';
import 'package:intrak/auth/auth_controller.dart';
import 'package:intrak/admin.dart';
import 'package:intrak/student/student_dashboard.dart';

import 'auth_test_support.dart';

void main() {
  late AuthServerFixture server;
  late AuthController auth;
  setUp(() {
    server = AuthServerFixture();
    auth = AuthController(server.client);
    AuthController.instance = auth;
  });
  tearDown(() async {
    auth.dispose();
    await server.client.dispose();
  });

  test('wrong password never grants a dashboard identity', () async {
    await expectLater(
      auth.signIn('alex@test.invalid', 'wrong'),
      throwsA(anything),
    );
    expect(auth.identity, isNull);
    expect(
      server.requests.any((r) => r.url.path.contains('account_profiles')),
      isFalse,
    );
  });
  test('missing backend configuration cannot grant access', () async {
    final unconfigured = AuthController();
    await expectLater(
      unconfigured.signIn('admin@intrak.demo', 'anything'),
      throwsA(isA<AccessFailure>()),
    );
    expect(unconfigured.identity, isNull);
    unconfigured.dispose();
  });
  test('database role overrides user-editable admin metadata', () async {
    await auth.signIn('alex@test.invalid', AuthServerFixture.validPassword);
    expect(auth.identity!.role, AccountRole.student);
    await auth.signOut();
    expect(auth.identity, isNull);
    expect(server.client.auth.currentSession, isNull);
    server.role = 'administrator';
    await auth.signIn('alex@test.invalid', AuthServerFixture.validPassword);
    expect(auth.identity!.role, AccountRole.administrator);
  });
  for (final condition in [
    'unverified',
    'inactive',
    'missing role',
    'unknown role',
  ]) {
    test('$condition account is denied', () async {
      if (condition == 'unverified') server.verified = false;
      if (condition == 'inactive') server.active = false;
      if (condition == 'missing role') server.missingProfile = true;
      if (condition == 'unknown role') server.role = 'superadmin';
      await expectLater(
        auth.signIn('alex@test.invalid', AuthServerFixture.validPassword),
        throwsA(anything),
      );
      expect(auth.identity, isNull);
      expect(server.client.auth.currentSession, isNull);
    });
  }
  test(
    'registration passes password to provider and does not sign in',
    () async {
      await auth.register(
        email: 'Alex@Test.Invalid',
        password: AuthServerFixture.validPassword,
        profile: {'full_name': 'Alex Garcia'},
      );
      expect(server.signupBody!['email'], 'alex@test.invalid');
      expect(server.signupBody!['password'], AuthServerFixture.validPassword);
      expect((server.signupBody!['data'] as Map).containsKey('role'), isFalse);
      expect(auth.identity, isNull);
    },
  );
  test(
    'email verification and recovery never grant dashboard access',
    () async {
      await expectLater(
        auth.verifyEmail('alex@test.invalid', '000000'),
        throwsA(anything),
      );
      expect(auth.identity, isNull);
      await auth.verifyEmail('alex@test.invalid', '123456');
      expect(server.client.auth.currentSession, isNull);
      await auth.resetPassword(
        'alex@test.invalid',
        '123456',
        'new-password-for-test',
      );
      expect(auth.identity, isNull);
      expect(server.client.auth.currentSession, isNull);
      expect(
        server.requests.any(
          (r) => r.method == 'PUT' && r.body.contains('new-password-for-test'),
        ),
        isTrue,
      );
    },
  );
  testWidgets('direct dashboard routes are blocked without authentication', (
    tester,
  ) async {
    for (final page in [const AdminDashboard(), const StudentDashboard()]) {
      await tester.pumpWidget(MaterialApp(home: page));
      await tester.pumpAndSettle();
      expect(
        find.text('Sign in with an authorized account to continue.'),
        findsOneWidget,
      );
      expect(find.text('Verified internship hours'), findsNothing);
    }
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets('student cannot open admin; revocation locks student screen', (
    tester,
  ) async {
    await auth.signIn('alex@test.invalid', AuthServerFixture.validPassword);
    await tester.pumpWidget(const MaterialApp(home: AdminDashboard()));
    await tester.pumpAndSettle();
    expect(
      find.text('Sign in with an authorized account to continue.'),
      findsOneWidget,
    );
    await tester.pumpWidget(const MaterialApp(home: StudentDashboard()));
    await tester.pumpAndSettle();
    expect(find.text('Verified internship hours'), findsOneWidget);
    await auth.signOut();
    await tester.pumpAndSettle();
    expect(
      find.text('Sign in with an authorized account to continue.'),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox());
  });
}
