
import 'package:flutter/material.dart';
import '../models/product_model.dart';

class DetailProduct extends StatelessWidget {
  final ProductModel product;

  const DetailProduct({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Product Detail')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (product.imageUrl != null)
            Image.network(
              product.imageUrl!,
              height: 280,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
                  const SizedBox(height: 200, child: Icon(Icons.image)),
            ),
          const SizedBox(height: 20),
          Text(
            product.name,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Rp ${product.price.toStringAsFixed(0)}',
            style: const TextStyle(fontSize: 20),
          ),
          const SizedBox(height: 12),
          Text(product.isReadyStock ? 'READY STOCK' : 'PRE-ORDER'),
          const Divider(height: 32),
          const Text(
            'Description',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(product.description ?? 'No description available.'),
        ],
      ),
    );
  }
}
