import 'package:flutter/material.dart';

import 'account_access.dart';
import 'student/auth_pages.dart';

/// Compatibility entry point for the existing welcome and role-selection screens.
class AccountPage extends StatelessWidget {
  const AccountPage({
    super.key,
    required this.register,
    this.role = 'Student / Intern',
  });

  final bool register;
  final String role;

  @override
  Widget build(BuildContext context) => StudentAuth(
    register: register,
    registrationRole: AccountRole.fromLabel(role),
  );
}
