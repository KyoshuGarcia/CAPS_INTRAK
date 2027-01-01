import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intrak/admin.dart';
import 'package:intrak/account_access.dart';
import 'package:intrak/auth/auth_controller.dart';

import 'auth_test_support.dart';

void main() {
  setUp(
    () => AuthController.instance = SignedInTestController(
      AccountRole.administrator,
    ),
  );
  tearDown(() => AuthController.instance.dispose());
  Future<void> launchDashboard(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: AdminDashboard()));
    await tester.pumpAndSettle();
  }

  testWidgets('deployment filters and adding a deployment work', (
    tester,
  ) async {
    await launchDashboard(tester);
    await tester.tap(find.text('Deployments').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Completed'));
    await tester.pumpAndSettle();
    expect(find.text('VSU ICT Center'), findsOneWidget);
    expect(find.text('TechSolutions Inc.'), findsNothing);

    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add Deployment'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'New Host');
    await tester.enterText(find.byType(TextFormField).at(1), '5');
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    expect(find.text('New Host'), findsOneWidget);
    expect(find.text('5 Interns · Pending'), findsOneWidget);
  });

  testWidgets('user category search remains available', (tester) async {
    await launchDashboard(tester);
    await tester.tap(find.text('Users').last);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Faculty');
    await tester.pumpAndSettle();

    expect(find.text('Faculty Coordinators'), findsOneWidget);
    expect(find.text('Students / Interns'), findsNothing);
  });
}
