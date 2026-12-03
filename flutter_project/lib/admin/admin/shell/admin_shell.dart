import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../screens/admin/dashboard/dashboard_screen.dart';
import '../auth/admin_auth_controller.dart';
import 'admin_routes.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  AdminSection _section = AdminSection.dashboard;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    return Scaffold(
      appBar: AppBar(
        title: Text(_section.label),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            onPressed: () => context.read<AdminAuthController>().logout(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      drawer: wide ? null : Drawer(child: _sectionList(closeDrawer: true)),
      body: Row(
        children: [
          if (wide)
            SizedBox(width: 240, child: _sectionList(closeDrawer: false)),
          Expanded(
            child: _section == AdminSection.dashboard
                ? const AdminDashboardScreen()
                : Center(
                    child: Text('${_section.label} is not available yet.'),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _sectionList({required bool closeDrawer}) => ListView(
    children: [
      for (final section in AdminSection.values)
        ListTile(
          leading: Icon(section.icon),
          title: Text(section.label),
          trailing: section.isAvailable ? null : const Text('Soon'),
          selected: section == _section,
          onTap: () {
            setState(() => _section = section);
            if (closeDrawer) Navigator.of(context).pop();
          },
        ),
    ],
  );
}
