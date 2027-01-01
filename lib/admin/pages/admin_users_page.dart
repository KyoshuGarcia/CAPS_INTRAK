import 'package:flutter/material.dart';

import '../widgets/admin_widgets.dart';

class AdminUsersPage extends StatelessWidget {
  const AdminUsersPage({
    super.key,
    required this.controller,
    required this.query,
    required this.onQueryChanged,
    required this.onShowDetail,
  });

  final TextEditingController controller;
  final String query;
  final ValueChanged<String> onQueryChanged;
  final void Function(String title, String description) onShowDetail;

  static const _categories = [
    (icon: Icons.groups, name: 'Students / Interns', count: 248),
    (icon: Icons.supervisor_account, name: 'HTE Supervisors', count: 56),
    (icon: Icons.school, name: 'Faculty Coordinators', count: 12),
    (icon: Icons.person, name: 'Administrators', count: 3),
  ];

  @override
  Widget build(BuildContext context) {
    final matchingCategories = _categories
        .where(
          (category) =>
              category.name.toLowerCase().contains(query.toLowerCase()),
        )
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: controller,
          onChanged: onQueryChanged,
          decoration: InputDecoration(
            hintText: 'Search users...',
            prefixIcon: const Icon(Icons.search),
            filled: true,
            fillColor: const Color(0xffe9edeb),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 22),
        for (final category in matchingCategories)
          AdminListItem(
            icon: category.icon,
            title: category.name,
            subtitle: '${category.count} users',
            onTap: () => onShowDetail(
              category.name,
              '${category.count} accounts in this sample category.\n\nUser records will be connected when the backend is added.',
            ),
          ),
        if (matchingCategories.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Text('No matching user categories. Try another search.'),
          ),
      ],
    );
  }
}
