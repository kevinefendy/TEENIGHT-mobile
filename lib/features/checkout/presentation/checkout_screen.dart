import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/data/order_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency.dart';
import '../../../core/widgets/price_summary_row.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../services/api_service.dart';
import '../data/checkout_provider.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _addressCtrl = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _addressCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit(CheckoutDraft draft) async {
    final address = _addressCtrl.text.trim();
    if (address.isEmpty) {
      setState(() => _error = 'Alamat pengiriman wajib diisi.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final repo = ref.read(orderRepositoryProvider);
      final data = await repo.createOrder(
        shippingAddress: address,
        items: draft.items
            .map((i) => {
                  'product_variant_id': int.tryParse(i.variantId) ?? i.variantId,
                  'quantity': i.qty,
                })
            .toList(),
      );
      ref.invalidate(myOrdersProvider);
      ref.read(checkoutDraftProvider.notifier).clear();
      if (!mounted) return;
      // Backend bisa mengembalikan order di `data.order` atau langsung di `data`.
      final order = (data['order'] as Map<String, dynamic>?) ??
          (data['id'] != null ? data : null);
      final orderId = order?['id']?.toString() ?? '';
      final orderCode = order?['order_code']?.toString() ?? '';
      final total = order?['total_price']?.toString() ?? draft.subtotal.toString();
      context.go('/order-success?orderId=$orderId&orderCode=${Uri.encodeComponent(orderCode)}&total=${Uri.encodeComponent(total)}');
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } catch (_) {
      setState(() => _error = 'Gagal membuat pesanan. Coba lagi.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(checkoutDraftProvider);
    if (draft == null || draft.items.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Checkout')),
        body: const Center(child: Text('Tidak ada item untuk checkout.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout'), leading: IconButton(onPressed: () => context.pop(), icon: const Icon(Icons.arrow_back))),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (_error != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: AppColors.redSoft, borderRadius: BorderRadius.circular(10)),
                    child: Text(_error!, style: const TextStyle(color: AppColors.red)),
                  ),
                  const SizedBox(height: 12),
                ],
                SectionCard(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Row(children: [Icon(Icons.location_on_outlined, size: 18), SizedBox(width: 8), Text('Alamat Pengiriman', style: TextStyle(fontWeight: FontWeight.w700))]),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _addressCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(hintText: 'Tulis alamat lengkap pengiriman...'),
                    ),
                  ]),
                ),
                const SizedBox(height: 12),
                SectionCard(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('${draft.items.length} Produk', style: const TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 12),
                    for (int i = 0; i < draft.items.length; i++) ...[
                      _item(draft.items[i]),
                      if (i != draft.items.length - 1) const Divider(height: 24),
                    ],
                  ]),
                ),
                const SizedBox(height: 12),
                SectionCard(
                  child: Column(children: [
                    PriceSummaryRow(label: 'Subtotal produk', value: draft.subtotal),
                    const Divider(height: 20),
                    PriceSummaryRow(label: 'Total Bayar', value: draft.subtotal, isTotal: true),
                  ]),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: AppColors.border))),
            child: SafeArea(top: false, child: Row(children: [
              Expanded(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Total Bayar', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                Text(Currency.format(draft.subtotal), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              ])),
              const SizedBox(width: 12),
              Expanded(child: ElevatedButton(onPressed: _loading ? null : () => _submit(draft), child: _loading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Buat Pesanan'))),
            ])),
          ),
        ],
      ),
    );
  }

  Widget _item(CheckoutDraftItem item) {
    final imageUrl = item.imageUrl;
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        width: 64,
        height: 64,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(10)),
        child: imageUrl != null && imageUrl.isNotEmpty
            ? Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const Icon(Icons.checkroom_outlined, color: AppColors.textMuted),
              )
            : const Icon(Icons.checkroom_outlined, color: AppColors.textMuted),
      ),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [Expanded(child: Text(item.name, style: const TextStyle(fontWeight: FontWeight.w600))), if (item.isPreOrder) const StatusBadge(type: BadgeType.preOrder)]),
        const SizedBox(height: 2),
        Text('Ukuran ${item.size} · Qty ${item.qty}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        const SizedBox(height: 4),
        Text(Currency.format(item.price), style: const TextStyle(fontWeight: FontWeight.w600)),
      ])),
    ]);
  }
}
