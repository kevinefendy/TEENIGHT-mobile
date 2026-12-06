import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/order.dart';
import 'order_repository.dart';

final orderRepositoryProvider = Provider<OrderRepository>((ref) => OrderRepository());

final myOrdersProvider = FutureProvider<List<Order>>((ref) async {
  return ref.watch(orderRepositoryProvider).getMyOrders();
});
