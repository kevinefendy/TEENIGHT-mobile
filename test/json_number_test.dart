// Unit test: parser angka untuk respons API.
// Backend mengirim kolom NUMERIC sebagai String ("150000.00") — parser
// harus menanganinya agar harga & stok tampil benar di sisi customer.

import 'package:flutter_test/flutter_test.dart';

import 'package:mobilefe/core/models/order.dart';
import 'package:mobilefe/core/models/product.dart';
import 'package:mobilefe/core/utils/json_number.dart';

void main() {
  group('asInt', () {
    test('menerima num langsung', () {
      expect(asInt(150000), 150000);
      expect(asInt(150000.0), 150000);
      expect(asInt(150000.4), 150000);
      expect(asInt(150000.5), 150001);
    });

    test('menerima String desimal dari driver pg', () {
      expect(asInt('150000.00'), 150000);
      expect(asInt('0.00'), 0);
      expect(asInt('12.99'), 13);
    });

    test('fallback untuk nilai tidak valid', () {
      expect(asInt(null), 0);
      expect(asInt('abc'), 0);
      expect(asInt(''), 0);
      expect(asInt('abc', fallback: -1), -1);
    });
  });

  group('asDouble', () {
    test('menerima num dan String desimal', () {
      expect(asDouble(150000), 150000);
      expect(asDouble('150000.00'), 150000);
      expect(asDouble('150000.50'), 150000.5);
      expect(asDouble('x'), 0);
    });
  });

  group('asNullableInt', () {
    test('null dan string kosong tetap null', () {
      expect(asNullableInt(null), isNull);
      expect(asNullableInt(''), isNull);
      expect(asNullableInt('10'), 10);
      expect(asNullableInt(10.0), 10);
    });
  });

  group('Product.fromApi', () {
    test('harga NUMERIC string dibaca benar', () {
      final product = Product.fromApi({
        'id': 1,
        'name': 'Kaos Hitam',
        'price': '150000.00',
        'order_type': 'ready_stock',
        'description': 'Desc',
        'collection_name': 'Koleksi A',
        'collection_id': 3,
        'image_url': null,
      });

      expect(product.price, 150000);
      expect(product.isReadyStock, isTrue);
    });

    test('harga berupa num juga dibaca benar', () {
      final product = Product.fromApi({
        'id': 2,
        'name': 'Hoodie',
        'price': 250000,
        'order_type': 'pre_order',
        'po_duration_days': '7',
        'description': '',
        'collection_name': 'Koleksi B',
        'collection_id': 1,
      });

      expect(product.price, 250000);
      expect(product.poDays, 7);
      expect(product.isPreOrder, isTrue);
    });

    test('varian membaca stok numerik maupun string', () {
      final variant = ProductVariant.fromApi({'id': 9, 'size': 'L', 'stock': '12.00'});
      expect(variant.stock, 12);
      expect(variant.size, 'L');
    });
  });

  group('Order.fromApi', () {
    test('total_price NUMERIC string dibaca benar', () {
      final order = Order.fromApi({
        'id': 5,
        'order_code': 'TN-005',
        'status': 'paid',
        'payment_status': 'paid',
        'created_at': '2026-01-02T10:00:00.000Z',
        'total_price': '350000.00',
        'payment_method': 'qris',
        'shipping_address': 'Jl. Merdeka 1',
        'items': [
          {
            'product_variant_id': '1',
            'product_name': 'Kaos',
            'size': 'M',
            'quantity': '2',
            'price_at_purchase': '175000.00',
          },
        ],
      });

      expect(order.total, 350000);
      expect(order.items.single.price, 175000);
      expect(order.items.single.total, 350000);
      expect(order.subtotal, 350000);
    });
  });
}
