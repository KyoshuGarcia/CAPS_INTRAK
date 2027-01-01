import '../account_access.dart';
import 'auth_controller.dart';

/// Local prototype accounts only. Selected by startup in debug builds without
/// backend configuration; no session or password is saved on the device.
class TemporaryAuthController extends AuthController {
  AccountIdentity? _account;
  @override
  bool get configured => true;
  @override
  bool get temporaryAccess => true;
  @override
  AccountIdentity? get identity => _account;

  @override
  Future<void> signIn(String email, String password) async {
    _account = null;
    final login = email.trim().toLowerCase();
    final admin = login == 'admin1' && password == '12345';
    final student = login == '24-1-00507' && password == '1234';
    if (!admin && !student) {
      notifyListeners();
      throw const AccessFailure('Incorrect username, student ID, or password.');
    }
    _account = AccountIdentity(
      id: admin ? 'preview-admin1' : 'preview-student',
      role: admin ? AccountRole.administrator : AccountRole.student,
      name: admin ? 'Admin1' : 'Student',
      email: '',
      studentId: admin ? '' : '24-1-00507',
    );
    notifyListeners();
  }

  @override
  Future<void> refreshAccess() async {}

  @override
  Future<void> signOut() async {
    _account = null;
    notifyListeners();
  }

  @override
  Future<void> register({
    required String email,
    required String password,
    required Map<String, String> profile,
  }) async {
    throw const AccessFailure(
      'Use an assigned temporary account for this preview.',
    );
  }
}
