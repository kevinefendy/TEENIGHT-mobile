import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency.dart';

class PaymentProcessScreen extends StatefulWidget {
  const PaymentProcessScreen({super.key});

  @override
  State<PaymentProcessScreen> createState() => _PaymentProcessScreenState();
}

class _PaymentProcessScreenState extends State<PaymentProcessScreen> {
  Timer? _timer;
  int _remaining = 23 * 60 + 48; // 23:48

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_remaining <= 0) { _timer?.cancel(); return; }
      setState(() => _remaining--);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _countdown {
    final m = (_remaining ~/ 60).toString().padLeft(2, '0');
    final s = (_remaining % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            // Bar URL mock webview
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(children: [
                const Icon(Icons.lock_outline, size: 16, color: AppColors.green),
                const SizedBox(width: 8),
                const Expanded(child: Text('app.sandbox.midtrans.com/payment', style: TextStyle(fontSize: 12, color: AppColors.textSecondary))),
                IconButton(onPressed: () {}, icon: const Icon(Icons.refresh, size: 20)),
                IconButton(onPressed: () => context.pop(), icon: const Icon(Icons.close, size: 20)),
              ]),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                    child: Column(children: [
                      const Text('TEENIGHT', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.5)),
                      const SizedBox(height: 4),
                      Text(Currency.format(352000), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
                    ]),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: AppColors.orangeSoft, borderRadius: BorderRadius.circular(12)),
                    child: Row(children: [
                      const Icon(Icons.timer_outlined, color: AppColors.orange, size: 20),
                      const SizedBox(width: 10),
                      Expanded(child: Text('Selesaikan pembayaran dalam $_countdown', style: const TextStyle(color: AppColors.orange, fontWeight: FontWeight.w600, fontSize: 13))),
                    ]),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('BCA Virtual Account', style: TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 12),
                      Row(children: [
                        const Expanded(child: Text('8801 2345 6789 0001', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: 1))),
                        TextButton(
                          onPressed: () async {
                            await Clipboard.setData(const ClipboardData(text: '8801234567890001'));
                            if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nomor VA disalin')));
                          },
                          child: const Text('Salin'),
                        ),
                      ]),
                    ]),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('Cara bayar', style: TextStyle(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 12),
                      _step('1', 'Buka aplikasi m-banking BCA atau ATM BCA.'),
                      _step('2', 'Pilih menu Transfer > BCA Virtual Account.'),
                      _step('3', 'Masukkan nomor VA dan konfirmasi nominal pembayaran.'),
                      _step('4', 'Selesaikan pembayaran dan simpan bukti transaksi.'),
                    ]),
                  ),
                ],
              ),
            ),
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: SafeArea(top: false, child: SizedBox(
                width: double.infinity, height: 48,
                child: ElevatedButton(
                  onPressed: () => context.go('/payment/success'),
                  child: const Text('Saya Sudah Bayar — Cek Status'),
                ),
              )),
            ),
          ],
        ),
      ),
    );
  }

  Widget _step(String n, String text) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      CircleAvatar(radius: 12, backgroundColor: AppColors.bg, child: Text(n, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textPrimary))),
      const SizedBox(width: 10),
      Expanded(child: Text(text, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.4))),
    ]),
  );
}
