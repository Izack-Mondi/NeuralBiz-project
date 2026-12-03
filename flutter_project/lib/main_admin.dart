import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'admin/admin/auth/admin_auth_controller.dart';
import 'admin/admin/core/admin_api_client.dart';
import 'admin/admin/core/admin_session_store.dart';
import 'admin/admin_login_screen.dart';
import 'admin/admin/shell/admin_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final api = AdminApiClient();
  final auth = AdminAuthController(api: api, store: AdminSessionStore());
  runApp(
    ChangeNotifierProvider.value(value: auth, child: const NeuralBizAdminApp()),
  );
}

class NeuralBizAdminApp extends StatelessWidget {
  const NeuralBizAdminApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'NeuralBiz Admin',
    debugShowCheckedModeBanner: false,
    theme: ThemeData.dark(),
    home: Consumer<AdminAuthController>(
      builder: (context, auth, _) =>
          auth.isAdmin ? const AdminShell() : const AdminLoginScreen(),
    ),
  );
}
