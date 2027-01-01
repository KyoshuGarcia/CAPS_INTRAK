import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../admin.dart';
import '../forms.dart';
import '../startup/app_initializer.dart';
import '../student/auth_pages.dart';
import '../student/student_dashboard.dart';
import 'animated_logo.dart';
import 'graduate_loader.dart';
import 'splash_motion.dart';
import 'splash_assets.dart';

class Splash extends StatefulWidget {
  const Splash({super.key, this.initializer, this.logoLoader = loadIntrakLogo});

  /// Optional injection for tests or additional application startup tasks.
  final AppInitializer? initializer;
  final Future<ui.Image> Function() logoLoader;
  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  late final AppInitializer startup = widget.initializer ?? AppInitializer();
  late final AnimationController reveal = AnimationController(
    vsync: this,
    duration: SplashMotion.duration,
  );
  late final AnimationController work = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 240),
  );
  ui.Image? logo;
  bool reduced = false, _started = false, _leaving = false, _foreground = true;
  String? assetError;
  bool _loadingLogo = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    startup.addListener(_syncWork);
    reveal.addListener(_maybeLeave);
    work.addListener(_maybeLeave);
    _loadLogo();
    startup.start();
  }

  Future<void> _loadLogo() async {
    if (_loadingLogo) return;
    _loadingLogo = true;
    try {
      final image = await widget.logoLoader();
      if (!mounted) {
        image.dispose();
        return;
      }
      setState(() {
        logo?.dispose();
        logo = image;
        assetError = null;
      });
      _syncWork();
      _beginReveal();
    } catch (_) {
      if (mounted) {
        setState(() => assetError = 'Unable to load the INTRAK logo.');
      }
    } finally {
      _loadingLogo = false;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final preference =
        MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.of(context).accessibleNavigation ||
        View.of(context).platformDispatcher.accessibilityFeatures.reduceMotion;
    if (!_started || preference != reduced) {
      reduced = preference;
      _started = true;
      if (reduced) {
        reveal.value = 1;
      } else {
        _beginReveal();
      }
      _syncWork();
    }
  }

  void _beginReveal() {
    if (_started &&
        logo != null &&
        _foreground &&
        !reduced &&
        !reveal.isAnimating &&
        !reveal.isCompleted) {
      reveal.forward();
    }
  }

  void _syncWork() {
    if (!mounted) return;
    final target = startup.progress * .8 + (logo == null ? 0 : .2);
    if (reduced) {
      work.value = target;
    } else if (_foreground) {
      work.animateTo(target, curve: Curves.easeOutCubic);
    }
    setState(() {});
    _maybeLeave();
  }

  void _maybeLeave() {
    if (!mounted ||
        _leaving ||
        !_foreground ||
        logo == null ||
        startup.destination == null ||
        !reveal.isCompleted ||
        work.value < .999) {
      return;
    }
    _leaving = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final Widget destination = switch (startup.destination!) {
        StartupDestination.onboarding => const StudentWelcome(),
        StartupDestination.login => const AccountPage(register: false),
        StartupDestination.student => const StudentDashboard(),
        StartupDestination.administrator => const AdminDashboard(),
      };
      Navigator.of(context).pushReplacement(
        PageRouteBuilder<void>(
          transitionDuration: reduced ? Duration.zero : SplashMotion.transition,
          reverseTransitionDuration: Duration.zero,
          pageBuilder: (_, animation, secondary) => destination,
          transitionsBuilder: (_, animation, secondary, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      );
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    if (!_foreground) {
      reveal.stop();
      work.stop();
    } else {
      _beginReveal();
      _syncWork();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    startup.removeListener(_syncWork);
    if (widget.initializer == null) startup.dispose();
    reveal.dispose();
    work.dispose();
    logo?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: const SystemUiOverlayStyle(
      statusBarColor: Colors.white,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
    child: Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = math.min(
              340.0,
              math.min(constraints.maxWidth * .66, constraints.maxHeight * .54),
            );
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Semantics(
                    label: 'INTRAK — Integrated Network for Internship Tracking, Reporting, Assessment and Knowledge',
                    image: true,
                    child: RepaintBoundary(
                      child: SizedBox(
                        width: width,
                        height: width * 1655 / 1785,
                        child: logo == null
                            ? const SizedBox.shrink()
                            : CustomPaint(
                                painter: IntrakLogoPainter(
                                  image: logo!,
                                  reveal: reveal,
                                  reduced: reduced,
                                ),
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    width: math.max(130.0, width * .72),
                    height: 62,
                    child: RepaintBoundary(
                      child: AnimatedBuilder(
                        animation: Listenable.merge([reveal, work]),
                        builder: (context, _) {
                          return Opacity(
                            opacity: reduced
                                ? 1
                                : const Interval(
                                    .16,
                                    .23,
                                  ).transform(reveal.value),
                            child: GraduateLoader(
                              progress: SplashMotion.progress(
                                reveal.value,
                                work.value,
                                reduced: reduced,
                              ),
                              reduced: reduced,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  if (startup.error != null || assetError != null) ...[
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        startup.error ?? assetError!,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        if (assetError != null) _loadLogo();
                        if (startup.error != null) startup.start();
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    ),
  );
}
