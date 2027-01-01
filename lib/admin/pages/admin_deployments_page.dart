import 'package:flutter/material.dart';

import '../../brand.dart';
import '../models/admin_deployment.dart';
import '../widgets/admin_widgets.dart';

class AdminDeploymentsPage extends StatelessWidget {
  const AdminDeploymentsPage({
    super.key,
    required this.deployments,
    required this.filter,
    required this.onFilterChanged,
    required this.onAddDeployment,
    required this.onShowDetail,
  });

  final List<AdminDeployment> deployments;
  final String filter;
  final ValueChanged<String> onFilterChanged;
  final VoidCallback onAddDeployment;
  final void Function(String title, String description) onShowDetail;

  static const _filters = ['All', 'Ongoing', 'Pending', 'Completed'];

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Wrap(
        spacing: 8,
        children: _filters
            .map(
              (value) => ChoiceChip(
                label: Text(value),
                selected: filter == value,
                onSelected: (_) => onFilterChanged(value),
                selectedColor: pine,
                labelStyle: TextStyle(
                  color: filter == value ? Colors.white : ink,
                ),
                showCheckmark: false,
              ),
            )
            .toList(),
      ),
      const SizedBox(height: 18),
      for (final deployment in deployments)
        if (filter == 'All' || deployment.status == filter)
          AdminListItem(
            icon: Icons.apartment,
            title: deployment.company,
            subtitle: '${deployment.interns} Interns · ${deployment.status}',
            onTap: () => onShowDetail(
              deployment.company,
              'Assigned interns · ${deployment.interns}\nDeployment status · ${deployment.status}',
            ),
          ),
      const SizedBox(height: 14),
      Align(
        alignment: Alignment.centerRight,
        child: FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: gold,
            foregroundColor: ink,
          ),
          onPressed: onAddDeployment,
          icon: const Icon(Icons.add),
          label: const Text('Add Deployment'),
        ),
      ),
    ],
  );
}
