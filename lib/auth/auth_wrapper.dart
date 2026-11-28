
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../models/user_model.dart';
import 'login_screen.dart';

// Temporary dashboard imports.
// These will be replaced with real dashboards later.

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  Future<UserModel?> _checkSession() async {
    final token = await AuthService.getToken();

    if (token == null || token.isEmpty) {
      return null;
    }

    return await AuthService.getUser();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<UserModel?>(
      future: _checkSession(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasError || !snapshot.hasData) {
          return const LoginScreen();
        }

        final user = snapshot.data!;

        switch (user.role) {
          case 'admin':
            return const RoleHomePage(
              roleName: 'Admin',
            );

          case 'cashier':
            return const RoleHomePage(
              roleName: 'Cashier',
            );

          case 'customer':
            return const RoleHomePage(
              roleName: 'Customer',
            );

          default:
            return const LoginScreen();
        }
      },
    );
  }
}

// Temporary page until real dashboards are created.
class RoleHomePage extends StatelessWidget {
  final String roleName;

  const RoleHomePage({
    super.key,
    required this.roleName,
  });

  Future<void> _logout(BuildContext context) async {
    await AuthService.logout();

    if (!context.mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => const LoginScreen(),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('$roleName Dashboard'),
        actions: [
          IconButton(
            onPressed: () => _logout(context),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Center(
        child: Text(
          'Welcome to $roleName Dashboard!',
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
