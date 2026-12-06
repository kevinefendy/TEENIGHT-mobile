import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/secondary_button.dart';
import '../../../core/widgets/section_card.dart';

class OrderSuccessScreen extends StatelessWidget {
  final String orderId;
  final String orderCode;
  final String total;
  const OrderSuccessScreen({super.key, this.orderId = '', this.orderCode = '', this.total = ''});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 88, height: 88,
                decoration: const BoxDecoration(color: AppColors.lime, shape: BoxShape.circle),
                child: const Icon(Icons.check, size: 44, color: AppColors.black),
              ),
              const SizedBox(height: 24),
              const Text('Pesanan Berhasil!', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              const Text('Pesananmu telah kami terima. Selesaikan pembayaran untuk memproses pesanan.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textSecondary)),
              const SizedBox(height: 32),
              SectionCard(child: Column(children: [
                _Row(label: 'No. Pesanan', value: orderCode.isNotEmpty ? orderCode : '-'),
                const Divider(height: 24),
                _Row(label: 'Total Bayar', value: total.isNotEmpty ? 'Rp$total' : '-'),
              ])),
              const Spacer(),
              if (orderId.isNotEmpty)
                PrimaryButton(label: 'Bayar Sekarang', onPressed: () => context.push('/payment?orderId=$orderId')),
              if (orderId.isNotEmpty) const SizedBox(height: 12),
              SecondaryButton(label: 'Lihat Pesanan Saya', onPressed: () => context.go('/orders')),
              const SizedBox(height: 12),
              SecondaryButton(label: 'Kembali ke Beranda', onPressed: () => context.go('/home')),
            ],
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label; final String value;
  const _Row({required this.label, required this.value});
  @override
  Widget build(BuildContext context) => Row(children: [
    Expanded(child: Text(label, style: const TextStyle(color: AppColors.textSecondary))),
    Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
  ]);
}
