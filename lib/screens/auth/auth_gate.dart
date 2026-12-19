import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_routes.dart';
import '../../models/app_user.dart';
import '../../providers/auth_provider.dart';

/// Widget pembungkus awal: cek sesi lalu arahkan sesuai peran.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkSession());
  }

  Future<void> _checkSession() async {
    final auth = context.read<AuthProvider>();
    await auth.checkSession();
    if (!mounted) return;

    final user = auth.user;
    final route = user == null
        ? AppRoutes.login
        : (user.role == UserRole.owner
              ? AppRoutes.ownerShell
              : AppRoutes.userShell);

    Navigator.pushReplacementNamed(context, route);
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
