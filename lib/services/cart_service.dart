import 'package:flutter/foundation.dart';

import '../models/product_model.dart';
import '../models/product_variant_model.dart';

/// Item dalam keranjang belanja.
class CartItem {
  final ProductModel product;
  final ProductVariantModel variant;
  int quantity;

  CartItem({
    required this.product,
    required this.variant,
    this.quantity = 1,
  });

  double get subtotal => product.price * quantity;

  Map<String, dynamic> toJson() => {
        'product_id': product.id,
        'variant_id': variant.id,
        'quantity': quantity,
      };
}

/// Layanan keranjang belanja sederhana (diingat selama aplikasi aktif).
class CartService {
  static CartService? _instance;
  static CartService get instance => _instance ??= CartService();

  final _items = <CartItem>[];
  final ValueNotifier<List<CartItem>> itemsNotifier = ValueNotifier<List<CartItem>>([]);

  List<CartItem> get items => List.unmodifiable(_items);

  int get itemCount => _items.fold(0, (sum, i) => sum + i.quantity);

  double get subtotal => _items.fold(0.0, (sum, i) => sum + i.subtotal);

  /// Menambahkan produk ke keranjang. Jika produk+variant sudah ada, tambah qty.
  void addItem(ProductModel product, ProductVariantModel variant, {int quantity = 1}) {
    final existingIndex = _items.indexWhere(
      (i) => i.product.id == product.id && i.variant.id == variant.id,
    );

    if (existingIndex != -1) {
      final existing = _items[existingIndex];
      if (product.isReadyStock) {
        final maxAdd = variant.stock - existing.quantity;
        if (maxAdd <= 0) return;
        final add = quantity.clamp(0, maxAdd);
        if (add == 0) return;
        existing.quantity += add;
      } else {
        existing.quantity += quantity;
      }
    } else {
      if (product.isReadyStock && quantity > variant.stock) {
        quantity = variant.stock;
      }
      if (quantity < 1) return;
      _items.add(CartItem(product: product, variant: variant, quantity: quantity));
    }
    itemsNotifier.value = List.of(_items);
  }

  /// Mengubah quantity item. Ready stock tidak boleh melebihi stock.
  void updateQuantity(ProductModel product, ProductVariantModel variant, int quantity) {
    if (quantity < 1) {
      removeItem(product, variant);
      return;
    }
    if (product.isReadyStock && quantity > variant.stock) {
      quantity = variant.stock;
    }
    final index = _items.indexWhere(
      (i) => i.product.id == product.id && i.variant.id == variant.id,
    );
    if (index != -1) {
      _items[index].quantity = quantity;
      itemsNotifier.value = List.of(_items);
    }
  }

  /// Menghapus item dari keranjang.
  void removeItem(ProductModel product, ProductVariantModel variant) {
    _items.removeWhere(
      (i) => i.product.id == product.id && i.variant.id == variant.id,
    );
    itemsNotifier.value = List.of(_items);
  }

  /// Mengosongkan keranjang.
  void clear() {
    _items.clear();
    itemsNotifier.value = List.of(_items);
  }

  /// Apakah produk+variant sudah ada di keranjang.
  bool contains(ProductModel product, ProductVariantModel variant) {
    return _items.any(
      (i) => i.product.id == product.id && i.variant.id == variant.id,
    );
  }

  /// Quantity produk+variant yang sudah ada di keranjang.
  int quantityOf(ProductModel product, ProductVariantModel variant) {
    final i = _items.firstWhere(
      (it) => it.product.id == product.id && it.variant.id == variant.id,
      orElse: () => throw StateError('not found'),
    );
    return i.quantity;
  }
}
