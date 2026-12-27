import 'package:flutter/material.dart';

import '../brand.dart';
import 'models/admin_deployment.dart';
import 'pages/admin_deployments_page.dart';
import 'pages/admin_more_page.dart';
import 'pages/admin_overview_page.dart';
import 'pages/admin_reports_page.dart';
import 'pages/admin_users_page.dart';
import 'widgets/add_deployment_dialog.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  static const _tabs = ['Overview', 'Users', 'Deployments', 'Reports', 'More'];
  static const _icons = [
    Icons.home_outlined,
    Icons.people_outline,
    Icons.school_outlined,
    Icons.assessment_outlined,
    Icons.more_horiz,
  ];

  int _selectedTab = 0;
  String _deploymentFilter = 'All';
  String _userQuery = '';
  final _userSearchController = TextEditingController();
  final _deployments = <AdminDeployment>[
    const AdminDeployment(
      company: 'TechSolutions Inc.',
      interns: 12,
      status: 'Ongoing',
    ),
    const AdminDeployment(
      company: 'Leyte IT Services',
      interns: 8,
      status: 'Pending',
    ),
    const AdminDeployment(
      company: 'VSU ICT Center',
      interns: 6,
      status: 'Completed',
    ),
    const AdminDeployment(
      company: 'DataWorks Corp.',
      interns: 10,
      status: 'Ongoing',
    ),
  ];

  @override
  void dispose() {
    _userSearchController.dispose();
    super.dispose();
  }

  void _showDetail(String title, String description) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 14),
              Text(description, style: const TextStyle(height: 1.6)),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Done'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _addDeployment() async {
    final deployment = await showDialog<AdminDeployment>(
      context: context,
      builder: (_) => const AddDeploymentDialog(),
    );

    if (deployment == null || !mounted) return;
    setState(() {
      _deployments.add(deployment);
      _deploymentFilter = 'All';
    });
  }

  void _selectStatistic(int index) {
    setState(() {
      _selectedTab = index == 0 ? 1 : 2;
      _deploymentFilter = index == 2
          ? 'Pending'
          : index == 3
          ? 'Completed'
          : 'Ongoing';
    });
  }

  void _showDeployments() {
    setState(() {
      _selectedTab = 2;
      _deploymentFilter = 'All';
    });
  }

  void _showFacultyUsers() {
    setState(() {
      _selectedTab = 1;
      _userQuery = 'Faculty';
      _userSearchController.text = _userQuery;
    });
  }

  Widget _selectedPage() => switch (_selectedTab) {
    0 => AdminOverviewPage(
      onSelectStatistic: _selectStatistic,
      onShowDetail: _showDetail,
      onShowDeployments: _showDeployments,
    ),
    1 => AdminUsersPage(
      controller: _userSearchController,
      query: _userQuery,
      onQueryChanged: (query) => setState(() => _userQuery = query),
      onShowDetail: _showDetail,
    ),
    2 => AdminDeploymentsPage(
      deployments: _deployments,
      filter: _deploymentFilter,
      onFilterChanged: (filter) => setState(() => _deploymentFilter = filter),
      onAddDeployment: _addDeployment,
      onShowDetail: _showDetail,
    ),
    3 => AdminReportsPage(
      deployments: _deployments,
      onShowDetail: _showDetail,
    ),
    _ => AdminMorePage(
      onOpenDeployments: _showDeployments,
      onOpenFaculty: _showFacultyUsers,
      onOpenReports: () => setState(() => _selectedTab = 3),
      onShowDetail: _showDetail,
      onSignOut: () => Navigator.of(context).pop(),
    ),
  };

  @override
  Widget build(BuildContext context) => Scaffold(
    extendBody: true,
    backgroundColor: const Color(0xfff4f6f5),
    appBar: AppBar(
      backgroundColor: pine,
      foregroundColor: Colors.white,
      automaticallyImplyLeading: false,
      toolbarHeight: 72,
      title: _selectedTab == 0
          ? const Text(
              'INTRAK',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                letterSpacing: 1.5,
                color: gold,
              ),
            )
          : Text(
              _tabs[_selectedTab],
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
      actions: _selectedTab == 0
          ? [
              IconButton(
                tooltip: 'Notifications',
                onPressed: () => _showDetail(
                  'Notifications',
                  'Juan Dela Cruz · Deployment approved\nCarlos Reyes · New report submitted',
                ),
                icon: const Badge(child: Icon(Icons.notifications_outlined)),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: IconButton(
                  tooltip: 'Admin profile',
                  onPressed: () => _showDetail(
                    'Administrator',
                    'INTRAK administrator workspace\nDesign preview with sample data',
                  ),
                  icon: const CircleAvatar(
                    radius: 17,
                    backgroundColor: Color(0xffe4eddf),
                    child: Text(
                      'A',
                      style: TextStyle(
                        color: pine,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ]
          : null,
    ),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: ListView(
          key: ValueKey(_selectedTab),
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 130),
          children: [_selectedPage()],
        ),
      ),
    ),
    bottomNavigationBar: SafeArea(
      minimum: const EdgeInsets.fromLTRB(12, 0, 12, 16),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(32),
              border: Border.all(color: const Color(0xffe0e8e2)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x23002b16),
                  blurRadius: 24,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(7),
              child: Row(
                children: List.generate(
                  _tabs.length,
                  (index) => Expanded(
                    child: Semantics(
                      selected: _selectedTab == index,
                      button: true,
                      label: _tabs[index],
                      child: InkWell(
                        borderRadius: BorderRadius.circular(26),
                        onTap: () => setState(() => _selectedTab = index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: _selectedTab == index
                                ? pine
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(26),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _icons[index],
                                color: _selectedTab == index
                                    ? Colors.white
                                    : muted,
                                size: 23,
                              ),
                              const SizedBox(height: 4),
                              FittedBox(
                                child: Text(
                                  _tabs[index],
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: _selectedTab == index
                                        ? Colors.white
                                        : muted,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
