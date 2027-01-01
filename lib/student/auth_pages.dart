import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../account_access.dart';
import '../admin.dart';
import '../auth/auth_controller.dart';
import '../auth/email_code_page.dart';
import '../brand.dart';
import '../main.dart' show introKey;
import '../shared/ui.dart';
import 'student_dashboard.dart';

class StudentWelcome extends StatelessWidget {
  const StudentWelcome({super.key});
  Future<void> enter(BuildContext context, bool register) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(introKey, true);
    if (!context.mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => StudentAuth(register: register)),
    );
  }

  @override
  Widget build(BuildContext context) => PageBody(
    children: [
      const SizedBox(height: 35),
      const Center(child: Brand()),
      const SizedBox(height: 28),
      Container(
        height: 280,
        decoration: BoxDecoration(
          color: const Color(0xffe3eee0),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Center(
          child: Transform.rotate(
            angle: -.12,
            child: Container(
              width: 185,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(26),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x182c4934),
                    blurRadius: 24,
                    offset: Offset(10, 16),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/brand/intrak-mark.jpg',
                    width: 80,
                    height: 80,
                  ),
                  const SizedBox(height: 12),
                  const Text('Your next step', style: TextStyle(fontSize: 17)),
                  const SizedBox(height: 18),
                  const LinearProgressIndicator(
                    value: .7,
                    color: leaf,
                    backgroundColor: softSurface,
                    minHeight: 6,
                  ),
                  const SizedBox(height: 16),
                  const StatusPill('On track'),
                ],
              ),
            ),
          ),
        ),
      ),
      const SizedBox(height: 28),
      const Text(
        'Your internship.\nIn one place.',
        style: TextStyle(
          fontSize: 38,
          height: 1.15,
          letterSpacing: -1.3,
          fontWeight: FontWeight.w700,
        ),
      ),
      const SizedBox(height: 14),
      const Text(
        'Track your progress, manage requirements and build your career readiness.',
        style: TextStyle(color: muted, fontSize: 15, height: 1.7),
      ),
      const SizedBox(height: 28),
      PrimaryAction('Get started', () => enter(context, true)),
      const SizedBox(height: 18),
      Center(
        child: TextButton(
          onPressed: () => enter(context, false),
          child: const Text('Already have an account? Sign in'),
        ),
      ),
    ],
  );
}

class StudentAuth extends StatefulWidget {
  const StudentAuth({
    super.key,
    required this.register,
    this.registrationRole = AccountRole.student,
  });
  final bool register;
  final AccountRole registrationRole;
  @override
  State<StudentAuth> createState() => _StudentAuthState();
}

class _StudentAuthState extends State<StudentAuth> {
  late bool register = widget.register;
  bool hidden = true, agreed = false, busy = false;
  final form = GlobalKey<FormState>();
  final email = TextEditingController(), password = TextEditingController();
  final confirmation = TextEditingController(), name = TextEditingController();
  final studentId = TextEditingController(),
      program = TextEditingController(),
      section = TextEditingController();
  AuthController get auth => AuthController.instance;

