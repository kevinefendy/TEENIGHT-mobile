import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../services/auth_service.dart';
import 'order_detail.dart';

class ManageOrdersScreen extends StatefulWidget {
  const ManageOrdersScreen({super.key});

  @override
  State<ManageOrdersScreen> createState() => _ManageOrdersScreenState();
}

class _ManageOrdersScreenState extends State<ManageOrdersScreen> {
  final ApiService _api = ApiService();
  List<dynamic> orders = [];
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final token = await AuthService.instance.getToken();
      if (token != null) _api.setToken(token);
      final response = await _api.get('/orders');
      final data = response['data'];
      if (data == null || data is! List) throw ApiException('Invalid orders data');
      if (!mounted) return;
      setState(() {
        orders = data;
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
        error = 'Failed to load orders.';
        loading = false;
      });
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'paid':
        return Colors.green;
      case 'shipped':
        return Colors.blue;
      case 'completed':
        return Colors.teal;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Orders')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : error != null
              ? Center(child: Text(error!))
              : RefreshIndicator(
                  onRefresh: _loadOrders,
                  child: ListView.builder(
                    itemCount: orders.length,
                    itemBuilder: (_, i) {
                      final o = orders[i] as Map<String, dynamic>;
                      final status = o['status']?.toString() ?? '';
                      final paymentStatus = o['payment_status']?.toString() ?? '';
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: ListTile(
                          title: Text(o['order_code']?.toString() ?? ''),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(o['name']?.toString() ?? ''),
                              Text('Rp ${o['total_price']?.toString() ?? '0'}'),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Chip(
                                    label: Text(status),
                                    backgroundColor: _statusColor(status).withValues(alpha: 0.2),
                                    labelStyle: TextStyle(color: _statusColor(status)),
                                  ),
                                  const SizedBox(width: 8),
                                  Chip(
                                    label: Text(paymentStatus),
                                    backgroundColor: _statusColor(paymentStatus).withValues(alpha: 0.2),
                                    labelStyle: TextStyle(color: _statusColor(paymentStatus)),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => CashierOrderDetailScreen(
                                  orderId: int.parse(o['id'].toString()),
                                ),
                              ),
                            );
                            _loadOrders();
                          },
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
