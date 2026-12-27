import 'package:flutter/material.dart';

import '../../brand.dart';
import '../models/admin_deployment.dart';
import '../widgets/admin_widgets.dart';

class AdminReportsPage extends StatelessWidget {
  const AdminReportsPage({
    super.key,
    required this.deployments,
    required this.onShowDetail,
  });

  final List<AdminDeployment> deployments;
  final void Function(String title, String description) onShowDetail;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Text(
        'Internship reports',
        style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 8),
      const Text(
        'Review progress across your internship program.',
        style: TextStyle(color: muted),
      ),
      const SizedBox(height: 22),
      AdminListItem(
        icon: Icons.assessment_outlined,
        title: 'Deployment Summary',
        subtitle: 'Placements and internship status',
        onTap: () => onShowDetail(
          'Deployment Summary',
          '${deployments.length} sample host companies\n${deployments.fold<int>(0, (total, entry) => total + entry.interns)} assigned interns in this preview',
        ),
      ),
      AdminListItem(
        icon: Icons.schedule,
        title: 'Attendance & Hours',
        subtitle: 'Verified attendance and rendered hours',
        onTap: () => onShowDetail(
          'Attendance & Hours',
          'No verified attendance records are connected yet.',
        ),
      ),
      AdminListItem(
        icon: Icons.description_outlined,
        title: 'Weekly Accomplishments',
        subtitle: 'Submitted reports and review status',
        onTap: () => onShowDetail(
          'Weekly Accomplishments',
          'Sample submission\nCarlos Reyes · Weekly accomplishment report\nStatus · Pending review',
        ),
      ),
    ],
  );
}
