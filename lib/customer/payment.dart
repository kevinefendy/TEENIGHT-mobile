import 'package:flutter/material.dart';

import '../services/payment_service.dart';
import '../services/api_service.dart';
import 'orders.dart';

class PaymentScreen extends StatefulWidget {
  final int orderId;

  const PaymentScreen({super.key, required this.orderId});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final PaymentService _paymentService = PaymentService();
  bool _loading = true;
  bool _checking = false;
  String? _error;
  String? _snapUrl;
  String? _paymentStatus;
  String? _orderStatus;

  @override
  void initState() {
    super.initState();
    _createPayment();
  }

  Future<void> _createPayment() async {
    try {
      final data = await _paymentService.createPayment(widget.orderId);
      if (!mounted) return;
      setState(() {
        _snapUrl = data['snap_redirect_url']?.toString();
        _paymentStatus = data['payment_status']?.toString() ?? 'pending';
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Failed to create payment. Please try again.';
        _loading = false;
      });
    }
  }

  Future<void> _checkStatus() async {
    setState(() => _checking = true);
    try {
      final data = await _paymentService.checkPaymentStatus(widget.orderId);
      if (!mounted) return;
      setState(() {
        _paymentStatus = data['payment_status']?.toString() ?? _paymentStatus;
        _orderStatus = data['order_status']?.toString() ?? _orderStatus;
        _checking = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _checking = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Failed to check payment status.';
        _checking = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Payment')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_error != null) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red.withValues(alpha: 0.5)),
                      ),
                      child: Text(_error!, style: const TextStyle(color: Colors.redAccent)),
                    ),
                    const SizedBox(height: 16),
                  ],
                  const Text(
                    'Payment Status',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Text('Payment: ${_paymentStatus ?? 'pending'}'),
                  if (_orderStatus != null) Text('Order: $_orderStatus'),
                  const SizedBox(height: 24),
                  if (_snapUrl != null) ...[
                    const Text(
                      'Complete your payment in the browser, then return here to check status.',
                      style: TextStyle(fontSize: 14),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () {
                          // Open browser (webview/external) — Midtrans redirect
                          // Using url_launcher would be ideal, but we keep it simple:
                          // show URL and let user open it.
                          showDialog(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: const Text('Payment URL'),
                              content: SelectableText(_snapUrl!),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('Close'),
                                ),
                              ],
                            ),
                          );
                        },
                        child: const Text('Open Payment Page'),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton(
                      onPressed: _checking ? null : _checkStatus,
                      child: _checking
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Check Payment Status'),
                    ),
                  ),
                  const Spacer(),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: TextButton(
                      onPressed: () => Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => const OrdersScreen()),
                      ),
                      child: const Text('View My Orders'),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
