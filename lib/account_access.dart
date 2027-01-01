enum AccountRole {
  student('Student / Intern'),
  administrator('Administrator'),
  supervisor('HTE / Company Supervisor'),
  faculty('Faculty Coordinator');

  const AccountRole(this.label);
  final String label;

  static AccountRole fromLabel(String label) => values.firstWhere(
    (role) => role.label == label,
    orElse: () => AccountRole.student,
  );
}
