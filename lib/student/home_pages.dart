import 'package:flutter/material.dart';

import '../brand.dart';
import '../shared/ui.dart';
import 'student_view.dart';
import 'widgets.dart';

class HomePages extends StatelessWidget {
  const HomePages({super.key, required this.view, required this.open});
  final StudentView view;
  final OpenStudentView open;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: switch (view) {
      StudentView.internship => [
        const PlacementSummary(),
        const SectionTitle('Rendered hours'),
        const SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '236 / 400 hrs',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 16),
              LinearProgressIndicator(value: .59, color: leaf, minHeight: 8),
              SizedBox(height: 18),
              Text(
                '164 hrs remaining     ·     30 verified days',
                style: TextStyle(color: muted, fontSize: 13),
              ),
            ],
          ),
        ),
        const SectionTitle('Deployment information'),
        const DetailRows({
          'Location': 'Tacloban City, Leyte',
          'Start date': '26 Jan 2027',
          'Schedule': 'Mon–Fri · 8 AM–5 PM',
          'Faculty coordinator': 'Ms. Santos',
        }),
        const SectionTitle('HTE supervisor'),
        SurfaceCard(
          child: RecordTile(
            'Mr. Reyes',
            subtitle: 'IT Department',
            icon: Icons.person_outline,
            onTap: () => open(StudentView.messages),
          ),
        ),
        PrimaryAction('View attendance', () => open(StudentView.attendance)),
        const SizedBox(height: 12),
        OutlineAction(
          'Explore available HTEs',
          () => open(StudentView.explore),
          icon: Icons.work_outline,
        ),
        OutlineAction(
          'My application & requirements',
          () => open(StudentView.application),
        ),
        OutlineAction(
          'Completion & portfolio',
          () => open(StudentView.completion),
        ),
      ],
      StudentView.preDeployment => [
        SurfaceCard(
          dark: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Expanded(child: Text('Internship status')),
                  StatusPill('Pre-deployment'),
                ],
              ),
              const SizedBox(height: 20),
              const Text('Get ready.', style: TextStyle(fontSize: 38)),
              const SizedBox(height: 12),
              const Text(
                'Find your HTE and complete the necessary requirements.',
                style: TextStyle(height: 1.5),
              ),
              const SizedBox(height: 20),
              OutlineAction(
                'Explore available HTEs',
                () => open(StudentView.explore),
                icon: Icons.work_outline,
              ),
            ],
          ),
        ),
        SectionTitle(
          'Your checklist',
          action: 'View all',
          onTap: () => open(StudentView.requirements),
        ),
        SurfaceCard(
          child: Column(
            children: [
              const Row(
                children: [
                  Expanded(
                    child: Text(
                      '3 / 5 requirements',
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  SizedBox(width: 10),
                  Text('60%', style: TextStyle(color: leaf)),
                ],
              ),
              const SizedBox(height: 16),
              const LinearProgressIndicator(
                value: .6,
                color: leaf,
                minHeight: 8,
              ),
              RecordTile(
                'Student profile',
                subtitle: 'Complete',
                status: 'Done',
                icon: Icons.check_circle_outline,
                onTap: () => open(StudentView.profile),
              ),
              const Divider(),
              RecordTile(
                'Medical certificate',
                subtitle: 'Upload required',
                status: 'To do',
                onTap: () => open(StudentView.upload),
              ),
              const Divider(),
              RecordTile(
                'HTE application',
                subtitle: 'No active application',
                icon: Icons.work_outline,
                onTap: () => open(StudentView.explore),
              ),
            ],
          ),
        ),
        SectionTitle(
          'Available HTEs',
          action: 'Browse',
          onTap: () => open(StudentView.explore),
        ),
        SurfaceCard(
          child: RecordTile(
            'Northpoint IT Solutions',
            subtitle: 'IT Support · Tacloban City',
            icon: Icons.apartment,
            onTap: () => open(StudentView.placement),
          ),
        ),
      ],
      _ => [
        HoursCard(
          actions: [
            Row(
              children: [
                Expanded(
                  child: OutlineAction(
                    'Time out',
                    () => open(StudentView.verify),
                    icon: Icons.schedule,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlineAction(
                    'Weekly report',
                    () => open(StudentView.writeReport),
                    icon: Icons.description_outlined,
                  ),
                ),
              ],
            ),
          ],
        ),
        SectionTitle(
          'Current internship',
          action: 'Details ›',
          onTap: () => open(StudentView.internship),
        ),
        const PlacementSummary(),
        SectionTitle(
          'Needs your attention',
          action: 'View all',
          onTap: () => open(StudentView.notifications),
        ),
        SurfaceCard(
          child: Column(
            children: [
              RecordTile(
                'Weekly report · Week 6',
                subtitle: 'Due Friday, Feb 26',
                status: 'Draft',
                onTap: () => open(StudentView.writeReport),
              ),
              const Divider(),
              RecordTile(
                'Attendance verified',
                subtitle: 'Yesterday · 8 hours',
                status: 'Verified',
                icon: Icons.check_circle_outline,
                onTap: () => open(StudentView.history),
              ),
            ],
          ),
        ),
        SectionTitle(
          'Recent activity',
          action: 'See all',
          onTap: () => open(StudentView.notifications),
        ),
        RecordTile(
          'MOA and deployment approved',
          subtitle: 'Jan 26, 2027',
          icon: Icons.notifications_none,
          onTap: () => open(StudentView.internship),
        ),
      ],
    },
  );
}
