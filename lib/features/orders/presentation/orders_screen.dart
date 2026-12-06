import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/data/order_providers.dart';
import '../../../core/models/order.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/status_badge.dart';

class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key});

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  BadgeType? _filter;

  static const _filters = <(String, BadgeType?)>[
    ('Semua', null),
    ('Menunggu Bayar', BadgeType.menungguBayar),
    ('Dibayar', BadgeType.dibayar),
    ('Dikirim', BadgeType.dikirim),
    ('Selesai', BadgeType.selesai),
    ('Dibatalkan', BadgeType.dibatalkan),
  ];

  @override
  Widget build(BuildContext context) {
    final ordersAsync = ref.watch(myOrdersProvider);
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Text('Pesanan Saya', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text('Lacak dan kelola pesananmu', style: TextStyle(color: AppColors.textSecondary)),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 38,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemBuilder: (_, i) {
                  final (label, value) = _filters[i];
                  final selected = _filter == value;
                  return ChoiceChip(
                    label: Text(label),
                    selected: selected,
                    onSelected: (_) => setState(() => _filter = value),
                    selectedColor: AppColors.black,
                    labelStyle: TextStyle(color: selected ? Colors.white : AppColors.textPrimary, fontWeight: FontWeight.w600, fontSize: 12),
                    backgroundColor: Colors.white,
                    side: BorderSide(color: selected ? AppColors.black : AppColors.border),
                    showCheckmark: false,
                  );
                },
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemCount: _filters.length,
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ordersAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(e.toString(), textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textSecondary)),
                    const SizedBox(height: 12),
                    OutlinedButton(onPressed: () => ref.invalidate(myOrdersProvider), child: const Text('Coba lagi')),
                  ]),
                ),
                data: (all) {
                  final orders = all.where((o) => _filter == null || o.status == _filter).toList();
                  if (orders.isEmpty) {
                    return const Center(child: Text('Belum ada pesanan', style: TextStyle(color: AppColors.textSecondary)));
                  }
                  return RefreshIndicator(
                    onRefresh: () async => ref.invalidate(myOrdersProvider),
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      itemBuilder: (_, i) => _OrderCard(order: orders[i]),
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemCount: orders.length,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final Order order;
  const _OrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: () => context.push('/orders/${order.id}'),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(order.orderCode.isNotEmpty ? order.orderCode : '#${order.id}', style: const TextStyle(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Text(order.date, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                    ]),
                  ),
                  StatusBadge(type: order.status),
                ],
              ),
              const Divider(height: 24),
              if (order.items.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(order.trackingNumber != null ? 'Resi: ${order.trackingNumber}' : 'Detail item tersedia di riwayat pesanan.', style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                )
              else
                ...order.items.map((item) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          Container(width: 52, height: 52, decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.checkroom_outlined, color: AppColors.textMuted, size: 22)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(item.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                              const SizedBox(height: 2),
                              Text('Ukuran ${item.size} · Qty ${item.qty}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                            ]),
                          ),
                          Text(Currency.format(item.total), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        ],
                      ),
                    )),
              const Divider(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('Total', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      Text(Currency.format(order.total), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                    ]),
                  ),
                  OutlinedButton(
                    onPressed: () => context.push('/orders/${order.id}'),
                    style: OutlinedButton.styleFrom(minimumSize: const Size(0, 40), padding: const EdgeInsets.symmetric(horizontal: 16)),
                    child: const Text('Detail'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
