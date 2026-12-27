import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'brand.dart';
import 'forms.dart';
import 'main.dart' show introKey;

const roles = [
  'Student / Intern',
  'HTE / Company Supervisor',
  'Faculty Coordinator',
];
const roleIcons = [Icons.school, Icons.work, Icons.groups];

class WelcomeGuide extends StatefulWidget {
  const WelcomeGuide({super.key});
  @override
  State<WelcomeGuide> createState() => _WelcomeGuideState();
}

class _WelcomeGuideState extends State<WelcomeGuide> {
  final controller = PageController();
  int step = 0;
  bool leaving = false;
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> finish() async {
    if (leaving) return;
    leaving = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(introKey, true);
    if (!mounted) return;
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const RolePage()));
    leaving = false;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: TextButton(
                    onPressed: finish,
                    child: const Text('Skip'),
                  ),
                ),
              ),
              Expanded(
                child: PageView(
                  controller: controller,
                  onPageChanged: (i) => setState(() => step = i),
                  children: List.generate(
                    3,
                    (i) => SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 25,
                        ),
                        child: Column(
                          children: [
                            SizedBox(
                              width: 280,
                              height: 280,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Container(
                                    width: 250,
                                    height: 250,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Color(0xffe0efe7),
                                    ),
                                  ),
                                  Icon(
                                    [
                                      Icons.assignment_turned_in,
                                      Icons.apartment,
                                      Icons.trending_up,
                                    ][i],
                                    size: 180,
                                    color: const Color(0xff10633e),
                                  ),
                                  Positioned(
                                    right: 5,
                                    bottom: 18,
                                    child: Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: const BoxDecoration(
                                        color: Color(0xffe0efe7),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        [
                                          Icons.school,
                                          Icons.location_on,
                                          Icons.check_circle,
                                        ][i],
                                        size: 70,
                                        color: pine,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 30),
                            Text(
                              [
                                'Track Your Internship',
                                'Manage Deployments',
                                'Complete with Confidence',
                              ][i],
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 25,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -.7,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              [
                                'Monitor your deployment, progress, and requirements in one place.',
                                'Coordinate with your company, faculty, and school efficiently.',
                                'Stay updated, submit reports, and finish your internship on time.',
                              ][i],
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 16, height: 1.4),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  3,
                  (i) => Container(
                    width: 9,
                    height: 9,
                    margin: const EdgeInsets.symmetric(horizontal: 5),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i == step ? pine : const Color(0xffd1dad5),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: step == 2
                        ? FilledButton.styleFrom(
                            backgroundColor: const Color(0xfff1c51c),
                            foregroundColor: Colors.black,
                          )
                        : null,
                    onPressed: () {
                      if (step == 2) {
                        finish();
                      } else {
                        controller.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      }
                    },
                    child: Text(step == 2 ? 'Get Started' : 'Next'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class RolePage extends StatefulWidget {
  const RolePage({super.key});
  @override
  State<RolePage> createState() => _RolePageState();
}

class _RolePageState extends State<RolePage> {
  int selected = 0;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            children: [
              const Align(alignment: Alignment.centerLeft, child: BackButton()),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    Text(
                      'Choose Your Role',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Select the account type that fits you.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 30),
                    ...List.generate(
                      3,
                      (i) => Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Material(
                          color: selected == i
                              ? const Color(0xffedf8ec)
                              : Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                            side: BorderSide(
                              color: selected == i
                                  ? pine
                                  : const Color(0xffd1d8d3),
                            ),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(14),
                            leading: Icon(roleIcons[i], color: pine, size: 36),
                            title: Text(
                              roles[i],
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            subtitle: Text(
                              [
                                'Apply, track, and manage your internship.',
                                'Oversee and evaluate assigned interns.',
                                'Coordinate deployments and monitor student progress.',
                              ][i],
                            ),
                            trailing: selected == i
                                ? const Icon(Icons.check_circle, color: pine)
                                : null,
                            selected: selected == i,
                            onTap: () => setState(() => selected = i),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            AccountPage(register: true, role: roles[selected]),
                      ),
                    ),
                    child: const Text('Continue'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
