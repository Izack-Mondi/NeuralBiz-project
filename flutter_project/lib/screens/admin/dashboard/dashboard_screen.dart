import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../admin/admin/auth/admin_auth_controller.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminAuthController>().admin;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome, ${admin?.displayName ?? 'Admin'}',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text('Signed in as ${admin?.role.label ?? 'Administrator'}.'),
          const SizedBox(height: 24),
          const Text('NeuralBiz admin dashboard is ready.'),
        ],
      ),
    );
  }
}
