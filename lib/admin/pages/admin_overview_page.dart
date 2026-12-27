import 'package:flutter/material.dart';

import '../../brand.dart';
import '../widgets/admin_widgets.dart';

class AdminOverviewPage extends StatelessWidget {
  const AdminOverviewPage({
    super.key,
    required this.onSelectStatistic,
    required this.onShowDetail,
    required this.onShowDeployments,
  });

  final ValueChanged<int> onSelectStatistic;
  final void Function(String title, String description) onShowDetail;
  final VoidCallback onShowDeployments;

  static const _statistics = [
    (icon: Icons.groups, value: '248', label: 'Students'),
    (icon: Icons.work, value: '186', label: 'Active Interns'),
    (icon: Icons.schedule, value: '32', label: 'Pending'),
    (icon: Icons.check_circle, value: '42', label: 'Completed'),
  ];

  static const _activities = [
    (
      icon: Icons.check_circle_outline,
      title: 'Deployment approved',
      subtitle: 'Juan Dela Cruz · 10 min ago',
      description: 'Juan Dela Cruz was assigned to TechSolutions Inc.',
    ),
    (
      icon: Icons.description_outlined,
      title: 'Internship applied',
      subtitle: 'Maria Santos · 25 min ago',
      description: 'Maria Santos submitted an internship application.',
    ),
    (
      icon: Icons.upload_file,
      title: 'Report submitted',
      subtitle: 'Carlos Reyes · 1 hr ago',
      description: 'Carlos Reyes submitted a weekly accomplishment report.',
    ),
    (
      icon: Icons.apartment,
      title: 'HTE added',
      subtitle: 'TechSolutions Inc. · 2 hr ago',
      description: 'TechSolutions Inc. was added to the HTE directory.',
    ),
  ];

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Text('Good day, Admin!', style: TextStyle(fontSize: 14)),
      const SizedBox(height: 3),
      const Text(
        'Dashboard',
        style: TextStyle(
          fontSize: 29,
          fontWeight: FontWeight.w800,
          letterSpacing: -.8,
        ),
      ),
      const SizedBox(height: 18),
      LayoutBuilder(
        builder: (context, constraints) => Wrap(
          spacing: 12,
          children: List.generate(
            _statistics.length,
            (index) => SizedBox(
              width: (constraints.maxWidth - 12) / 2,
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => onSelectStatistic(index),
                child: AdminPanel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        _statistics[index].icon,
                        color: index == 2 ? const Color(0xffddac00) : pine,
                        size: 28,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _statistics[index].value,
                        style: const TextStyle(
                          fontSize: 27,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        _statistics[index].label,
                        style: const TextStyle(color: muted, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      AdminPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Expanded(
                  child: Text(
                    'Deployment Progress',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                Text('75%', style: TextStyle(fontWeight: FontWeight.w800)),
              ],
            ),
            const SizedBox(height: 18),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: const Row(
                children: [
                  Expanded(
                    flex: 75,
                    child: SizedBox(
                      height: 9,
                      child: ColoredBox(color: Color(0xff087038)),
                    ),
                  ),
                  Expanded(
                    flex: 15,
                    child: SizedBox(height: 9, child: ColoredBox(color: gold)),
                  ),
                  Expanded(
                    flex: 10,
                    child: SizedBox(
                      height: 9,
                      child: ColoredBox(color: Color(0xffdfe7e2)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              '75% of current placements are active',
              style: TextStyle(color: muted, fontSize: 12),
            ),
          ],
        ),
      ),
      AdminSectionHeading(
        title: 'Recent Activity',
        onViewAll: () => onShowDetail(
          'Activity Logs',
          'Deployment approved · Juan Dela Cruz\nInternship applied · Maria Santos\nReport submitted · Carlos Reyes\nHTE added · TechSolutions Inc.',
        ),
      ),
      for (final activity in _activities)
        AdminListItem(
          icon: activity.icon,
          title: activity.title,
          subtitle: activity.subtitle,
          onTap: () => onShowDetail('Activity details', activity.description),
        ),
      AdminSectionHeading(
        title: 'Recent Deployments',
        onViewAll: onShowDeployments,
      ),
      AdminListItem(
        icon: Icons.person_outline,
        title: 'Juan Dela Cruz',
        subtitle: 'TechSolutions Inc.',
        onTap: () => onShowDetail(
          'Juan Dela Cruz',
          'HTE · TechSolutions Inc.\nStatus · Ongoing',
        ),
        status: 'Ongoing',
      ),
      AdminListItem(
        icon: Icons.person_outline,
        title: 'Maria Santos',
        subtitle: 'Leyte IT Services',
        onTap: () => onShowDetail(
          'Maria Santos',
          'HTE · Leyte IT Services\nStatus · Pending',
        ),
        status: 'Pending',
      ),
      const Text(
        'Sample data · Admin design preview',
        textAlign: TextAlign.center,
        style: TextStyle(color: muted, fontSize: 12),
      ),
    ],
  );
}
