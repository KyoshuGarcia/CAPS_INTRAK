import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../account_access.dart';

class AccountIdentity {
  const AccountIdentity({
    required this.id,
    required this.role,
    required this.name,
    required this.email,
    this.studentId = '',
    this.program = '',
    this.section = '',
  });
  final String id, name, email;
  final String studentId, program, section;
  final AccountRole role;
  String get displayName => name.trim().isEmpty ? 'Student' : name.trim();
  String get initials => displayName
      .split(RegExp(r'\s+'))
      .take(2)
      .map((word) => String.fromCharCode(word.runes.first))
      .join()
      .toUpperCase();
}

class AccessFailure implements Exception {
  const AccessFailure(this.message);
  final String message;
}

/// Supabase owns password validation and tokens. Roles come only from the DB.
class AuthController extends ChangeNotifier {
  AuthController([this.client]) {
    _subscription = client?.auth.onAuthStateChange.listen(
      (event) {
        if (event.event == AuthChangeEvent.signedOut || event.session == null) {
          _identity = null;
          notifyListeners();
        }
      },
      onError: (Object _) {
        _identity = null;
        notifyListeners();
      },
    );
  }
  static AuthController instance = AuthController();
  final SupabaseClient? client;
  StreamSubscription<AuthState>? _subscription;
  AccountIdentity? _identity;
  int _generation = 0;
  AccountIdentity? get identity => _identity;
  bool get configured => client != null;
  bool get temporaryAccess => false;
  SupabaseClient get _client =>
      client ??
      (throw const AccessFailure(
        'Account services are not configured yet. Please contact the administrator.',
      ));

  Future<void> register({
    required String email,
    required String password,
    required Map<String, String> profile,
  }) async {
    await _client.auth.signUp(
      email: email.trim().toLowerCase(),
      password: password,
      data: profile,
    );
    // Even if project confirmation was disabled accidentally, do not open a dashboard.
    if (_client.auth.currentSession != null) await signOut();
  }

  Future<void> signIn(String email, String password) async {
    _generation++;
    _identity = null;
    notifyListeners();
    try {
      await _client.auth.signInWithPassword(
        email: email.trim().toLowerCase(),
        password: password,
      );
      await refreshAccess();
      if (_identity == null) {
        throw const AccessFailure(
          'Unable to verify account access. Please try again.',
        );
      }
    } catch (_) {
      await signOut();
      rethrow;
    }
  }

  Future<void> refreshAccess() async {
    final generation = _generation;
    try {
      final user = (await _client.auth.getUser()).user;
      if (user == null || user.emailConfirmedAt == null) {
        throw const AccessFailure('Verify your email before signing in.');
      }
      final row = await _client
          .from('account_profiles')
          .select(
            'id, role, full_name, student_id, program, section, is_active',
          )
          .eq('id', user.id)
          .single();
      if (row['is_active'] != true) {
        throw const AccessFailure(
          'This account does not have access. Contact your administrator.',
        );
      }
      final role = AccountRole.values
          .where((r) => r.name == row['role'])
          .firstOrNull;
      if (role == null) {
        throw const AccessFailure('No supported account role was assigned.');
      }
      if (generation != _generation ||
          _client.auth.currentUser?.id != user.id) {
        return;
      }
      _identity = AccountIdentity(
        id: user.id,
        role: role,
        name: row['full_name'] as String? ?? '',
        email: user.email ?? '',
        studentId: row['student_id'] as String? ?? '',
        program: row['program'] as String? ?? '',
        section: row['section'] as String? ?? '',
      );
      notifyListeners();
    } catch (_) {
      if (generation == _generation) {
        _identity = null;
        notifyListeners();
      }
      rethrow;
    }
  }

  Future<void> verifyEmail(String email, String code) async {
    try {
      await _client.auth.verifyOTP(
        email: email.trim().toLowerCase(),
        token: code.trim(),
        type: OtpType.signup,
      );
    } finally {
      await signOut();
    }
  }

  Future<void> resendVerification(String email) => _client.auth.resend(
    type: OtpType.signup,
    email: email.trim().toLowerCase(),
  );
  Future<void> sendRecovery(String email) =>
      _client.auth.resetPasswordForEmail(email.trim().toLowerCase());

  Future<void> resetPassword(String email, String code, String password) async {
    try {
      await _client.auth.verifyOTP(
        email: email.trim().toLowerCase(),
        token: code.trim(),
        type: OtpType.recovery,
      );
      await _client.auth.updateUser(UserAttributes(password: password));
    } finally {
      await signOut();
    }
  }

  Future<void> signOut() async {
    _generation++;
    _identity = null;
    notifyListeners();
    try {
      await client?.auth.signOut(scope: SignOutScope.global);
    } catch (_) {
      // SDK clears the local session before the revocation request. UI stays locked.
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

String authError(Object error) {
  if (error is AccessFailure) return error.message;
  if (error is AuthException) {
    return switch (error.code) {
      'email_not_confirmed' => 'Verify your email before signing in.',
      'over_request_rate_limit' || 'over_email_send_rate_limit' =>
        'Too many attempts. Please wait before trying again.',
      'weak_password' =>
        'Choose a longer password that has not been exposed in a data breach.',
      'otp_expired' => 'That code is invalid or expired. Request a new code.',
      _ => 'Unable to sign in or complete this request. Check your details and try again.',
    };
  }
  return 'Account services are unavailable. Check your connection and try again.';
}

String? passwordValidation(String? value) => value == null || value.length < 12
    ? 'Use at least 12 characters.'
    : value.length > 128
    ? 'Use no more than 128 characters.'
    : null;
