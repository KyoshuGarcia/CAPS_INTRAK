import 'package:flutter/material.dart';

import '../brand.dart';
import '../account_access.dart';
import '../auth/access_guard.dart';
import '../auth/auth_controller.dart';
import '../shared/ui.dart';
import 'student_view.dart';
import 'home_pages.dart';
import 'placement_pages.dart';
import 'attendance_pages.dart';
import 'report_pages.dart';
import 'account_pages.dart';

class StudentDashboard extends StatefulWidget {
  const StudentDashboard({super.key, this.initialView = StudentView.home});
  final StudentView initialView;
  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  final draft = ReportDraft();
  late final List<StudentView> history = [widget.initialView];
  StudentView get view => history.last;
  void open(StudentView next) => setState(() => history.add(next));
  void back() {
    if (history.length > 1) {
      setState(() => history.removeLast());
    } else {
      setState(() => history[0] = StudentView.home);
    }
  }

  void selectTab(int tab) => setState(() {
    history.clear();
    history.add(
      [
        StudentView.home,
        StudentView.internship,
        StudentView.attendance,
        StudentView.reports,
        StudentView.profile,
      ][tab],
    );
  });
  Widget content() => switch (view) {
    StudentView.home ||
    StudentView.preDeployment ||
    StudentView.internship => HomePages(view: view, open: open),
    StudentView.explore ||
    StudentView.placement ||
    StudentView.application ||
    StudentView.requirements ||
    StudentView.upload => PlacementPages(view: view, open: open),
    StudentView.attendance ||
    StudentView.verify ||
    StudentView.history ||
    StudentView.exception => AttendancePages(view: view, open: open),
    StudentView.reports ||
    StudentView.writeReport ||
    StudentView.reviewReport ||
    StudentView.performance ||
    StudentView.careers => ReportPages(view: view, open: open, draft: draft),
    _ => AccountPages(view: view, open: open),
  };
  @override
  Widget build(BuildContext context) {
    final account = AuthController.instance.identity;
    final home = view == StudentView.home || view == StudentView.preDeployment;
    return AccessGuard(
      role: AccountRole.student,
      child: PopScope(
        canPop: history.length == 1,
        onPopInvokedWithResult: (popped, result) {
          if (!popped) back();
        },
        child: Scaffold(
          extendBody: true,
          appBar: AppBar(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.white,
            toolbarHeight: home ? 84 : 72,
            automaticallyImplyLeading: false,
            leading: home
                ? null
                : Padding(
                    padding: const EdgeInsets.only(left: 10),
                    child: IconButton.filledTonal(
                      onPressed: back,
                      icon: const Icon(Icons.arrow_back),
                      tooltip: 'Back',
                      style: IconButton.styleFrom(backgroundColor: softSurface),
                    ),
                  ),
            centerTitle: !home,
            title: home
                ? Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: Color(0xffdaeade),
                        child: Text(
                          account?.initials ?? '',
                          style: TextStyle(
                            color: leaf,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hello, ${account?.displayName.split(' ').first ?? 'Student'}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '${account?.program ?? ''} ${account?.section ?? ''} · Student',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 11, color: muted),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                : Text(
                    view.title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
            actions: home
                ? [
                    Padding(
                      padding: const EdgeInsets.only(right: 15),
                      child: IconButton.filledTonal(
                        tooltip: 'Notifications',
                        onPressed: () => open(StudentView.notifications),
                        style: IconButton.styleFrom(
                          backgroundColor: softSurface,
                        ),
                        icon: const Badge(
                          smallSize: 6,
                          child: Icon(Icons.notifications_none),
                        ),
                      ),
                    ),
                  ]
                : null,
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                key: ValueKey(view),
                padding: EdgeInsets.fromLTRB(
                  20,
                  8,
                  20,
                  view.navigation ? 125 : 28,
                ),
                children: [KeyedSubtree(key: ValueKey(view), child: content())],
              ),
            ),
          ),
          bottomNavigationBar: view.navigation
              ? FloatingNav(
                  labels: const [
                    'Home',
                    'Internship',
                    'Attendance',
                    'Reports',
                    'Profile',
                  ],
                  icons: const [
                    Icons.home_outlined,
                    Icons.work_outline,
                    Icons.schedule,
                    Icons.description_outlined,
                    Icons.person_outline,
                  ],
                  selected: view.tab,
                  onSelected: selectTab,
                )
              : null,
        ),
      ),
    );
  }
}
