import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'brand.dart';
import 'forms.dart';
import 'welcome.dart';

void main() => runApp(const MyApp());
const introKey = 'intro_seen_v2';

class MyApp extends StatelessWidget {
  const MyApp({super.key});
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
    home: const Splash(),
  );
}

class Splash extends StatefulWidget {
  const Splash({super.key});
  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> {
  @override
  void initState() {
    super.initState();
    _open();
  }

  Future<void> _open() async {
    final prefs = await SharedPreferences.getInstance();
    await Future<void>.delayed(const Duration(milliseconds: 1550));
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => prefs.getBool(introKey) == true
            ? const AccountPage(register: false)
            : const WelcomeGuide(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: pine,
    body: Center(
      child: TweenAnimationBuilder<double>(
        duration: Duration(
          milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 1000,
        ),
        tween: Tween(begin: 0, end: 1),
        curve: Curves.easeOutCubic,
        builder: (_, t, child) => Opacity(
          opacity: t,
          child: Transform.scale(scale: .84 + .16 * t, child: child),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(34),
              child: Image.asset(
                'assets/brand/intrak.jpg',
                width: 154,
                height: 154,
                semanticLabel: 'INTRAK',
              ),
            ),
            const SizedBox(height: 26),
            const Text(
              'Internship Management System',
              style: TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 45),
            const Text(
              'Plan. Track. Deliver.',
              style: TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 20),
            const Text('●  ●  ●', style: TextStyle(color: gold)),
          ],
        ),
      ),
    ),
  );
}

const lessons = [
  (
    'Placement',
    'Find your placement.',
    'Explore host training establishments, check their requirements, and follow your internship application.',
  ),
  (
    'Attendance',
    'Make your hours count.',
    'Record your time in and out. Follow your verified hours and see how many you still need.',
  ),
  (
    'Weekly reports',
    'Show your progress.',
    'Document your weekly accomplishments, review supervisor feedback, and build your internship portfolio.',
  ),
];

class Introduction extends StatefulWidget {
  const Introduction({super.key});
  @override
  State<Introduction> createState() => _IntroductionState();
}

class _IntroductionState extends State<Introduction> {
  int step = -1;
  bool leaving = false;
  Future<void> _finish(bool register) async {
    if (leaving) return;
    leaving = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(introKey, true);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => AccountPage(register: register)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final welcome = step < 0;
    return PopScope(
      canPop: welcome,
      onPopInvokedWithResult: (popped, result) {
        if (!popped && step >= 0) setState(() => step--);
      },
      child: PageBody(
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Brand(),
              TextButton(
                onPressed: () => _finish(welcome ? false : true),
                child: Text(welcome ? 'Log in' : 'Skip tutorial'),
              ),
            ],
          ),
          const SizedBox(height: 28),
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: AspectRatio(
              aspectRatio: 1.48,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CustomPaint(painter: TrailMap(welcome ? 0 : step)),
                  Positioned(
                    top: 16,
                    left: 16,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: const Color(0xff093a30),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.explore_outlined,
                              color: gold,
                              size: 16,
                            ),
                            const SizedBox(width: 7),
                            Text(
                              welcome ? 'Internship guide' : lessons[step].$1,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 30),
          if (!welcome) ...[
            Text(
              'Step ${step + 1} of 3',
              style: const TextStyle(color: muted, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),
          ],
          Text(
            welcome ? 'Your internship\nstarts here.' : lessons[step].$2,
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          const SizedBox(height: 12),
          Text(
            welcome
                ? 'Find a placement, track your hours, and keep your weekly accomplishments in one place.'
                : lessons[step].$3,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 28),
          if (!welcome) ...[
            Row(
              children: List.generate(
                3,
                (i) => Expanded(
                  child: Container(
                    height: 4,
                    margin: const EdgeInsets.only(right: 5),
                    decoration: BoxDecoration(
                      color: i <= step ? pine : const Color(0xffd7dfd7),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
          PrimaryAction(
            welcome
                ? 'Get started'
                : step == 2
                ? 'Create an account'
                : 'Continue',
            () {
              if (step == 2) {
                _finish(true);
              } else {
                setState(() => step++);
              }
            },
          ),
          if (!welcome)
            Center(
              child: TextButton(
                onPressed: () => setState(() => step--),
                child: const Text('Back'),
              ),
            ),
        ],
      ),
    );
  }
}
