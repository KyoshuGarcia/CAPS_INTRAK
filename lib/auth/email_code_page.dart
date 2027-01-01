import 'package:flutter/material.dart';

import '../brand.dart';
import '../shared/ui.dart';
import 'auth_controller.dart';

class EmailCodePage extends StatefulWidget {
  const EmailCodePage({super.key, required this.email, this.recovery = false});
  final String email;
  final bool recovery;
  @override
  State<EmailCodePage> createState() => _EmailCodePageState();
}

class _EmailCodePageState extends State<EmailCodePage> {
  final form = GlobalKey<FormState>();
  final code = TextEditingController(),
      password = TextEditingController(),
      confirmation = TextEditingController();
  bool busy = false;
  DateTime? lastResend;
  void notice(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  @override
  void dispose() {
    code.dispose();
    password.dispose();
    confirmation.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (busy || !form.currentState!.validate()) return;
    setState(() => busy = true);
    try {
      if (widget.recovery) {
        await AuthController.instance.resetPassword(
          widget.email,
          code.text,
          password.text,
        );
      } else {
        await AuthController.instance.verifyEmail(widget.email, code.text);
      }
      if (!mounted) return;
      notice(
        widget.recovery
            ? 'Password updated. Sign in with your new password.'
            : 'Email verified. You can now sign in.',
      );
      Navigator.pop(context);
    } catch (error) {
      if (mounted) notice(authError(error));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> resend() async {
    if (busy) return;
    if (lastResend != null &&
        DateTime.now().difference(lastResend!).inSeconds < 60) {
      notice('Please wait a minute before requesting another code.');
      return;
    }
    setState(() => busy = true);
    try {
      if (widget.recovery) {
        await AuthController.instance.sendRecovery(widget.email);
      } else {
        await AuthController.instance.resendVerification(widget.email);
      }
      lastResend = DateTime.now();
      if (mounted) {
        notice('If this account is eligible, a new code has been sent.');
      }
    } catch (error) {
      if (mounted) notice(authError(error));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => PageBody(
    children: [
      Align(
        alignment: Alignment.centerLeft,
        child: BackButton(
          onPressed: busy ? null : () => Navigator.pop(context),
        ),
      ),
      const SizedBox(height: 24),
      const Center(child: Brand()),
      const SizedBox(height: 32),
      Text(
        widget.recovery ? 'Reset your password' : 'Check your email',
        style: Theme.of(context).textTheme.headlineLarge,
      ),
      const SizedBox(height: 16),
      Text(
        'If ${widget.email} is eligible, you will receive an email code. Enter it below to continue.',
        style: const TextStyle(color: muted, height: 1.5),
      ),
      const SizedBox(height: 24),
      AbsorbPointer(
        absorbing: busy,
        child: Form(
          key: form,
          child: Column(
            children: [
              LabeledField(
                'Email code',
                controller: code,
                keyboard: TextInputType.number,
                validator: (v) =>
                    RegExp(r'^\d{6,10}$').hasMatch(v?.trim() ?? '')
                    ? null
                    : 'Enter the code from your email.',
              ),
              if (widget.recovery) ...[
                LabeledField(
                  'New password',
                  controller: password,
                  obscure: true,
                  validator: passwordValidation,
                ),
                LabeledField(
                  'Confirm password',
                  controller: confirmation,
                  obscure: true,
                  validator: (v) => v == password.text && v!.isNotEmpty
                      ? null
                      : 'Passwords must match.',
                ),
              ],
              PrimaryAction(
                busy
                    ? 'Please wait…'
                    : widget.recovery
                    ? 'Update password'
                    : 'Verify email',
                submit,
              ),
            ],
          ),
        ),
      ),
      TextButton(
        onPressed: busy ? null : resend,
        child: const Text('Resend code'),
      ),
    ],
  );
}
