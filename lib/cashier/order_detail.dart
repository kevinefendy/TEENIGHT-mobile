import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../services/auth_service.dart';

class CashierOrderDetailScreen extends StatefulWidget {
  final int orderId;

  const CashierOrderDetailScreen({super.key, required this.orderId});

  @override
  State<CashierOrderDetailScreen> createState() => _CashierOrderDetailScreenState();
}

class _CashierOrderDetailScreenState extends State<CashierOrderDetailScreen> {
  final ApiService _api = ApiService();
  Map<String, dynamic>? order;
  bool loading = true;
  bool updating = false;
  String? error;
  final _trackingCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  @override
  void dispose() {
    _trackingCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadDetail() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final token = await AuthService.instance.getToken();
      if (token != null) _api.setToken(token);
      final response = await _api.get('/orders/${widget.orderId}');
      final data = response['data'];
      if (data == null || data is! Map) throw ApiException('Invalid order detail');
      if (!mounted) return;
      setState(() {
        order = Map<String, dynamic>.from(data);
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
        error = 'Failed to load order detail.';
        loading = false;
      });
    }
  }

  Future<void> _updateStatus(String status) async {
    if (status == 'shipped' && _trackingCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tracking number is required to ship')),
      );
      return;
    }

    setState(() => updating = true);
    try {
      final token = await AuthService.instance.getToken();
      if (token != null) _api.setToken(token);
      final body = <String, dynamic>{'status': status};
      if (status == 'shipped') body['tracking_number'] = _trackingCtrl.text.trim();
      await _api.patch('/orders/${widget.orderId}/status', body: body);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Order status updated')));
      await _loadDetail();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to update status')));
    } finally {
      if (mounted) setState(() => updating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = order?['status']?.toString() ?? '';
    final paymentStatus = order?['payment_status']?.toString() ?? '';
    final items = (order?['items'] is List) ? (order!['items'] as List) : [];

    return Scaffold(
      appBar: AppBar(title: const Text('Order Detail')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : error != null
              ? Center(child: Text(error!))
              : order == null
                  ? const Center(child: Text('Order not found'))
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        Text(order!['order_code']?.toString() ?? '', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text('Customer: ${order!['name'] ?? ''} (${order!['email'] ?? ''})'),
                        Text('Status: $status'),
                        Text('Payment: $paymentStatus'),
                        Text('Address: ${order!['shipping_address'] ?? ''}'),
                        if (order!['tracking_number'] != null)
                          Text('Tracking: ${order!['tracking_number']}'),
                        const Divider(height: 32),
                        const Text('Items', style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        ...items.map((raw) {
                          final item = raw as Map<String, dynamic>;
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(item['product_name']?.toString() ?? ''),
                            subtitle: Text('Size ${item['size']} x ${item['quantity']}'),
                            trailing: Text('Rp ${item['subtotal']?.toString() ?? item['price_at_purchase']?.toString() ?? ''}'),
                          );
                        }),
                        const Divider(height: 32),
                        Text('Total: Rp ${order!['total_price']?.toString() ?? '0'}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 24),
                        const Text('Update Status', style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _trackingCtrl,
                          decoration: const InputDecoration(labelText: 'Tracking Number (required for shipped)'),
                        ),
                        const SizedBox(height: 12),
                        if (status == 'paid' && paymentStatus == 'paid')
                          ElevatedButton(
                            onPressed: updating ? null : () => _updateStatus('shipped'),
                            child: const Text('Mark as Shipped'),
                          ),
                        if (status == 'shipped')
                          ElevatedButton(
                            onPressed: updating ? null : () => _updateStatus('completed'),
                            child: const Text('Mark as Completed'),
                          ),
                        if (status != 'paid' && status != 'shipped')
                          const Text('No status actions available for this order.'),
                      ],
                    ),
    );
  }
}
