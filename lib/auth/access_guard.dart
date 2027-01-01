import 'dart:async';

import 'package:flutter/material.dart';

import '../account_access.dart';
import '../forms.dart';
import 'auth_controller.dart';

Future<void> signOutAndReturn(BuildContext context) async {
  await AuthController.instance.signOut();
  if (context.mounted) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => const AccountPage(register: false),
      ),
      (_) => false,
    );
  }
}

/// A navigation guard, not a substitute for the database RLS policies.
class AccessGuard extends StatefulWidget {
  const AccessGuard({super.key, required this.role, required this.child});
  final AccountRole role;
  final Widget child;
  @override
  State<AccessGuard> createState() => _AccessGuardState();
}

class _AccessGuardState extends State<AccessGuard> with WidgetsBindingObserver {
  late final auth = AuthController.instance;
  Timer? timer;
  bool checking = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    timer = Timer.periodic(const Duration(minutes: 1), (_) => check());
  }

  Future<void> check() async {
    if (checking || auth.identity == null) return;
    setState(() => checking = true);
    try {
      await auth.refreshAccess();
    } catch (_) {
      /* Deny access on failure. */
    }
    if (mounted) setState(() => checking = false);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) check();
  }

  @override
  void dispose() {
    timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: auth,
    builder: (context, _) {
      if (auth.identity?.role == widget.role) {
        return Stack(
          children: [
            widget.child,
            if (checking)
              const Positioned.fill(
                child: ColoredBox(
                  color: Colors.white,
                  child: Center(child: CircularProgressIndicator()),
                ),
              ),
          ],
        );
      }
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.lock_outline, size: 40),
                  const SizedBox(height: 16),
                  const Text(
                    'Sign in with an authorized account to continue.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => signOutAndReturn(context),
                    child: const Text('Return to sign in'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
