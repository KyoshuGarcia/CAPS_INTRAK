import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intrak/account_access.dart';
import 'package:intrak/auth/auth_controller.dart';
import 'package:intrak/auth/memory_code_storage.dart';

/// Only UI layout tests use this double. It is not part of the application.
class SignedInTestController extends AuthController {
  SignedInTestController(AccountRole role)
    : account = AccountIdentity(
        id: 'test-user',
        role: role,
        name: 'Alex Garcia',
        email: 'alex@test.invalid',
      );
  AccountIdentity? account;
  @override
  AccountIdentity? get identity => account;
  @override
  bool get configured => true;
  @override
  Future<void> refreshAccess() async {}
  @override
  Future<void> signOut() async {
    account = null;
    notifyListeners();
  }
}

class AuthServerFixture {
  String role = 'student';
  bool active = true, verified = true, missingProfile = false;
  Map<String, dynamic>? signupBody;
  final requests = <http.Request>[];
  static const validPassword = 'a-long-test-password';
  static const userId = '10000000-0000-0000-0000-000000000001';
  Map<String, dynamic> get user => {
    'id': userId,
    'aud': 'authenticated',
    'role': 'authenticated',
    'email': 'alex@test.invalid',
    'created_at': '2026-12-28T00:00:00Z',
    if (verified) 'email_confirmed_at': '2026-12-28T00:00:00Z',
    'app_metadata': {},
    'user_metadata': {'role': 'administrator'},
  };
  Map<String, dynamic> get session => {
    'access_token': 'test-access-token',
    'refresh_token': 'test-refresh-token',
    'token_type': 'bearer',
    'expires_in': 3600,
    'user': user,
  };
  late final SupabaseClient client = SupabaseClient(
    'https://fixture.supabase.co',
    'test-publishable-key',
    authOptions: AuthClientOptions(
      autoRefreshToken: false,
      pkceAsyncStorage: MemoryCodeStorage(),
    ),
    httpClient: MockClient((request) async {
      requests.add(request);
      final path = request.url.path;
      final body = request.body.isEmpty
          ? <String, dynamic>{}
          : jsonDecode(request.body) as Map<String, dynamic>;
      if (path.endsWith('/token')) {
        if (body['password'] != validPassword) {
          return response({
            'code': 'invalid_credentials',
            'msg': 'Invalid login credentials',
          }, 400);
        }
        return response(session);
      }
      if (path.endsWith('/signup')) {
        signupBody = body;
        return response(user);
      }
      if (path.endsWith('/user')) return response(user);
      if (path.endsWith('/account_profiles')) {
        if (missingProfile) {
          return response({'code': 'PGRST116', 'message': 'No rows'}, 406);
        }
        return response({
          'id': userId,
          'role': role,
          'is_active': active,
          'full_name': 'Alex Garcia',
        });
      }
      if (path.endsWith('/verify')) {
        if (body['token'] != '123456') {
          return response({'code': 'otp_expired', 'msg': 'Expired'}, 403);
        }
        return response(session);
      }
      if (path.endsWith('/logout') ||
          path.endsWith('/recover') ||
          path.endsWith('/resend')) {
        return response({});
      }
      return response({'message': 'Unexpected request'}, 500);
    }),
  );
  http.Response response(Object data, [int status = 200]) => http.Response(
    jsonEncode(data),
    status,
    headers: {'content-type': 'application/json'},
    request: requests.last,
  );
}
