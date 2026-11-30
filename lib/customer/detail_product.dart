import 'package:flutter/material.dart';

import '../models/product_model.dart';
import '../models/product_variant_model.dart';
import '../services/auth_service.dart';
import '../services/cart_service.dart';
import '../services/product_service.dart';
import 'cart.dart';

class DetailProduct extends StatefulWidget {
  final ProductModel product;

  const DetailProduct({super.key, required this.product});

  @override
  State<DetailProduct> createState() => _DetailProductState();
}

class _DetailProductState extends State<DetailProduct> {
  final ProductService _productService = ProductService();
  List<ProductVariantModel> variants = [];
  bool loadingVariants = true;
  String? error;
  ProductVariantModel? selectedVariant;

  @override
  void initState() {
    super.initState();
    _loadVariants();
  }

  Future<void> _loadVariants() async {
    try {
      final list = await _productService.getVariants(widget.product.id);
      if (!mounted) return;
      setState(() {
        variants = list;
        loadingVariants = false;
        if (variants.isNotEmpty) selectedVariant = variants.first;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        loadingVariants = false;
        error = e.toString();
      });
    }
  }

  Future<void> _addToCart() async {
    if (selectedVariant == null) {
      setState(() => error = 'Please select a size first.');
      return;
    }

    try {
      CartService.instance.addItem(widget.product, selectedVariant!);
      if (!mounted) return;
      setState(() => error = null);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${selectedVariant!.size} added to cart'),
          action: SnackBarAction(
            label: 'View Cart',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CartScreen()),
            ),
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => error = 'Failed to add to cart.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Product Detail')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (widget.product.imageUrl != null)
            Image.network(
              widget.product.imageUrl!,
              height: 280,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
                  const SizedBox(height: 200, child: Icon(Icons.image)),
            ),
          const SizedBox(height: 20),
          Text(
            widget.product.name,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Rp ${widget.product.price.toStringAsFixed(0)}',
            style: const TextStyle(fontSize: 20),
          ),
          const SizedBox(height: 12),
          Text(
            widget.product.isReadyStock ? 'READY STOCK' : 'PRE-ORDER',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
          ),
          const Divider(height: 32),
          const Text(
            'Description',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(widget.product.description ?? 'No description available.'),
          const SizedBox(height: 24),

          // Variants / sizes
          const Text(
            'Available Sizes',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          if (loadingVariants)
            const Center(child: CircularProgressIndicator())
          else if (error != null)
            Text(error!, style: const TextStyle(color: Colors.redAccent))
          else if (variants.isEmpty)
            const Text('No sizes available.')
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: variants.map((v) {
                final selected = selectedVariant?.id == v.id;
                final inStock = v.stock > 0 || !widget.product.isReadyStock;
                return FilterChip(
                  label: Text('${v.size} (${v.stock} left)'),
                  selected: selected,
                  onSelected: inStock
                      ? (_) => setState(() => selectedVariant = v)
                      : null,
                  backgroundColor: Colors.grey.withValues(alpha: 0.1),
                );
              }).toList(),
            ),
          if (selectedVariant != null &&
              widget.product.isReadyStock &&
              selectedVariant!.stock == 0)
            const Text(
              'This size is out of stock.',
              style: TextStyle(color: Colors.redAccent, fontSize: 12),
            ),
          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed:
                  (selectedVariant == null ||
                          (widget.product.isReadyStock &&
                              selectedVariant!.stock == 0))
                      ? null
                      : _addToCart,
              child: const Text('Add to Cart'),
            ),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CartScreen()),
            ),
            child: const Text('View Cart'),
          ),
        ],
      ),
    );
  }
}
