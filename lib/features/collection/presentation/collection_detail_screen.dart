import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/data/catalog_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/product_card.dart';

class CollectionDetailScreen extends ConsumerStatefulWidget {
  final String collectionId;
  const CollectionDetailScreen({super.key, required this.collectionId});

  @override
  ConsumerState<CollectionDetailScreen> createState() => _CollectionDetailScreenState();
}

class _CollectionDetailScreenState extends ConsumerState<CollectionDetailScreen> {
  String _filter = 'Semua';
  final _filters = const ['Semua', 'Ready Stock', 'Pre Order'];

  @override
  Widget build(BuildContext context) {
    final collectionsAsync = ref.watch(collectionsProvider);
    final productsAsync = ref.watch(collectionProductsProvider(widget.collectionId));

    final collection = collectionsAsync.valueOrNull?.where((c) => c.id == widget.collectionId).cast<dynamic>().firstOrNull;
    final collectionName = collection?.name ?? 'Koleksi';
    final collectionSubtitle = collection?.subtitle ?? '';

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(onPressed: () => context.pop(), icon: const Icon(Icons.arrow_back)),
        actions: [IconButton(onPressed: () {}, icon: const Icon(Icons.favorite_border))],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            height: 140,
            decoration: BoxDecoration(color: AppColors.black, borderRadius: BorderRadius.circular(16)),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(collectionName, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(collectionSubtitle, style: TextStyle(color: Colors.white.withValues(alpha: 0.7))),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            children: _filters.map((f) {
              final selected = _filter == f;
              return ChoiceChip(
                label: Text(f),
                selected: selected,
                onSelected: (_) => setState(() => _filter = f),
                selectedColor: AppColors.black,
                labelStyle: TextStyle(color: selected ? Colors.white : AppColors.textPrimary, fontWeight: FontWeight.w600),
                backgroundColor: Colors.white,
                side: BorderSide(color: selected ? AppColors.black : AppColors.border),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                showCheckmark: false,
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          productsAsync.when(
            loading: () => const Padding(padding: EdgeInsets.only(top: 48), child: Center(child: CircularProgressIndicator())),
            error: (e, _) => Padding(
              padding: const EdgeInsets.only(top: 48),
              child: Center(
                child: Column(children: [
                  Text(e.toString(), textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textSecondary)),
                  const SizedBox(height: 12),
                  OutlinedButton(onPressed: () => ref.invalidate(collectionProductsProvider(widget.collectionId)), child: const Text('Coba lagi')),
                ]),
              ),
            ),
            data: (all) {
              final products = all.where((p) {
                if (_filter == 'Ready Stock') return p.isReadyStock;
                if (_filter == 'Pre Order') return !p.isReadyStock;
                return true;
              }).toList();
              if (products.isEmpty) {
                return const Padding(padding: EdgeInsets.only(top: 48), child: Center(child: Text('Belum ada produk di koleksi ini', style: TextStyle(color: AppColors.textSecondary))));
              }
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: products.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, childAspectRatio: 0.68, crossAxisSpacing: 12, mainAxisSpacing: 16,
                ),
                itemBuilder: (_, i) {
                  final p = products[i];
                  return ProductCard(product: p, onTap: () => context.push('/product/${p.id}'));
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
