import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/data/order_providers.dart';
import '../../../core/models/order.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency.dart';
import '../../../core/widgets/price_summary_row.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/status_badge.dart';

class OrderDetailScreen extends ConsumerWidget {
  final String orderId;
  const OrderDetailScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(myOrdersProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Pesanan'),
        leading: IconButton(onPressed: () => context.pop(), icon: const Icon(Icons.arrow_back)),
      ),
      body: ordersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (orders) {
          final order = orders.where((o) => o.id == orderId).cast<Order?>().firstOrNull;
          if (order == null) {
            return const Center(child: Text('Pesanan tidak ditemukan'));
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SectionCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(order.orderCode.isNotEmpty ? order.orderCode : '#${order.id}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                      const SizedBox(height: 2),
                      Text(order.date, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                    ])),
                    StatusBadge(type: order.status),
                  ]),
                  const SizedBox(height: 16),
                  _StatusTimeline(status: order.status),
                ]),
              ),
              const SizedBox(height: 12),
              SectionCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Item Pesanan', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  if (order.items.isEmpty)
                    const Text('Detail item tidak tersedia dari endpoint ini.', style: TextStyle(color: AppColors.textSecondary, fontSize: 13))
                  else
                    ...order.items.map((item) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(children: [
                            Container(width: 56, height: 56, decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.checkroom_outlined, color: AppColors.textMuted)),
                            const SizedBox(width: 12),
                            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(item.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                              const SizedBox(height: 2),
                              Text('Ukuran ${item.size} · Qty ${item.qty}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                            ])),
                            Text(Currency.format(item.total), style: const TextStyle(fontWeight: FontWeight.w600)),
                          ]),
                        )),
                ]),
              ),
              const SizedBox(height: 12),
              SectionCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Row(children: [Icon(Icons.location_on_outlined, size: 18), SizedBox(width: 8), Text('Alamat Pengiriman', style: TextStyle(fontWeight: FontWeight.w700))]),
                  const SizedBox(height: 10),
                  Text(order.address, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.4)),
                  if (order.trackingNumber != null && order.trackingNumber!.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text('Resi: ${order.trackingNumber}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  ],
                ]),
              ),
              const SizedBox(height: 12),
              SectionCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Ringkasan Pembayaran', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  if (order.items.isNotEmpty) PriceSummaryRow(label: 'Subtotal produk', value: order.subtotal),
                  if (order.shippingCost > 0) PriceSummaryRow(label: 'Ongkos kirim', value: order.shippingCost),
                  if (order.discount > 0) PriceSummaryRow(label: 'Diskon', value: order.discount, isDiscount: true),
                  const Divider(height: 20),
                  PriceSummaryRow(label: 'Total', value: order.total, isTotal: true),
                  const SizedBox(height: 8),
                  Text('Metode: ${order.paymentMethod}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                ]),
              ),
              if (order.status == BadgeType.menungguBayar) ...[
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: order.id.isEmpty ? null : () => context.push('/payment?orderId=${order.id}'),
                  child: const Text('Bayar Sekarang'),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _StatusTimeline extends StatelessWidget {
  final BadgeType status;
  const _StatusTimeline({required this.status});

  int get _activeIndex {
    return switch (status) {
      BadgeType.menungguBayar => 0,
      BadgeType.dibayar => 1,
      BadgeType.dikirim => 2,
      BadgeType.selesai => 3,
      BadgeType.dibatalkan => -1,
      _ => 0,
    };
  }

  @override
  Widget build(BuildContext context) {
    if (status == BadgeType.dibatalkan) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: AppColors.redSoft, borderRadius: BorderRadius.circular(10)),
        child: const Text('Pesanan ini telah dibatalkan.', style: TextStyle(color: AppColors.red, fontWeight: FontWeight.w500)),
      );
    }
    const labels = ['Dipesan', 'Dibayar', 'Dikirim', 'Selesai'];
    final active = _activeIndex;
    return Row(
      children: [
        for (int i = 0; i < labels.length; i++) ...[
          Expanded(
            child: Column(children: [
              Container(
                width: 24, height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i <= active ? AppColors.black : Colors.white,
                  border: Border.all(color: i <= active ? AppColors.black : AppColors.border, width: 1.5),
                ),
                child: Icon(i < active ? Icons.check : Icons.circle, size: i < active ? 14 : 8, color: i <= active ? Colors.white : AppColors.textMuted),
              ),
              const SizedBox(height: 8),
              Text(labels[i], style: TextStyle(fontSize: 11, fontWeight: i == active ? FontWeight.w700 : FontWeight.w500, color: i <= active ? AppColors.textPrimary : AppColors.textMuted)),
            ]),
          ),
          if (i < labels.length - 1)
            Expanded(child: Container(height: 2, margin: const EdgeInsets.only(bottom: 24), color: i < active ? AppColors.black : AppColors.border)),
        ],
      ],
    );
  }
}
