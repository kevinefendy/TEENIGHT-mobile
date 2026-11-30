import 'package:flutter/material.dart';

/// Placeholder dashboard Kasir (diperluas dalam Phase 6).
class CashierDashboard extends StatelessWidget {
  const CashierDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cashier Dashboard'),
        centerTitle: true,
      ),
      body: const Center(
        child: Text('Cashier Dashboard'),
      ),
    );
  }
}
