import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/catalog_providers.dart';
import '../../../../core/models/product.dart';

enum SortOption { terbaru, hargaTerendah, hargaTertinggi }

class CatalogFilter {
  final String query;
  final String category; // Semua, T-Shirt, Hoodie, Jacket, Celana
  final String orderType; // Semua, Ready Stock, Pre Order
  final String collection; // Semua or collection name
  final Set<String> sizes;
  final String priceRange; // Semua, <150, 150-300, >300
  final SortOption sort;

  const CatalogFilter({
    this.query = '',
    this.category = 'Semua',
    this.orderType = 'Semua',
    this.collection = 'Semua',
    this.sizes = const {},
    this.priceRange = 'Semua',
    this.sort = SortOption.terbaru,
  });

  CatalogFilter copyWith({
    String? query,
    String? category,
    String? orderType,
    String? collection,
    Set<String>? sizes,
    String? priceRange,
    SortOption? sort,
  }) {
    return CatalogFilter(
      query: query ?? this.query,
      category: category ?? this.category,
      orderType: orderType ?? this.orderType,
      collection: collection ?? this.collection,
      sizes: sizes ?? this.sizes,
      priceRange: priceRange ?? this.priceRange,
      sort: sort ?? this.sort,
    );
  }

  CatalogFilter reset() => const CatalogFilter();
}

class CatalogFilterNotifier extends Notifier<CatalogFilter> {
  @override
  CatalogFilter build() => const CatalogFilter();

  void setQuery(String v) => state = state.copyWith(query: v);
  void setCategory(String v) => state = state.copyWith(category: v);
  void setSort(SortOption v) => state = state.copyWith(sort: v);
  void apply(CatalogFilter f) => state = f;
  void reset() => state = state.reset();
}

final catalogFilterProvider = NotifierProvider<CatalogFilterNotifier, CatalogFilter>(CatalogFilterNotifier.new);

final filteredCatalogProvider = Provider<List<Product>>((ref) {
  final f = ref.watch(catalogFilterProvider);
  final source = ref.watch(productsProvider).valueOrNull ?? const <Product>[];
  var list = source.where((p) {
    final q = f.query.toLowerCase();
    final matchQuery = q.isEmpty || p.name.toLowerCase().contains(q) || p.collectionName.toLowerCase().contains(q);
    final matchCat = f.category == 'Semua' || p.category == f.category;
    final matchOrder = f.orderType == 'Semua' || (f.orderType == 'Ready Stock' ? p.isReadyStock : !p.isReadyStock);
    final matchCol = f.collection == 'Semua' || p.collectionName == f.collection;
    final matchSize = f.sizes.isEmpty || p.sizes.any((s) => f.sizes.contains(s));
    final matchPrice = switch (f.priceRange) {
      '<150' => p.price < 150000,
      '150-300' => p.price >= 150000 && p.price <= 300000,
      '>300' => p.price > 300000,
      _ => true,
    };
    return matchQuery && matchCat && matchOrder && matchCol && matchSize && matchPrice;
  }).toList();

  switch (f.sort) {
    case SortOption.hargaTerendah:
      list.sort((a, b) => a.price.compareTo(b.price));
    case SortOption.hargaTertinggi:
      list.sort((a, b) => b.price.compareTo(a.price));
    case SortOption.terbaru:
      break;
  }
  return list;
});
