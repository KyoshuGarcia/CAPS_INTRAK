import 'package:flutter/material.dart';

import 'brand.dart';
import 'splash/splash_screen.dart';
import 'startup/app_initializer.dart';

export 'splash/splash_screen.dart' show Splash;
export 'startup/app_initializer.dart' show introKey;

// Paint the native/Flutter handoff immediately; startup work runs behind the splash.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.initializer});
  final AppInitializer? initializer;
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'INTRAK',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: paper,
      colorScheme: ColorScheme.fromSeed(seedColor: pine)
          .copyWith(primary: pine, surface: paper),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontSize: 28,
          height: 1.06,
          letterSpacing: -.7,
          fontWeight: FontWeight.w800,
          color: ink,
        ),
        bodyLarge: TextStyle(fontSize: 16, height: 1.5, color: muted),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: pine,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 54),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
    ),
    home: Splash(initializer: initializer),
  );
}
