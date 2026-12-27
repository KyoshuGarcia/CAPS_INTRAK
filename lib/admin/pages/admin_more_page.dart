import 'package:flutter/material.dart';

import '../widgets/admin_widgets.dart';

class AdminMorePage extends StatelessWidget {
  const AdminMorePage({
    super.key,
    required this.onOpenDeployments,
    required this.onOpenFaculty,
    required this.onOpenReports,
    required this.onShowDetail,
    required this.onSignOut,
  });

  final VoidCallback onOpenDeployments;
  final VoidCallback onOpenFaculty;
  final VoidCallback onOpenReports;
  final void Function(String title, String description) onShowDetail;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final sections = [
      (
        icon: Icons.handshake_outlined,
        title: 'HTE Management',
        subtitle: 'Host training establishments',
        onTap: onOpenDeployments,
      ),
      (
        icon: Icons.school_outlined,
        title: 'Faculty Management',
        subtitle: 'Coordinators and assignments',
        onTap: onOpenFaculty,
      ),
      (
        icon: Icons.folder_outlined,
        title: 'Internship Records',
        subtitle: 'Documents and completion records',
        onTap: onOpenReports,
      ),
      (
        icon: Icons.history,
        title: 'Activity Logs',
        subtitle: 'Review recent system activity',
        onTap: () => onShowDetail(
          'Activity Logs',
          'Deployment approved · Juan Dela Cruz\nReport submitted · Carlos Reyes',
        ),
      ),
      (
        icon: Icons.settings_outlined,
        title: 'System Settings',
        subtitle: 'Application and account preferences',
        onTap: () => onShowDetail(
          'System Settings',
          'INTRAK · Administrator preview\nConnected account settings will be available with authentication.',
        ),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final section in sections)
          AdminListItem(
            icon: section.icon,
            title: section.title,
            subtitle: section.subtitle,
            onTap: section.onTap,
          ),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: onSignOut,
          icon: const Icon(Icons.logout),
          label: const Text('Sign out'),
        ),
      ],
    );
  }
}
