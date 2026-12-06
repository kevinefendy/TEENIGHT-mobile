import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/data/catalog_providers.dart';
import '../../../core/models/product.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency.dart';
import '../../../core/widgets/quantity_stepper.dart';
import '../../../core/widgets/size_selector.dart';
import '../../../core/widgets/status_badge.dart';
import '../../checkout/data/checkout_provider.dart';

class ProductDetailScreen extends ConsumerStatefulWidget {
  final String productId;
  const ProductDetailScreen({super.key, required this.productId});

  @override
  ConsumerState<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  String? _selectedSize;
  int _qty = 1;

  @override
  Widget build(BuildContext context) {
    final productAsync = ref.watch(productDetailProvider(widget.productId));
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(onPressed: () => context.pop(), icon: const Icon(Icons.arrow_back)),
        actions: [IconButton(onPressed: () {}, icon: const Icon(Icons.favorite_border))],
      ),
      body: productAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(e.toString(), textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: () => ref.invalidate(productDetailProvider(widget.productId)), child: const Text('Coba lagi')),
          ]),
        ),
        data: (product) => Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                children: [
                  Container(
                    height: 320,
                    decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(16)),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: product.imageUrl != null && product.imageUrl!.isNotEmpty
                          ? Image.network(
                              product.imageUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => const Center(child: Icon(Icons.checkroom_outlined, size: 72, color: AppColors.textMuted)),
                            )
                          : const Center(child: Icon(Icons.checkroom_outlined, size: 72, color: AppColors.textMuted)),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      StatusBadge(type: product.isReadyStock ? BadgeType.readyStock : BadgeType.preOrder),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () => context.push('/collections/${product.collectionId}'),
                        child: Text('${product.collectionName} >', style: const TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(product.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(Currency.format(product.price), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 16),
                  Text(product.description, style: const TextStyle(color: AppColors.textSecondary, height: 1.5)),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      const Text('PILIH UKURAN', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1)),
                      const Spacer(),
                      GestureDetector(
                        onTap: () {},
                        child: const Text('Panduan Ukuran', style: TextStyle(fontSize: 12, decoration: TextDecoration.underline, color: AppColors.textSecondary)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (product.sizes.isEmpty)
                    const Text('Varian ukuran belum tersedia.', style: TextStyle(color: AppColors.textSecondary))
                  else
                    SizeSelector(
                      sizes: product.sizes,
                      unavailable: product.unavailableSizes,
                      selected: _selectedSize,
                      onSelected: (s) => setState(() => _selectedSize = s),
                    ),
                  const SizedBox(height: 16),
                  _StockSection(product: product, selectedSize: _selectedSize),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      const Text('Jumlah', style: TextStyle(fontWeight: FontWeight.w600)),
                      const Spacer(),
                      QuantityStepper(value: _qty, onChanged: (v) => setState(() => _qty = v)),
                    ],
                  ),
                ],
              ),
            ),
            _BottomBar(product: product, qty: _qty, selectedSize: _selectedSize),
          ],
        ),
      ),
    );
  }
}

/// Info stok pada detail produk.
///
/// - Pre-Order: estimasi durasi produksi.
/// - Ready Stock tanpa varian: penjual belum mengatur ukuran/stok.
/// - Ready Stock dengan varian: jumlah stok total + stok ukuran terpilih.
class _StockSection extends StatelessWidget {
  final Product product;
  final String? selectedSize;

  const _StockSection({required this.product, required this.selectedSize});

  @override
  Widget build(BuildContext context) {
    if (!product.isReadyStock) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: AppColors.limeSoft, borderRadius: BorderRadius.circular(12)),
        child: Text(
          'Estimasi produksi ${product.poDays ?? '-'} hari — Dikirim setelah masa produksi selesai.',
          style: const TextStyle(color: AppColors.green, fontSize: 13, fontWeight: FontWeight.w500),
        ),
      );
    }

    if (product.variants.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: AppColors.orangeSoft, borderRadius: BorderRadius.circular(12)),
        child: const Row(
          children: [
            Icon(Icons.info_outline, size: 18, color: AppColors.orange),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Stok belum diatur penjual. Hubungi penjual untuk ketersediaan.',
                style: TextStyle(color: AppColors.orange, fontSize: 13, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      );
    }

    final selected = product.variants.where((v) => v.size == selectedSize).firstOrNull;
    final rows = <Widget>[
      Row(
        children: [
          const Icon(Icons.inventory_2_outlined, size: 18, color: AppColors.textSecondary),
          const SizedBox(width: 8),
          Text(
            product.stock > 0 ? 'Stok ${product.stock} pcs · Siap kirim 1–2 hari' : 'Stok habis',
            style: TextStyle(
              color: product.stock > 0 ? AppColors.textSecondary : AppColors.red,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ];

    if (selected != null) {
      rows.addAll([
        const SizedBox(height: 8),
        Row(
          children: [
            const Icon(Icons.checkroom_outlined, size: 18, color: AppColors.textSecondary),
            const SizedBox(width: 8),
            Text(
              selected.stock > 0
                  ? 'Ukuran ${selected.size}: ${selected.stock} pcs tersedia'
                  : 'Ukuran ${selected.size}: habis',
              style: TextStyle(
                color: selected.stock > 0 ? AppColors.textPrimary : AppColors.red,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ]);
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: product.stock > 0 ? AppColors.bg : AppColors.redSoft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: rows),
    );
  }
}

class _BottomBar extends ConsumerWidget {
  final Product product;
  final int qty;
  final String? selectedSize;

  const _BottomBar({required this.product, required this.qty, required this.selectedSize});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final total = product.price * qty;
    final hasVariants = product.variants.isNotEmpty;
    final selectedVariant =
        product.variants.where((v) => v.size == selectedSize).firstOrNull ??
            (hasVariants ? product.variants.first : null);
    final selectedStock = selectedVariant?.stock ?? 0;
    final outOfStock = product.isReadyStock && (!hasVariants || selectedStock <= 0);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: AppColors.border))),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(Currency.format(total), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  Text(
                    outOfStock ? 'Stok belum tersedia' : 'Termasuk pajak',
                    style: TextStyle(
                      fontSize: 12,
                      color: outOfStock ? AppColors.red : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: outOfStock
                    ? null
                    : () {
                        if (product.sizes.isNotEmpty && selectedSize == null) {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pilih ukuran terlebih dahulu')));
                          return;
                        }
                        final variant = selectedVariant;
                        final variantId = variant?.id ?? '';
                        if (variantId.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Produk ini belum memiliki varian ukuran. Hubungi penjual.')),
                          );
                          return;
                        }
                        if (product.isReadyStock && qty > selectedStock) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Stok hanya tersedia $selectedStock pcs')),
                          );
                          return;
                        }
                        ref.read(checkoutDraftProvider.notifier).setDraft(CheckoutDraft(
                          items: [
                            CheckoutDraftItem(
                              productId: product.id,
                              variantId: variantId,
                              name: product.name,
                              size: selectedSize ?? variant?.size ?? '-',
                              qty: qty,
                              price: product.price,
                              imageUrl: product.imageUrl,
                              isPreOrder: !product.isReadyStock,
                            ),
                          ],
                        ));
                        context.push('/checkout');
                      },
                child: Text(product.isReadyStock ? 'Beli Sekarang' : 'Tambah ke Pesanan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
