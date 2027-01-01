import 'dart:ui' as ui;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intrak/account_access.dart';
import 'package:intrak/auth/auth_controller.dart';
import 'package:intrak/splash/splash_assets.dart';
import 'package:intrak/splash/splash_screen.dart';
import 'package:intrak/splash/splash_motion.dart';
import 'package:intrak/splash/graduate_loader.dart';
import 'package:intrak/startup/app_initializer.dart';

import 'auth_test_support.dart';

class ControlledStartup extends AppInitializer {
  @override
  Future<void> start() async {}
  void advance(double value, [StartupDestination? target]) {
    progress = value;
    destination = target;
    notifyListeners();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AuthController.instance = AuthController();
  });
  tearDown(() => AuthController.instance.dispose());

  test('initialization selects onboarding/login without a session', () async {
    final first = AppInitializer(configureAuth: () async {});
    final progress = <double>[];
    first.addListener(() => progress.add(first.progress));
    await first.start();
    expect(first.destination, StartupDestination.onboarding);
    expect(progress, [0, .25, .5, .75, 1]);
    first.dispose();
    SharedPreferences.setMockInitialValues({introKey: true});
    final returning = AppInitializer(configureAuth: () async {});
    await returning.start();
    expect(returning.destination, StartupDestination.login);
    returning.dispose();
  });
  for (final role in [AccountRole.student, AccountRole.administrator]) {
    test('startup verifies and routes authorized ${role.name}', () async {
      AuthController.instance.dispose();
      AuthController.instance = SignedInTestController(role);
      final startup = AppInitializer(configureAuth: () async {});
      await startup.start();
      expect(
        startup.destination,
        role == AccountRole.student
            ? StartupDestination.student
            : StartupDestination.administrator,
      );
      startup.dispose();
    });
  }
  test(
    'initialization failure offers retry without completing progress',
    () async {
      var fail = true;
      final startup = AppInitializer(
        configureAuth: () async {
          if (fail) throw StateError('offline');
        },
      );
      await startup.start();
      expect(startup.destination, isNull);
      expect(startup.error, isNotNull);
      expect(startup.progress, lessThan(1));
      fail = false;
      await startup.start();
      expect(startup.destination, StartupDestination.onboarding);
      startup.dispose();
    },
  );
  test('paper cleanup preserves green/gold channels', () {
    final data = Uint8List.fromList([
      250,
      250,
      250,
      255,
      0,
      120,
      80,
      255,
      255,
      195,
      15,
      255,
    ]);
    expect(clearLogoPaper(data), [
      0,
      0,
      0,
      0,
      0,
      120,
      80,
      255,
      255,
      195,
      15,
      255,
    ]);
  });

  Future<ui.Image> testLogo(WidgetTester tester) async =>
      (await tester.runAsync(() async {
        final recorder = ui.PictureRecorder();
        Canvas(recorder).drawRect(
          const Rect.fromLTWH(0, 0, 32, 32),
          Paint()..color = Colors.green,
        );
        final picture = recorder.endRecording();
        try {
          return await picture.toImage(32, 32);
        } finally {
          picture.dispose();
        }
      }))!;

  Future<void> mount(
    WidgetTester tester,
    ControlledStartup startup,
    ui.Image logo, {
    bool reduced = false,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: reduced),
          child: Splash(
            initializer: startup,
            logoLoader: () async => logo.clone(),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('reveal waits for initialization; bar does not fake completion', (
    tester,
  ) async {
    final logo = await testLogo(tester);
    final startup = ControlledStartup();
    await mount(tester, startup, logo);
    startup.advance(.5);
    await tester.pump();
    await tester.pump(const Duration(seconds: 5));
    expect(find.byType(Splash), findsOneWidget);
    expect(
      tester.widget<GraduateLoader>(find.byType(GraduateLoader)).progress,
      closeTo(.6, .001),
    );
    startup.advance(1, StartupDestination.login);
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    logo.dispose();
    startup.dispose();
  });

  testWidgets('completed startup still waits for the logo reveal', (
    tester,
  ) async {
    final logo = await testLogo(tester);
    final startup = ControlledStartup();
    await mount(tester, startup, logo);
    startup.advance(1, StartupDestination.onboarding);
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(Splash), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Your internship.\nIn one place.'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    logo.dispose();
    startup.dispose();
  });

  testWidgets('reduced motion is static and exits without artificial delay', (
    tester,
  ) async {
    final logo = await testLogo(tester);
    final startup = ControlledStartup();
    await mount(tester, startup, logo, reduced: true);
    startup.advance(.5);
    await tester.pump();
    expect(
      tester.widget<GraduateLoader>(find.byType(GraduateLoader)).reduced,
      isTrue,
    );
    expect(tester.binding.hasScheduledFrame, isFalse);
    startup.advance(1, StartupDestination.login);
    await tester.pump();
    await tester.pump();
    expect(find.text('Welcome back'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    logo.dispose();
    startup.dispose();
  });

  for (final hz in [60, 90, 120]) {
    testWidgets('$hz Hz uses elapsed time, not frame count', (tester) async {
      final logo = await testLogo(tester);
      final startup = ControlledStartup();
      await mount(tester, startup, logo);
      startup.advance(1);
      final tick = Duration(microseconds: (1000000 / hz).round());
      for (var i = 0; i < hz * 2; i++) {
        await tester.pump(tick);
      }
      final p = tester
          .widget<GraduateLoader>(find.byType(GraduateLoader))
          .progress;
      expect(p, closeTo(SplashMotion.track(2 / 3.7), .002));
      await tester.pumpWidget(const SizedBox());
      expect(tester.takeException(), isNull);
      logo.dispose();
      startup.dispose();
    });
  }
  testWidgets('small portrait, landscape, and tablet layouts fit', (
    tester,
  ) async {
    final logo = await testLogo(tester);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final size in [
      const Size(320, 568),
      const Size(844, 390),
      const Size(1024, 1366),
    ]) {
      tester.view.physicalSize = size;
      final startup = ControlledStartup();
      await mount(tester, startup, logo);
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      startup.dispose();
    }
    logo.dispose();
  });
}
