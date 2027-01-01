import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../account_access.dart';
import '../auth/auth_controller.dart';
import '../auth/temporary_auth_controller.dart';
import '../auth/memory_code_storage.dart';

const introKey = 'intro_seen_v3';

enum StartupDestination { onboarding, login, student, administrator }

/// Initialization reports completed tasks, never simulated download percentages.
/// No timers, animation state, or navigation belong in this service.
class AppInitializer extends ChangeNotifier {
  AppInitializer({Future<void> Function()? configureAuth})
    : _configureAuth = configureAuth ?? configureAccountServices;
  final Future<void> Function() _configureAuth;
  double progress = 0;
  StartupDestination? destination;
  String? error;
  bool _running = false, _disposed = false;

  void _publish(double value) {
    if (_disposed) return;
    progress = value;
    notifyListeners();
  }

  Future<void> start() async {
    if (_running || destination != null || _disposed) return;
    _running = true;
    error = null;
    _publish(0);
    try {
      final prefs = await SharedPreferences.getInstance().timeout(
        const Duration(seconds: 10),
      );
      final firstVisit = prefs.getBool(introKey) != true;
      _publish(.25);
      for (final key
          in prefs
              .getKeys()
              .where((key) => key.startsWith('preview_account_role_v1:'))
              .toList()) {
        await prefs.remove(key);
      }
      _publish(.5);
      // Startup selects the backend or the explicitly limited debug preview.
      await _configureAuth().timeout(const Duration(seconds: 15));
      _publish(.75);
      final auth = AuthController.instance;
      if (auth.identity != null || auth.client?.auth.currentSession != null) {
        try {
          await auth.refreshAccess().timeout(const Duration(seconds: 12));
        } catch (_) {
          await auth.signOut().timeout(
            const Duration(seconds: 5),
            onTimeout: () {},
          );
        }
      }
      final role = auth.identity?.role;
      destination = switch (role) {
        AccountRole.student => StartupDestination.student,
        AccountRole.administrator => StartupDestination.administrator,
        _ =>
          firstVisit ? StartupDestination.onboarding : StartupDestination.login,
      };
      _publish(1);
    } catch (_) {
      if (!_disposed) {
        error = 'Unable to finish starting INTRAK. Please try again.';
        notifyListeners();
      }
    } finally {
      _running = false;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

Future<void>? _configuration;
Future<void> configureAccountServices() async {
  if (AuthController.instance.configured) return;
  const url = String.fromEnvironment('SUPABASE_URL');
  const key = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
  if (kDebugMode &&
      const bool.fromEnvironment('TEMPORARY_ACCESS', defaultValue: true) &&
      url.isEmpty &&
      key.isEmpty) {
    AuthController.instance = TemporaryAuthController();
    return;
  }
  if (Uri.tryParse(url)?.scheme != 'https' ||
      !key.startsWith('sb_publishable_')) {
    return;
  }
  _configuration ??= _connect(url, key);
  try {
    await _configuration;
  } catch (_) {
    _configuration = null;
    rethrow;
  }
}

Future<void> _connect(String url, String key) async {
  await Supabase.initialize(
    url: url,
    publishableKey: key,
    authOptions: FlutterAuthClientOptions(
      persistSession: false,
      detectSessionInUri: false,
      pkceAsyncStorage: MemoryCodeStorage(),
    ),
  );
  AuthController.instance = AuthController(Supabase.instance.client);
}
