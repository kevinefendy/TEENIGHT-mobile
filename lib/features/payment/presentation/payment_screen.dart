import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency.dart';
import '../../../services/api_service.dart';
import '../../../services/payment_service.dart';

class PaymentScreen extends StatefulWidget {
  final String orderId;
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
  String? _orderCode;
  num? _total;
  String? _paymentStatus;

  int get _orderIdInt => int.tryParse(widget.orderId) ?? 0;

  @override
  void initState() {
    super.initState();
    _createPayment();
  }

  Future<void> _createPayment() async {
    if (_orderIdInt <= 0) {
      setState(() { _error = 'ID pesanan tidak valid.'; _loading = false; });
      return;
    }
    try {
      final data = await _paymentService.createPayment(_orderIdInt);
      if (!mounted) return;
      setState(() {
        _snapUrl = data['snap_redirect_url']?.toString();
        _orderCode = data['order_code']?.toString();
        _total = num.tryParse(data['total_price']?.toString() ?? '');
        _paymentStatus = 'pending';
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() { _error = e.message; _loading = false; });
    } catch (_) {
      if (!mounted) return;
      setState(() { _error = 'Gagal membuat pembayaran.'; _loading = false; });
    }
  }

  Future<void> _checkStatus() async {
    if (_orderIdInt <= 0) return;
    setState(() => _checking = true);
    try {
      final data = await _paymentService.checkPaymentStatus(_orderIdInt);
      if (!mounted) return;
      final status = data['payment_status']?.toString() ?? _paymentStatus;
      setState(() { _paymentStatus = status; _checking = false; });
      if (status == 'paid') {
        context.go('/payment/success?orderId=${widget.orderId}&orderCode=${Uri.encodeComponent(_orderCode ?? '')}&total=${Uri.encodeComponent(_total?.toString() ?? '')}');
      } else if (status == 'expired' || status == 'failed' || status == 'cancelled') {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Status pembayaran: $status')));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pembayaran masih menunggu.')));
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() { _error = e.message; _checking = false; });
    } catch (_) {
      if (!mounted) return;
      setState(() { _error = 'Gagal mengecek status pembayaran.'; _checking = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pembayaran'), leading: IconButton(onPressed: () => context.pop(), icon: const Icon(Icons.arrow_back))),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (_error != null) ...[
                  Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: AppColors.redSoft, borderRadius: BorderRadius.circular(10)), child: Text(_error!, style: const TextStyle(color: AppColors.red))),
                  const SizedBox(height: 12),
                ],
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(color: AppColors.black, borderRadius: BorderRadius.circular(16)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('TOTAL PEMBAYARAN', style: TextStyle(color: Colors.white70, fontSize: 11, letterSpacing: 1, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    Text(Currency.format(_total ?? 0), style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    Text(_orderCode ?? '-', style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 13)),
                  ]),
                ),
                const SizedBox(height: 16),
                if (_snapUrl != null) ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('Link Pembayaran Midtrans', style: TextStyle(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 8),
                      const Text('Buka link pembayaran di browser, selesaikan pembayaran, lalu kembali ke aplikasi dan cek status.', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                      const SizedBox(height: 12),
                      SelectableText(_snapUrl!, style: const TextStyle(fontSize: 13, color: AppColors.textPrimary)),
                      const SizedBox(height: 12),
                      Row(children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () async {
                              final uri = Uri.parse(_snapUrl!);
                              final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
                              if (!ok && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal membuka link pembayaran')));
                              }
                            },
                            child: const Text('Buka Pembayaran'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () async {
                              await Clipboard.setData(ClipboardData(text: _snapUrl!));
                              if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Link pembayaran disalin')));
                            },
                            child: const Text('Salin Link'),
                          ),
                        ),
                      ]),
                    ]),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _checking ? null : _checkStatus,
                    child: _checking ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Cek Status Pembayaran'),
                  ),
                  const SizedBox(height: 12),
                ],
                OutlinedButton(onPressed: () => context.go('/orders'), child: const Text('Lihat Pesanan Saya')),
              ],
            ),
    );
  }
}
