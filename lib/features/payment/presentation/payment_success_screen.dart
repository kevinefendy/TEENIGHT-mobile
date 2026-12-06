import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/secondary_button.dart';
import '../../../core/widgets/section_card.dart';

class PaymentSuccessScreen extends StatelessWidget {
  final String orderCode;
  final String total;
  const PaymentSuccessScreen({super.key, this.orderCode = '', this.total = ''});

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
              const Text('Pembayaran Berhasil!', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              const Text('Pembayaranmu sudah terkonfirmasi. Pesanan sedang diproses.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textSecondary)),
              const SizedBox(height: 32),
              SectionCard(
                child: Column(children: [
                  _Row(label: 'No. Pesanan', value: orderCode.isNotEmpty ? orderCode : '-'),
                  const Divider(height: 24),
                  _Row(label: 'Total Dibayar', value: total.isNotEmpty ? 'Rp$total' : '-'),
                  const Divider(height: 24),
                  const _Row(label: 'Status', value: 'Dibayar'),
                ]),
              ),
              const SizedBox(height: 16),
              const SectionCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Status Pesanan', style: TextStyle(fontWeight: FontWeight.w700)),
                  SizedBox(height: 16),
                  _Timeline(),
                ]),
              ),
              const Spacer(),
              PrimaryButton(label: 'Lihat Detail Pesanan', onPressed: () => context.go('/orders')),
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

class _Timeline extends StatelessWidget {
  const _Timeline();
  @override
  Widget build(BuildContext context) {
    const steps = [
      ('Dipesan', true, false), // done
      ('Dibayar', false, true), // current
      ('Dikirim', false, false),
      ('Selesai', false, false),
    ];
    return Row(children: [
      for (int i = 0; i < steps.length; i++) ...[
        Expanded(child: Column(children: [
          _Dot(done: steps[i].$2, current: steps[i].$3),
          const SizedBox(height: 8),
          Text(steps[i].$1, textAlign: TextAlign.center, style: TextStyle(fontSize: 11, fontWeight: steps[i].$3 ? FontWeight.w700 : FontWeight.w500, color: (steps[i].$2 || steps[i].$3) ? AppColors.textPrimary : AppColors.textMuted)),
        ])),
        if (i < steps.length - 1) Expanded(child: Container(height: 2, margin: const EdgeInsets.only(bottom: 24), color: steps[i].$2 ? AppColors.black : AppColors.border)),
      ],
    ]);
  }
}

class _Dot extends StatelessWidget {
  final bool done; final bool current;
  const _Dot({required this.done, required this.current});
  @override
  Widget build(BuildContext context) {
    final active = done || current;
    return Container(
      width: 24, height: 24,
      decoration: BoxDecoration(shape: BoxShape.circle, color: active ? AppColors.black : Colors.white, border: Border.all(color: active ? AppColors.black : AppColors.border, width: 1.5)),
      child: Icon(done ? Icons.check : Icons.circle, size: done ? 14 : 8, color: active ? Colors.white : AppColors.textMuted),
    );
  }
}
