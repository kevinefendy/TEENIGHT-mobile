import 'package:flutter_riverpod/flutter_riverpod.dart';

class CheckoutDraftItem {
  final String productId;
  final String variantId;
  final String name;
  final String size;
  final int qty;
  final int price;
  final String? imageUrl;
  final bool isPreOrder;

  const CheckoutDraftItem({
    required this.productId,
    required this.variantId,
    required this.name,
    required this.size,
    required this.qty,
    required this.price,
    this.imageUrl,
    this.isPreOrder = false,
  });

  int get total => price * qty;
}

class CheckoutDraft {
  final List<CheckoutDraftItem> items;
  final String address;

  const CheckoutDraft({this.items = const [], this.address = ''});

  int get subtotal => items.fold(0, (s, i) => s + i.total);
}

class CheckoutDraftNotifier extends Notifier<CheckoutDraft?> {
  @override
  CheckoutDraft? build() => null;

  void setDraft(CheckoutDraft draft) => state = draft;
  void clear() => state = null;
}

final checkoutDraftProvider = NotifierProvider<CheckoutDraftNotifier, CheckoutDraft?>(CheckoutDraftNotifier.new);