  @override
  void dispose() {
    for (final controller in [
      email,
      password,
      confirmation,
      name,
      studentId,
      program,
      section,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  void notice(String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void switchForm() {
    if (busy) return;
    form.currentState?.reset();
    password.clear();
    confirmation.clear();
    setState(() {
      register = !register;
      hidden = true;
      agreed = false;
    });
  }

  Future<void> submit() async {
    if (busy || !form.currentState!.validate()) return;
    if (register && !agreed) {
      notice('Please review and accept the terms.');
      return;
    }
    if (register && widget.registrationRole != AccountRole.student) {
      notice('Staff accounts must be provisioned by the administrator.');
      return;
    }
    FocusScope.of(context).unfocus();
    final address = email.text.trim().toLowerCase();
    setState(() => busy = true);
    try {
      if (register) {
        await auth.register(
          email: address,
          password: password.text,
          profile: {
            'full_name': name.text.trim(),
            'student_id': studentId.text.trim(),
            'program': program.text.trim(),
            'section': section.text.trim(),
          },
        );
        if (!mounted) return;
        password.clear();
        confirmation.clear();
        setState(() {
          register = false;
          busy = false;
          agreed = false;
        });
        await Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => EmailCodePage(email: address),
          ),
        );
      } else {
        await auth.signIn(address, password.text);
        if (!mounted) return;
        final role = auth.identity?.role;
        final Widget destination;
        if (role == AccountRole.student) {
          destination = const StudentDashboard();
        } else if (role == AccountRole.administrator) {
          destination = const AdminDashboard();
        } else {
          await auth.signOut();
          if (mounted) {
            notice(
              'Your account role does not have a dashboard yet. Contact your administrator.',
            );
          }
          return;
        }
        password.clear();
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute<void>(builder: (_) => destination),
          (_) => false,
        );
      }
    } catch (error) {
      password.clear();
      if (mounted) notice(authError(error));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> recover() async {
    if (busy) return;
    final address = email.text.trim();
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(address)) {
      notice('Enter your account email above first.');
      return;
    }
    setState(() => busy = true);
    try {
      await auth.sendRecovery(address);
      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => EmailCodePage(email: address, recovery: true),
        ),
      );
    } catch (error) {
      if (mounted) notice(authError(error));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  String? requiredField(String? value) =>
      value == null || value.trim().isEmpty ? 'Complete this field.' : null;
  @override
  Widget build(BuildContext context) => PageBody(
    children: [
      Row(
        children: [
          IconButton.filledTonal(
            tooltip: 'Back',
            onPressed: busy
                ? null
                : () {
                    if (Navigator.of(context).canPop()) Navigator.pop(context);
                  },
            style: IconButton.styleFrom(backgroundColor: softSurface),
            icon: const Icon(Icons.arrow_back),
          ),
          Expanded(
            child: Text(
              register ? 'Create account' : 'Sign in',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
      const SizedBox(height: 32),
      if (!register) ...[
        const Center(child: Brand()),
        const SizedBox(height: 32),
      ],
      Text(
        register ? 'Let’s get you started' : 'Welcome back',
        style: const TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w700,
          letterSpacing: -1,
        ),
      ),
      const SizedBox(height: 14),
      Text(
        register
            ? 'Create your student account.'
            : 'Sign in to your INTRAK account.',
        style: const TextStyle(color: muted, fontSize: 15),
      ),
      if (auth.temporaryAccess)
        const InfoNote(
          'Temporary preview access',
          'Use your assigned username or student ID. Accounts reset when the app restarts.',
        ),
      if (!auth.configured)
        const InfoNote(
          'Account services unavailable',
          'The administrator needs to connect the authentication service before you can create an account or sign in.',
        ),
      const SizedBox(height: 22),
      AbsorbPointer(
        absorbing: busy,
        child: Form(
          key: form,
          child: Column(
            children: [
              if (register) ...[
                LabeledField(
                  'Full name',
                  controller: name,
                  hint: 'Alex Garcia',
                  validator: requiredField,
                ),
                LabeledField(
                  'Student ID',
                  controller: studentId,
                  hint: 'A25-01-01234',
                  validator: requiredField,
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: LabeledField(
                        'Program',
                        controller: program,
                        hint: 'BSIT',
                        validator: requiredField,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: LabeledField(
                        'Year & section',
                        controller: section,
                        hint: '3A',
                        validator: requiredField,
                      ),
                    ),
                  ],
                ),
              ],
              LabeledField(
                register
                    ? 'School email'
                    : auth.temporaryAccess
                    ? 'Username or student ID'
                    : 'Email address',
                controller: email,
                hint: !register && auth.temporaryAccess
                    ? 'Username or student ID'
                    : 'you@vsu.edu.ph',
                keyboard: !register && auth.temporaryAccess
                    ? TextInputType.text
                    : TextInputType.emailAddress,
                suffix: const Icon(Icons.mail_outline, size: 20),
                validator: (v) => !register && auth.temporaryAccess
                    ? requiredField(v)
                    : RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                          .hasMatch(v?.trim() ?? '')
                    ? null
                    : 'Enter a valid email address.',
              ),
              LabeledField(
                'Password',
                controller: password,
                hint: register ? 'At least 12 characters' : 'Enter password',
                obscure: hidden,
                suffix: IconButton(
                  tooltip: hidden ? 'Show password' : 'Hide password',
                  onPressed: () => setState(() => hidden = !hidden),
                  icon: Icon(
                    hidden
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 21,
                  ),
                ),
                validator: (v) => v == null || v.isEmpty
                    ? 'Enter your password.'
                    : register
                    ? passwordValidation(v)
                    : null,
              ),
              if (register) ...[
                LabeledField(
                  'Confirm password',
                  controller: confirmation,
                  obscure: hidden,
                  validator: (v) => v == password.text && v!.isNotEmpty
                      ? null
                      : 'Passwords must match.',
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: agreed,
                  onChanged: (value) => setState(() => agreed = value!),
                  title: const Text(
                    'I agree to the Terms of Use and Privacy Notice.',
                    style: TextStyle(fontSize: 13, color: muted),
                  ),
                ),
              ] else if (!auth.temporaryAccess) ...[
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: recover,
                    child: const Text('Forgot password?'),
                  ),
                ),
              ],
              PrimaryAction(
                busy
                    ? 'Please wait…'
                    : register
                    ? 'Create account'
                    : 'Sign in',
                submit,
              ),
            ],
          ),
        ),
      ),
      if (!register && !auth.temporaryAccess)
        TextButton(
          onPressed: busy
              ? null
              : () {
                  final address = email.text.trim();
                  if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                      .hasMatch(address)) {
                    notice('Enter your account email above first.');
                    return;
                  }
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => EmailCodePage(email: address),
                    ),
                  );
                },
          child: const Text('Verify email / resend code'),
        ),
      const SizedBox(height: 12),
      if (!auth.temporaryAccess || register)
        Center(
          child: TextButton(
            onPressed: busy ? null : switchForm,
            child: Text(
              register
                  ? 'Already registered? Sign in'
                  : 'New to INTRAK? Create an account',
            ),
          ),
        ),
    ],
  );
}
