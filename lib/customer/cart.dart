import 'package:flutter/material.dart';

import '../models/product_model.dart';
import '../models/product_variant_model.dart';
import '../services/cart_service.dart';
import 'detail_product.dart';

/// Placeholder layar checkout (diimplementasikan penuh dalam Phase 4).
class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: const Center(
        child: Text('Checkout (Phase 4)'),
      ),
    );
  }
}

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<CartItem>>(
      valueListenable: CartService.instance.itemsNotifier,
      builder: (_, items, __) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Cart'),
            centerTitle: true,
          ),
          body: items.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.shopping_cart_outlined, size: 64),
                      SizedBox(height: 16),
                      Text('Your cart is empty.'),
                    ],
                  ),
                )
              : Column(
                  children: [
                    Expanded(
                      child: ListView.builder(
                        itemCount: items.length,
                        itemBuilder: (_, i) {
                          final item = items[i];
                          return _CartItemTile(item: item);
                        },
                      ),
                    ),
                    _TotalBar(items: items),
                  ],
                ),
        );
      },
    );
  }
}

class _CartItemTile extends StatelessWidget {
  final CartItem item;

  const _CartItemTile({required this.item});

  void _remove(BuildContext context) {
    CartService.instance.removeItem(item.product, item.variant);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Removed from cart')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: item.product.imageUrl != null
          ? Image.network(item.product.imageUrl!, width: 56, height: 56, fit: BoxFit.cover)
          : const Icon(Icons.image),
      title: Text(item.product.name),
      subtitle: Text('Size ${item.variant.size} ${item.product.isReadyStock ? '(stock: ${item.variant.stock})' : ''}'),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text('Rp ${item.subtotal.toStringAsFixed(0)}'),
          const SizedBox(height: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.remove),
                onPressed: item.quantity > 1
                    ? () => CartService.instance.updateQuantity(
                          item.product, item.variant, item.quantity - 1,
                        )
                    : null,
              ),
              Text('${item.quantity}'),
              IconButton(
                icon: const Icon(Icons.add),
                onPressed: item.product.isReadyStock
                    ? item.quantity < item.variant.stock
                        ? () => CartService.instance.updateQuantity(
                              item.product, item.variant, item.quantity + 1,
                            )
                        : null
                    : () => CartService.instance.updateQuantity(
                          item.product, item.variant, item.quantity + 1,
                        ),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            onPressed: () => _remove(context),
          ),
        ],
      ),
    );
  }
}

class _TotalBar extends StatelessWidget {
  final List<CartItem> items;

  const _TotalBar({required this.items});

  @override
  Widget build(BuildContext context) {
    final subtotal = CartService.instance.subtotal;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF141414),
        border: Border(top: BorderSide(color: const Color(0xFF292929))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Subtotal', style: TextStyle(fontSize: 16)),
              Text(
                'Rp ${subtotal.toStringAsFixed(0)}',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: items.isEmpty ? null : () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CheckoutScreen()),
                );
              },
              child: const Text('Proceed to Checkout'),
            ),
          ),
        ],
      ),
    );
  }
}
