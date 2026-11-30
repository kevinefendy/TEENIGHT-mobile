import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../auth/login_screen.dart';
import 'manage_products.dart';
import 'manage_accounts.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final ApiService _api = ApiService();
  bool loading = true;
  String? error;
  int totalOrders = 0;
  int pendingOrders = 0;
  int paidOrders = 0;
  int shippedOrders = 0;
  int completedOrders = 0;
  double totalSales = 0;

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
      if (data == null || data is! List) {
        throw ApiException('Invalid dashboard data');
      }

      int total = data.length;
      int pending = 0;
      int paid = 0;
      int shipped = 0;
      int completed = 0;
      double sales = 0;

      for (final raw in data) {
        final o = raw as Map<String, dynamic>;
        final status = o['status']?.toString() ?? '';
        final paymentStatus = o['payment_status']?.toString() ?? '';
        final price = (o['total_price'] is num)
            ? (o['total_price'] as num).toDouble()
            : double.tryParse('${o['total_price']}') ?? 0;

        if (status == 'pending') pending++;
        if (status == 'paid' || paymentStatus == 'paid') paid++;
        if (status == 'shipped') shipped++;
        if (status == 'completed') completed++;
        if (paymentStatus == 'paid' || status == 'paid' || status == 'shipped' || status == 'completed') {
          sales += price;
        }
      }

      if (!mounted) return;
      setState(() {
        totalOrders = total;
        pendingOrders = pending;
        paidOrders = paid;
        shippedOrders = shipped;
        completedOrders = completed;
        totalSales = sales;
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
        error = 'Failed to load dashboard data.';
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
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(onPressed: _logout, icon: const Icon(Icons.logout)),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(error!, style: const TextStyle(color: Colors.redAccent)),
                        const SizedBox(height: 16),
                        ElevatedButton(onPressed: _loadStats, child: const Text('Retry')),
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadStats,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      const Text(
                        'Overview',
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      _StatCard(label: 'Total Orders', value: '$totalOrders'),
                      _StatCard(label: 'Pending Orders', value: '$pendingOrders'),
                      _StatCard(label: 'Paid Orders', value: '$paidOrders'),
                      _StatCard(label: 'Shipped Orders', value: '$shippedOrders'),
                      _StatCard(label: 'Completed Orders', value: '$completedOrders'),
                      _StatCard(label: 'Total Sales', value: 'Rp ${totalSales.toStringAsFixed(0)}'),
                      const SizedBox(height: 24),
                      const Text(
                        'Management',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const ManageProductsScreen()),
                        ),
                        icon: const Icon(Icons.inventory_2),
                        label: const Text('Manage Products'),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const ManageAccountsScreen()),
                        ),
                        icon: const Icon(Icons.people),
                        label: const Text('Manage Accounts'),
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
