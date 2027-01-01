import 'package:flutter/material.dart';

import '../auth/access_guard.dart';
import '../auth/auth_controller.dart';

import '../brand.dart';
import '../shared/ui.dart';
import 'student_view.dart';
import 'widgets.dart';

class AccountPages extends StatefulWidget {
  const AccountPages({super.key, required this.view, required this.open});
  final StudentView view;
  final OpenStudentView open;
  @override
  State<AccountPages> createState() => _AccountPagesState();
}

class _AccountPagesState extends State<AccountPages> {
  String filter = 'All';
  final message = TextEditingController();
  final List<String> drafts = [];
  bool notifications = true;
  @override
  void dispose() {
    message.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: switch (widget.view) {
      StudentView.notifications => updates(),
      StudentView.messages => messages(context),
      StudentView.completion => completion(context),
      StudentView.editProfile => edit(context),
      _ => profile(context),
    },
  );
  List<Widget> updates() => [
    FilterChips(
      options: const ['All', 'Unread'],
      value: filter,
      onChanged: (value) => setState(() => filter = value),
    ),
    const SectionTitle('Today'),
    SurfaceCard(
      child: Column(
        children: [
          RecordTile(
            'Attendance verified',
            subtitle: 'Your Feb 22 record has been approved.',
            icon: Icons.check_circle_outline,
            onTap: () => widget.open(StudentView.history),
          ),
          const Divider(),
          RecordTile(
            'Weekly report due soon',
            subtitle: 'Week 6 · Due Feb 26',
            onTap: () => widget.open(StudentView.writeReport),
          ),
          const Divider(),
          RecordTile(
            'New supervisor feedback',
            subtitle: 'Mr. Reyes reviewed your Week 5 report.',
            icon: Icons.chat_bubble_outline,
            onTap: () => widget.open(StudentView.performance),
          ),
        ],
      ),
    ),
    if (filter == 'All') ...[
      const SectionTitle('Earlier'),
      SurfaceCard(
        child: Column(
          children: [
            RecordTile(
              'Application accepted',
              subtitle: 'Northpoint IT Solutions · Jan 12',
              icon: Icons.work_outline,
              onTap: () => widget.open(StudentView.application),
            ),
            const Divider(),
            RecordTile(
              'Medical certificate needs revision',
              subtitle: 'Please submit a clear copy. · Jan 11',
              onTap: () => widget.open(StudentView.upload),
            ),
            const Divider(),
            RecordTile(
              'Internship schedule posted',
              subtitle: 'Deployment · Jan 26',
              icon: Icons.calendar_month_outlined,
              onTap: () => widget.open(StudentView.internship),
            ),
            const Divider(),
            RecordTile(
              'Completion checklist available',
              subtitle: 'Review completion requirements.',
              icon: Icons.workspace_premium_outlined,
              onTap: () => widget.open(StudentView.completion),
            ),
          ],
        ),
      ),
    ],
  ];
  Widget bubble(String text, String time, bool mine) => Align(
    alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
    child: Container(
      constraints: const BoxConstraints(maxWidth: 300),
      padding: const EdgeInsets.all(17),
      margin: EdgeInsets.only(
        bottom: 12,
        left: mine ? 35 : 0,
        right: mine ? 0 : 35,
      ),
      decoration: BoxDecoration(
        color: mine ? pine : softSurface,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            text,
            style: TextStyle(color: mine ? Colors.white : leaf, height: 1.5),
          ),
          const SizedBox(height: 10),
          Text(
            time,
            style: TextStyle(
              fontSize: 10,
              color: mine ? const Color(0xffbdcec4) : muted,
            ),
          ),
        ],
      ),
    ),
  );
  List<Widget> messages(BuildContext context) => [
    const RecordTile(
      'Mr. Reyes',
      subtitle: 'HTE Supervisor · Northpoint IT Solutions',
      icon: Icons.person_outline,
    ),
    const Divider(),
    const Padding(
      padding: EdgeInsets.all(15),
      child: Center(
        child: Text(
          'Tuesday, February 23',
          style: TextStyle(color: muted, fontSize: 12),
        ),
      ),
    ),
    bubble(
      'Hi Alex, please make sure to include the troubleshooting tasks in this week’s report.',
      '9:10 AM',
      false,
    ),
    bubble(
      'Noted, Sir. I will add the workstation and printer support activities.',
      '9:12 AM',
      true,
    ),
    bubble('Great. We can review your progress this Friday.', '9:15 AM', false),
    for (final text in drafts) bubble(text, 'Local preview · Not sent', true),
    const SectionTitle('Upcoming consultation'),
    SurfaceCard(
      child: Column(
        children: [
          const RecordTile(
            'Progress check-in',
            subtitle: 'Fri, Feb 26 · 3:00 PM',
            icon: Icons.calendar_month_outlined,
          ),
          OutlineAction(
            'View meeting details',
            () => showDialog<void>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Progress check-in'),
                content: const Text(
                  'Friday, 26 February 2027\n3:00 PM\nWith Mr. Reyes\n\nMeeting location or online link will appear here.',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Close'),
                  ),
                ],
              ),
            ),
            icon: Icons.calendar_month_outlined,
          ),
        ],
      ),
    ),
    const SizedBox(height: 25),
    TextField(
      controller: message,
      minLines: 1,
      maxLines: 4,
      decoration: InputDecoration(
        hintText: 'Write a message...',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(25)),
        suffixIcon: IconButton.filled(
          tooltip: 'Preview message',
          onPressed: () {
            if (message.text.trim().isNotEmpty) {
              setState(() {
                drafts.add(message.text.trim());
                message.clear();
              });
            }
          },
          icon: const Icon(Icons.send_outlined),
        ),
      ),
    ),
  ];
  List<Widget> completion(BuildContext context) => [
    const HoursCard(complete: true),
    const SectionTitle('Completion checklist'),
    const SurfaceCard(
      child: Column(
        children: [
          RecordTile(
            'Required hours verified',
            subtitle: '400 hours',
            icon: Icons.check_circle_outline,
            status: 'Done',
          ),
          Divider(),
          RecordTile(
            'Weekly reports reviewed',
            subtitle: 'All submitted reports',
            icon: Icons.check_circle_outline,
            status: 'Done',
          ),
          Divider(),
          RecordTile(
            'Final HTE evaluation',
            subtitle: 'Submitted by supervisor',
            icon: Icons.check_circle_outline,
            status: 'Done',
          ),
          Divider(),
          RecordTile(
            'Completion certificate',
            subtitle: 'Prepared by HTE',
            icon: Icons.workspace_premium_outlined,
            status: 'School review',
          ),
        ],
      ),
    ),
    const InfoNote(
      'Awaiting school approval',
      'Your status becomes Completed after the school approves the completion document.',
    ),
    const SectionTitle('Internship portfolio'),
    SurfaceCard(
      child: Column(
        children: [
          RecordTile(
            'OJT portfolio',
            subtitle: 'Verified records & report summary',
            onTap: () => previewNotice(context, 'Portfolio preview'),
          ),
          const Divider(),
          OutlineAction(
            'Export portfolio',
            () => previewNotice(context, 'Portfolio export'),
            icon: Icons.download_outlined,
          ),
        ],
      ),
    ),
  ];
  List<Widget> profile(BuildContext context) => [
    Center(
      child: CircleAvatar(
        radius: 34,
        backgroundColor: Color(0xffdaeade),
        child: Text(
          AuthController.instance.identity?.initials ?? '',
          style: TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.w700,
            color: leaf,
          ),
        ),
      ),
    ),
    const SizedBox(height: 14),
    Center(
      child: Text(
        AuthController.instance.identity?.displayName ?? '',
        style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
      ),
    ),
    Center(
      child: Text(
        '${AuthController.instance.identity?.program ?? ''} ${AuthController.instance.identity?.section ?? ''}',
        style: const TextStyle(color: muted),
      ),
    ),
    const SizedBox(height: 8),
    const Center(child: StatusPill('Student')),
    const SizedBox(height: 14),
    OutlineAction(
      'Edit profile',
      () => widget.open(StudentView.editProfile),
      icon: Icons.edit_outlined,
    ),
    const SectionTitle('Student information'),
    DetailRows({
      'Student ID': AuthController.instance.identity?.studentId ?? '',
      'Email': AuthController.instance.identity?.email ?? '',
      'Program': AuthController.instance.identity?.program ?? '',
      'Section': AuthController.instance.identity?.section ?? '',
    }),
    const SectionTitle('Account & preferences'),
    SurfaceCard(
      child: Column(
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: notifications,
            onChanged: (value) => setState(() => notifications = value),
            title: const Text(
              'Notification settings',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            secondary: const Icon(Icons.notifications_none),
          ),
          const Divider(),
          RecordTile(
            'Password & security',
            icon: Icons.lock_outline,
            onTap: () => previewNotice(context, 'Password settings'),
          ),
          const Divider(),
          RecordTile(
            'Privacy & data',
            icon: Icons.verified_user_outlined,
            onTap: () => showDialog<void>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Privacy & data'),
                content: const Text(
                  'This design preview uses illustrative student records. Camera, location, file uploads and online services are not connected.',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Close'),
                  ),
                ],
              ),
            ),
          ),
          const Divider(),
          RecordTile(
            'Help & support',
            icon: Icons.help_outline,
            onTap: () => widget.open(StudentView.messages),
          ),
        ],
      ),
    ),
    const SectionTitle('Preview another stage'),
    OutlineAction(
      'Pre-deployment dashboard',
      () => widget.open(StudentView.preDeployment),
    ),
    OutlineAction(
      'Completion & portfolio',
      () => widget.open(StudentView.completion),
    ),
    OutlineAction('Career suggestions', () => widget.open(StudentView.careers)),
    OutlineAction(
      'Sign out',
      () => signOutAndReturn(context),
      icon: Icons.logout,
    ),
    const Center(
      child: Text(
        'Illustrative student data',
        style: TextStyle(color: muted, fontSize: 11),
      ),
    ),
  ];
  List<Widget> edit(BuildContext context) => [
    const LabeledField('Full name', initialValue: 'Alex Garcia'),
    const LabeledField('Student ID', initialValue: 'A25-01-01234'),
    const LabeledField('School email', initialValue: 'alex.garcia@vsu.edu.ph'),
    const LabeledField('Program', initialValue: 'BSIT'),
    const LabeledField('Year & section', initialValue: '3A'),
    PrimaryAction(
      'Save changes',
      () => previewNotice(context, 'Profile changes'),
    ),
  ];
}
