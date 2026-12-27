import 'package:flutter/material.dart';

import 'brand.dart';
import 'welcome.dart';
import 'admin.dart';

class AccountPage extends StatefulWidget {
  const AccountPage({
    super.key,
    required this.register,
    this.role = 'Student / Intern',
  });
  final bool register;
  final String role;

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  final email = TextEditingController();
  final password = TextEditingController();
  final confirmation = TextEditingController();
  final name = TextEditingController();
  final form = GlobalKey<FormState>();
  late bool register = widget.register;
  bool hidden = true;
  bool confirmationHidden = true;

  @override
  void dispose() {
    for (final controller in [email, password, confirmation, name]) {
      controller.dispose();
    }
    super.dispose();
  }

  void switchForm() {
    FocusScope.of(context).unfocus();
    form.currentState?.reset();
    password.clear();
    confirmation.clear();
    name.clear();
    setState(() {
      register = !register;
      hidden = true;
      confirmationHidden = true;
    });
  }

  void submit() {
    if (!form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    if (register) {
      final enteredEmail = email.text.trim();
      switchForm();
      email.text = enteredEmail;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Account form complete. Login is ready to preview.'),
        ),
      );
    } else {
      openAdmin();
    }
  }

  void openAdmin() {
    FocusScope.of(context).unfocus();
    password.clear();
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const AdminDashboard()));
  }

  void forgotPassword() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset password'),
        content: const Text(
          'Password recovery will be available when authentication is connected. You can use Administrator Access to explore the dashboard preview.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  Widget field(
    String label,
    String hint,
    TextEditingController controller,
    IconData icon,
    String? Function(String?) validator, {
    bool secret = false,
    bool confirm = false,
    TextInputType? keyboard,
    bool last = false,
  }) {
    final obscured = confirm ? confirmationHidden : hidden;
    return Padding(
      padding: const EdgeInsets.only(bottom: 17),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            key: ValueKey(label),
            controller: controller,
            validator: validator,
            obscureText: secret && obscured,
            enableSuggestions: !secret,
            autocorrect: !secret && keyboard != TextInputType.emailAddress,
            keyboardType: keyboard,
            textCapitalization: controller == name
                ? TextCapitalization.words
                : TextCapitalization.none,
            textInputAction: last ? TextInputAction.done : TextInputAction.next,
            onFieldSubmitted: last ? (_) => submit() : null,
            decoration: InputDecoration(
              labelText: label,
              hintText: hint,
              filled: true,
              fillColor: Colors.white,
              prefixIcon: Icon(icon, size: 20, color: muted),
              suffixIcon: secret
                  ? IconButton(
                      tooltip: obscured
                          ? 'Show ${label.toLowerCase()}'
                          : 'Hide ${label.toLowerCase()}',
                      icon: Icon(
                        obscured
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 20,
                      ),
                      onPressed: () => setState(() {
                        if (confirm) {
                          confirmationHidden = !confirmationHidden;
                        } else {
                          hidden = !hidden;
                        }
                      }),
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: const BorderSide(color: Color(0xffc8d2c8)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PageBody(
      children: [
        if (register)
          Align(
            alignment: Alignment.centerLeft,
            child: BackButton(
              onPressed: () {
                if (Navigator.of(context).canPop()) {
                  Navigator.of(context).pop();
                } else {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const RolePage()),
                  );
                }
              },
            ),
          ),
        const SizedBox(height: 18),
        if (!register) ...[
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: Image.asset(
                'assets/brand/intrak.jpg',
                width: 190,
                height: 190,
                semanticLabel: 'INTRAK Internship Management System',
              ),
            ),
          ),
          const SizedBox(height: 18),
        ],
        Text(
          register ? 'Create Account' : 'Sign In',
          textAlign: register ? TextAlign.center : TextAlign.left,
          style: Theme.of(context).textTheme.headlineLarge,
        ),
        const SizedBox(height: 8),
        Text(
          register
              ? 'Create your account to get started\nwith INTRAK.'
              : 'Welcome back. Please sign in to\nyour account.',
          style: Theme.of(context).textTheme.bodyLarge,
          textAlign: register ? TextAlign.center : TextAlign.left,
        ),
        const SizedBox(height: 24),
        Form(
          key: form,
          child: Column(
            children: [
              if (register)
                field(
                  'Full name',
                  'Your full name',
                  name,
                  Icons.person_outline,
                  (v) => v == null || v.trim().isEmpty
                      ? 'Enter your full name.'
                      : null,
                ),
              field(
                'Email address',
                'you@example.com',
                email,
                Icons.alternate_email,
                (v) =>
                    RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                        .hasMatch(v?.trim() ?? '')
                    ? null
                    : 'Enter a valid email address.',
                keyboard: TextInputType.emailAddress,
              ),
              field(
                'Password',
                register ? 'At least 8 characters' : 'Enter your password',
                password,
                Icons.lock_outline,
                (v) => v == null || v.isEmpty
                    ? 'Enter your password.'
                    : register && v.length < 8
                    ? 'Use at least 8 characters.'
                    : null,
                secret: true,
                last: !register,
              ),
              if (register)
                field(
                  'Confirm password',
                  'Re-enter your password',
                  confirmation,
                  Icons.lock_outline,
                  (v) => v != null && v.isNotEmpty && v == password.text
                      ? null
                      : 'Enter the same password again.',
                  secret: true,
                  confirm: true,
                  last: true,
                ),
              if (register)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xffe5eeea),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.school, color: pine, size: 22),
                      const SizedBox(width: 12),
                      Expanded(child: Text('Role: ${widget.role}')),
                    ],
                  ),
                ),
              if (!register)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: forgotPassword,
                    child: const Text(
                      'Forgot Password?',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              const SizedBox(height: 22),
              PrimaryAction(register ? 'Create account' : 'Sign In', submit),
            ],
          ),
        ),
        if (!register) ...[
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 22),
            child: Row(
              children: [
                Expanded(child: Divider()),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 15),
                  child: Text('or', style: TextStyle(color: muted)),
                ),
                Expanded(child: Divider()),
              ],
            ),
          ),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 49),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(13),
              ),
            ),
            onPressed: openAdmin,
            icon: const Icon(Icons.verified_user_outlined, size: 19),
            label: const Text('Administrator Access'),
          ),
          const SizedBox(height: 10),
          const Text(
            'Admin preview · Sample data',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: muted),
          ),
        ],
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              register ? 'Already have an account?' : 'New to INTRAK?',
              style: const TextStyle(color: muted),
            ),
            TextButton(
              onPressed: register
                  ? switchForm
                  : () => Navigator.of(context).push(
                      MaterialPageRoute<void>(builder: (_) => const RolePage()),
                    ),
              child: Text(register ? 'Log in' : 'Create an account'),
            ),
          ],
        ),
      ],
    );
  }
}
