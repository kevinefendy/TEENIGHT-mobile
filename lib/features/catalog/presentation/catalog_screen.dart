import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/data/catalog_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/product_card.dart';
import 'providers/catalog_filter.dart';
import 'widgets/filter_bottom_sheet.dart';

class CatalogScreen extends ConsumerStatefulWidget {
  const CatalogScreen({super.key});

  @override
  ConsumerState<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends ConsumerState<CatalogScreen> {
  final _searchCtrl = TextEditingController();
  final _categories = const ['Semua', 'T-Shirt', 'Hoodie', 'Jacket', 'Celana'];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(catalogFilterProvider);
    final products = ref.watch(filteredCatalogProvider);
    final productsAsync = ref.watch(productsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Katalog'),
        leading: IconButton(onPressed: () => context.canPop() ? context.pop() : context.go('/home'), icon: const Icon(Icons.arrow_back)),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune),
            onPressed: () => showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (_) => const FilterBottomSheet(),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => ref.read(catalogFilterProvider.notifier).setQuery(v),
              decoration: InputDecoration(
                hintText: 'Cari produk...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: filter.query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _searchCtrl.clear();
                          ref.read(catalogFilterProvider.notifier).setQuery('');
                        },
                      )
                    : null,
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 38,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final c = _categories[i];
                final selected = filter.category == c;
                return ChoiceChip(
                  label: Text(c),
                  selected: selected,
                  onSelected: (_) => ref.read(catalogFilterProvider.notifier).setCategory(c),
                  selectedColor: AppColors.black,
                  labelStyle: TextStyle(color: selected ? Colors.white : AppColors.textPrimary, fontWeight: FontWeight.w600),
                  backgroundColor: Colors.white,
                  side: BorderSide(color: selected ? AppColors.black : AppColors.border),
                  showCheckmark: false,
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                Text('${products.length} produk', style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                const Spacer(),
                DropdownButton<SortOption>(
                  value: filter.sort,
                  underline: const SizedBox(),
                  icon: const Icon(Icons.keyboard_arrow_down),
                  style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w500),
                  items: const [
                    DropdownMenuItem(value: SortOption.terbaru, child: Text('Terbaru')),
                    DropdownMenuItem(value: SortOption.hargaTerendah, child: Text('Harga Terendah')),
                    DropdownMenuItem(value: SortOption.hargaTertinggi, child: Text('Harga Tertinggi')),
                  ],
                  onChanged: (v) {
                    if (v != null) ref.read(catalogFilterProvider.notifier).setSort(v);
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: productsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text(e.toString(), textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textSecondary)),
                  const SizedBox(height: 12),
                  OutlinedButton(onPressed: () => ref.invalidate(productsProvider), child: const Text('Coba lagi')),
                ]),
              ),
              data: (_) => products.isEmpty
                  ? EmptyState(
                      icon: Icons.search,
                      title: 'Hasil tidak ditemukan',
                      subtitle: 'Kami tidak menemukan produk untuk "${filter.query}". Coba kata kunci lain atau hapus filter.',
                      primaryLabel: 'Hapus Filter',
                      onPrimary: () {
                        _searchCtrl.clear();
                        ref.read(catalogFilterProvider.notifier).reset();
                      },
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      itemCount: products.length,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2, childAspectRatio: 0.68, crossAxisSpacing: 12, mainAxisSpacing: 16,
                      ),
                      itemBuilder: (_, i) {
                        final p = products[i];
                        return ProductCard(product: p, onTap: () => context.push('/product/${p.id}'));
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
