import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../auth/login_screen.dart';
import 'manage_orders.dart';

class CashierDashboard extends StatefulWidget {
  const CashierDashboard({super.key});

  @override
  State<CashierDashboard> createState() => _CashierDashboardState();
}

class _CashierDashboardState extends State<CashierDashboard> {
  final ApiService _api = ApiService();
  bool loading = true;
  String? error;
  int totalOrders = 0;
  int pendingOrders = 0;
  int paidOrders = 0;
  int shippedOrders = 0;
  int completedOrders = 0;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      final token = await AuthService.instance.getToken();
      if (token != null) _api.setToken(token);
      final response = await _api.get('/orders');
      final data = response['data'];
      if (data == null || data is! List) throw ApiException('Invalid data');

      int total = data.length;
      int pending = 0, paid = 0, shipped = 0, completed = 0;
      for (final raw in data) {
        final o = raw as Map<String, dynamic>;
        final status = o['status']?.toString() ?? '';
        if (status == 'pending') pending++;
        if (status == 'paid') paid++;
        if (status == 'shipped') shipped++;
        if (status == 'completed') completed++;
      }

      if (!mounted) return;
      setState(() {
        totalOrders = total;
        pendingOrders = pending;
        paidOrders = paid;
        shippedOrders = shipped;
        completedOrders = completed;
        loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        error = e.message;
        loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        error = 'Failed to load dashboard.';
        loading = false;
      });
    }
  }

  Future<void> _logout() async {
    await AuthService.instance.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cashier Dashboard'),
        actions: [
          IconButton(onPressed: _logout, icon: const Icon(Icons.logout)),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : error != null
              ? Center(child: Text(error!))
              : RefreshIndicator(
                  onRefresh: _loadStats,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      const Text('Order Overview', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 16),
                      _StatCard(label: 'Total Orders', value: '$totalOrders'),
                      _StatCard(label: 'Pending', value: '$pendingOrders'),
                      _StatCard(label: 'Paid', value: '$paidOrders'),
                      _StatCard(label: 'Shipped', value: '$shippedOrders'),
                      _StatCard(label: 'Completed', value: '$completedOrders'),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const ManageOrdersScreen()),
                        ),
                        icon: const Icon(Icons.receipt_long),
                        label: const Text('Manage Orders'),
                      ),
                    ],
                  ),
                ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  const _StatCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 16)),
            Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
