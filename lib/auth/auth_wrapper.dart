import 'package:flutter/material.dart';

import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../customer/home.dart';
import '../admin/dashboard.dart';
import '../cashier/dashboard.dart';
import 'login_screen.dart';

/// Menentukan layar yang ditampilkan berdasarkan status autentikasi dan role.
///
/// - Belum login: [LoginScreen]
/// - Sudah login customer: [CustomerHome]
/// - Sudah login admin: [AdminDashboard]
/// - Sudah login kasir: [CashierDashboard]
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<UserModel?>(
      valueListenable: AuthService.instance.userNotifier,
      builder: (context, user, _) {
        if (user == null) {
          return const LoginScreen();
        }

        switch (user.role) {
          case 'admin':
            return const AdminDashboard();
          case 'cashier':
            return const CashierDashboard();
          case 'customer':
          default:
            return const CustomerHome();
        }
      },
    );
  }
}
