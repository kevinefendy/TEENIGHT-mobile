import '../models/collection.dart';
import '../models/order.dart';
import '../models/product.dart';
import '../widgets/status_badge.dart';

class MockData {
  MockData._();

  static const collections = <Collection>[
    Collection(id: 'night-series', name: 'Night Series', subtitle: 'Dark essentials for the night', productCount: 48),
    Collection(id: 'essentials', name: 'Essentials', subtitle: 'Everyday streetwear staples', productCount: 32),
    Collection(id: 'archive-drop', name: 'Archive Drop', subtitle: 'Limited archive pieces', productCount: 12),
  ];

  static const products = <Product>[
    Product(
      id: 'p1', name: 'Heavyweight Boxy Tee', price: 150000,
      collectionName: 'Night Series', collectionId: 'night-series',
      type: ProductType.readyStock, category: 'T-Shirt',
      description: 'Kaos boxy fit dengan bahan heavyweight cotton yang nyaman dan tahan lama. Cocok untuk gaya streetwear harian.',
      sizes: ['S', 'M', 'L', 'XL', 'XXL'], unavailableSizes: ['XXL'], stock: 12,
    ),
    Product(
      id: 'p2', name: 'Shadow Cargo Pants', price: 275000,
      collectionName: 'Night Series', collectionId: 'night-series',
      type: ProductType.preOrder, category: 'Celana',
      description: 'Cargo pants dengan potongan relaxed dan detail utility pocket. Material twill premium.',
      sizes: ['S', 'M', 'L', 'XL'], stock: 0, poDays: 14,
    ),
    Product(
      id: 'p3', name: 'Midnight Hoodie', price: 320000,
      collectionName: 'Night Series', collectionId: 'night-series',
      type: ProductType.readyStock, category: 'Hoodie',
      description: 'Hoodie fleece tebal dengan fit oversized. Nyaman untuk cuaca malam.',
      sizes: ['M', 'L', 'XL'], stock: 8,
    ),
    Product(
      id: 'p4', name: 'Night Runner Jacket', price: 450000,
      collectionName: 'Night Series', collectionId: 'night-series',
      type: ProductType.preOrder, category: 'Jacket',
      description: 'Jaket ringan dengan detail reflektif dan zipper premium.',
      sizes: ['S', 'M', 'L', 'XL'], stock: 0, poDays: 21,
    ),
  ];

  static const orders = <Order>[
    Order(
      id: 'TN-20261130-001',
      date: '30 Nov 2026',
      status: BadgeType.menungguBayar,
      items: [
        OrderItem(productId: 'p1', name: 'Heavyweight Boxy Tee', size: 'M', qty: 1, price: 150000),
        OrderItem(productId: 'p2', name: 'Shadow Cargo Pants', size: 'L', qty: 1, price: 275000),
      ],
      shippingCost: 12000,
      discount: 85000,
      paymentMethod: 'BCA Virtual Account',
      address: 'Raka Pratama · Jl. Kemang Raya No. 10, Jakarta Selatan',
    ),
    Order(
      id: 'TN-20261128-014',
      date: '28 Nov 2026',
      status: BadgeType.dikirim,
      items: [
        OrderItem(productId: 'p3', name: 'Midnight Hoodie', size: 'L', qty: 1, price: 320000),
      ],
      shippingCost: 15000,
      discount: 0,
      paymentMethod: 'QRIS',
      address: 'Raka Pratama · Jl. Kemang Raya No. 10, Jakarta Selatan',
    ),
    Order(
      id: 'TN-20261120-008',
      date: '20 Nov 2026',
      status: BadgeType.selesai,
      items: [
        OrderItem(productId: 'p1', name: 'Heavyweight Boxy Tee', size: 'L', qty: 2, price: 150000),
      ],
      shippingCost: 12000,
      discount: 30000,
      paymentMethod: 'GoPay',
      address: 'Raka Pratama · Jl. Kemang Raya No. 10, Jakarta Selatan',
    ),
    Order(
      id: 'TN-20261115-003',
      date: '15 Nov 2026',
      status: BadgeType.dibatalkan,
      items: [
        OrderItem(productId: 'p4', name: 'Night Runner Jacket', size: 'M', qty: 1, price: 450000),
      ],
      shippingCost: 0,
      discount: 0,
      paymentMethod: 'BCA Virtual Account',
      address: 'Raka Pratama · Jl. Kemang Raya No. 10, Jakarta Selatan',
    ),
  ];
}
