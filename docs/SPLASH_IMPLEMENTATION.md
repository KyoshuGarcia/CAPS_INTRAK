# INTRAK native Flutter splash

INTRAK means **Integrated Network for Internship Tracking, Reporting, Assessment
and Knowledge**. The screen follows the supplied 3.7-second
`INTRAK_Graduate_Splash.mp4` reference, but does not bundle or play the video.

## Files

```text
assets/brand/intrak-mark.jpg             Original supplied logo, without wordmark
lib/main.dart                            App theme and immediate first-frame entry
lib/startup/app_initializer.dart          Startup tasks, progress, destination
lib/splash/
  splash_screen.dart                     Lifecycle, controllers, layout, transition
  splash_motion.dart                     Duration, tweens, and timing curves
  splash_assets.dart                     One-time logo decode and paper cleanup
  animated_logo.dart                     Independent source-image layer masks
  graduate_loader.dart                   Painted graduate and loading track
  graduate_runner.dart                   Articulated stride and graduate silhouette
test/splash_test.dart                     Startup, motion, layout, disposal tests
android/app/src/main/res/
  drawable/launch_background.xml         White pre-engine launch surface
  drawable-v21/launch_background.xml     White surface on older Android versions
  drawable/splash_blank.xml              Neutral Android 12 launch drawable
  values/styles.xml                     Launch/normal window colors
  values-night/styles.xml               White launch surface in dark mode
  values-v31/styles.xml                 Android 12+ launch settings
  values-night-v31/styles.xml            Android 12+ dark-mode launch settings
ios/Runner/Base.lproj/LaunchScreen.storyboard  White pre-engine launch surface
```

No animation dependency, GIF, MP4, font, or remote asset is required. Keep the
existing declaration in `pubspec.yaml`:

```yaml
flutter:
  assets:
    - assets/brand/intrak-mark.jpg
```

## Integration

The implementation is already connected in `main.dart`. `runApp` now runs
immediately; asynchronous application initialization runs behind `Splash`.

```dart
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

// In MaterialApp:
home: Splash(initializer: initializer),
```

Run from the project directory:

```powershell
flutter pub get
flutter run --dart-define-from-file=config/local.json -d <device-id>
```

Use [AUTH_SETUP.md](AUTH_SETUP.md) to configure Supabase. Without configuration,
the splash can still finish and open onboarding/login, but authentication stays
unavailable. Old demo access is not restored by splash navigation.

For a clean first-visit check, clear the app's local data on a test emulator.
`intro_seen_v3` controls whether onboarding has been seen. Do not change that key
just to replay the animation: every new app launch displays the splash.

## Visual implementation

- Arrows rise and fade in first; the graduation cap drops into place next.
- The circular orbit reveals from left to right, retaining its original gradient.
- The supplied image is decoded once at 1024 pixels and shared by all layers.
  Source-coordinate masks separate the parts without redrawing their colors.
  Once assembled, the painter draws the full image, avoiding layer seams.
- Near-white neutral JPEG paper is made transparent once on a background isolate
  on mobile. Green/gold pixel values are retained. The original asset is unchanged.
- The graduate's toga, cap, face, legs, arms, and golden tassel are drawn with
  `CustomPainter`. Its position is the loading-bar endpoint; its stride is a
  function of distance along the bar. It stops when progress stops.
- The logo has no visible wordmark or subtitle. The complete name remains available
  to screen readers. The progress indicator exposes a semantic percentage.

The masks are fitted to **this supplied logo's square source canvas**. Replacing
the logo with a differently cropped file requires updating the masks and art
bounds in `animated_logo.dart`; do not stretch the artwork to fit old masks.

## Progress and navigation

Initialization is independent of animation. `AppInitializer` reports completion
of preferences, old-preview cleanup, account-service configuration, and session
authorization checks. Those tasks account for 80% of startup work; successful
logo decoding accounts for 20%. These are task weights, not claimed byte counts
or estimated server completion percentages.

Displayed progress is the lesser of completed work and the reference reveal
timeline. Thus a fast startup still gets the short reveal, while slow startup
pauses the bar at the last completed milestone. There is no timer that fabricates
backend progress. Add future measurable startup work to `AppInitializer`, with
appropriate weights or actual progress callbacks.

Navigation occurs only after work is complete, the logo is loaded, and the reveal
has finished. A 320 ms fade replaces the splash, so Back cannot return to it.

- A validated student identity opens the guarded student dashboard.
- A validated administrator identity opens the guarded admin dashboard.
- Otherwise, first visits open onboarding; returning users open login.
- Missing, expired, or unverifiable authorization never falls back to admin.
- Initialization or asset failures show a minimal retry action.

The existing auth architecture keeps sessions in memory. Cold launches therefore
normally require sign-in; a session already present in the auth client is checked
with the server before role-based navigation. This change does not introduce
insecure local role/session restoration. Live session validation requires the
configured backend.

## Accessibility and efficiency

Two `AnimationController`s use elapsed time: one for the reveal and one for
smoothing measured task progress. `Tween`, `Interval`, `AnimatedBuilder`, and
`CustomPainter` provide the motion without frame counters. Painting is isolated
with `RepaintBoundary`; no recurring blur, image decode, or pixel cleanup occurs
inside animation frames. The layout uses the available safe-area width and height
and retains the artwork's proportions on phones, tablets, and landscape screens.

Reduced-motion checks include Flutter's disable-animation setting, accessible
navigation, and iOS's separate reduce-motion preference. Reduced motion displays
the final logo and a still graduate, updates only real progress, skips the
minimum reveal duration, and navigates without a fade. See
[Flutter accessibility animation behavior](https://api.flutter.dev/flutter/widgets/MediaQueryData/disableAnimations.html).

Controllers pause while the app is backgrounded and are disposed with the screen.
The decoded image, codec, buffers, initializer listeners, and lifecycle observer
are also released. Disposing during loading safely releases a later image result.

The operating-system launch screen is a static white handoff; the Dart animation
begins after Flutter's first frame. Flutter cannot run Dart animation before its
engine starts. See [Flutter Android launch screens](https://docs.flutter.dev/platform-integration/android/splash-screen).

## Validation

```powershell
flutter analyze
flutter test
flutter build apk --debug --no-pub
```

Tests cover real-work gating, reveal completion, task failure/retry, reduced
motion, source-color preservation, 60/90/120 Hz simulated elapsed-time sampling,
portrait/landscape/tablet layout, and disposal during animation. Captured frames
were visually reviewed against the supplied reference. Refresh-rate tests check
timing independence; actual low-end-device GPU performance still needs device
profiling with `flutter run --profile`.
