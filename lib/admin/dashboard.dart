import 'package:flutter/material.dart';

/// Placeholder dashboard Admin (diperluas dalam Phase 5).
class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        centerTitle: true,
      ),
      body: const Center(
        child: Text('Admin Dashboard'),
      ),
    );
  }
}
