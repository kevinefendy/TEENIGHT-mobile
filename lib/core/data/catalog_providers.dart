import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/collection.dart';
import '../models/product.dart';
import 'catalog_repository.dart';

final catalogRepositoryProvider = Provider<CatalogRepository>((ref) => CatalogRepository());

final collectionsProvider = FutureProvider<List<Collection>>((ref) async {
  return ref.watch(catalogRepositoryProvider).getCollections();
});

final productsProvider = FutureProvider<List<Product>>((ref) async {
  return ref.watch(catalogRepositoryProvider).getProducts();
});

final collectionProductsProvider = FutureProvider.family<List<Product>, String>((ref, collectionId) async {
  return ref.watch(catalogRepositoryProvider).getProducts(collectionId: collectionId);
});

final productDetailProvider = FutureProvider.family<Product, String>((ref, id) async {
  return ref.watch(catalogRepositoryProvider).getProductDetail(id);
});
