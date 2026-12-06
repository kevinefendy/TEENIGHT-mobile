import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../admin/dashboard.dart';
import '../../admin/manage_accounts.dart';
import '../../admin/manage_products.dart';
import '../../admin/product_variants.dart';
import '../../cashier/dashboard.dart';
import '../../cashier/manage_orders.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/catalog/presentation/catalog_screen.dart';
import '../../features/checkout/presentation/checkout_screen.dart';
import '../../features/checkout/presentation/order_success_screen.dart';
import '../../features/collection/presentation/collection_detail_screen.dart';
import '../../features/collection/presentation/collection_list_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/orders/presentation/order_detail_screen.dart';
import '../../features/orders/presentation/orders_screen.dart';
import '../../features/payment/presentation/payment_process_screen.dart';
import '../../features/payment/presentation/payment_screen.dart';
import '../../features/payment/presentation/payment_success_screen.dart';
import '../../features/product_detail/presentation/product_detail_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../services/auth_service.dart';
import 'app_shell.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

/// Lokasi home untuk setiap role — dipakai redirect saat login dan
/// saat role mencoba membuka area yang bukan miliknya.
String homeForRole(String role) {
  switch (role) {
    case 'admin':
      return '/admin';
    case 'cashier':
      return '/cashier';
    default:
      return '/collections';
  }
}

/// Guard murni: hanya menentukan lokasi tujuan dari status auth + role.
/// Tidak ada I/O atau navigasi di sini.
String? _authRedirect(GoRouterState state) {
  final user = AuthService.instance.userNotifier.value;
  final location = state.matchedLocation;
  final onAuthPage = location == '/login' || location == '/register';

  if (user == null) return onAuthPage ? null : '/login';
  if (onAuthPage) return homeForRole(user.role);

  // Area admin hanya boleh diakses role admin, area kasir hanya kasir.
  final onAdminArea = location == '/admin' || location.startsWith('/admin/');
  if (onAdminArea && user.role != 'admin') return homeForRole(user.role);

  final onCashierArea = location == '/cashier' || location.startsWith('/cashier/');
  if (onCashierArea && user.role != 'cashier') return homeForRole(user.role);

  return null;
}

final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  // Session sudah di-restore di main() sebelum runApp, jadi role sudah diketahui
  // saat router dibuat — admin/kasir langsung membuka panelnya saat app dibuka.
  initialLocation: homeForRole(AuthService.instance.userNotifier.value?.role ?? 'customer'),
  refreshListenable: AuthService.instance.userNotifier,
  redirect: (context, state) => _authRedirect(state),
  errorBuilder: (context, state) => Scaffold(
    appBar: AppBar(title: const Text('Halaman tidak ditemukan')),
    body: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('Halaman yang kamu tuju tidak ada.'),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => context.go(homeForRole(AuthService.instance.userNotifier.value?.role ?? 'customer')),
            child: const Text('Ke Beranda'),
          ),
        ],
      ),
    ),
  ),
  routes: [
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterScreen(),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) => AppShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(routes: [
          GoRoute(path: '/home', builder: (context, state) => const HomeScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/collections',
            builder: (context, state) => const CollectionListScreen(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (context, state) => CollectionDetailScreen(collectionId: state.pathParameters['id'] ?? ''),
              ),
            ],
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/orders', builder: (context, state) => const OrdersScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/profile', builder: (context, state) => const ProfileScreen()),
        ]),
      ],
    ),
    GoRoute(
      path: '/catalog',
      builder: (context, state) => const CatalogScreen(),
    ),
    GoRoute(
      path: '/product/:id',
      builder: (context, state) => ProductDetailScreen(productId: state.pathParameters['id'] ?? ''),
    ),
    GoRoute(
      path: '/checkout',
      builder: (context, state) => const CheckoutScreen(),
    ),
    GoRoute(
      path: '/order-success',
      builder: (context, state) => OrderSuccessScreen(
        orderId: state.uri.queryParameters['orderId'] ?? '',
        orderCode: state.uri.queryParameters['orderCode'] ?? '',
        total: state.uri.queryParameters['total'] ?? '',
      ),
    ),
    GoRoute(
      path: '/payment',
      builder: (context, state) => PaymentScreen(orderId: state.uri.queryParameters['orderId'] ?? ''),
    ),
    GoRoute(
      path: '/payment/process',
      builder: (context, state) => const PaymentProcessScreen(),
    ),
    GoRoute(
      path: '/payment/success',
      builder: (context, state) => PaymentSuccessScreen(
        orderCode: state.uri.queryParameters['orderCode'] ?? '',
        total: state.uri.queryParameters['total'] ?? '',
      ),
    ),
    GoRoute(
      path: '/orders/:id',
      builder: (context, state) => OrderDetailScreen(orderId: state.pathParameters['id'] ?? ''),
    ),
    // Area admin — hanya bisa diakses role admin (lihat _authRedirect).
    GoRoute(
      path: '/admin',
      builder: (context, state) => const AdminDashboard(),
      routes: [
        GoRoute(
          path: 'products',
          builder: (context, state) => const ManageProductsScreen(),
          routes: [
            GoRoute(
              path: ':id/variants',
              builder: (context, state) => ProductVariantsScreen(
                productId: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
                productName: state.uri.queryParameters['name'] ?? 'Produk',
              ),
            ),
          ],
        ),
        GoRoute(
          path: 'accounts',
          builder: (context, state) => const ManageAccountsScreen(),
        ),
      ],
    ),
    // Area kasir — hanya bisa diakses role kasir (lihat _authRedirect).
    GoRoute(
      path: '/cashier',
      builder: (context, state) => const CashierDashboard(),
      routes: [
        GoRoute(
          path: 'orders',
          builder: (context, state) => const ManageOrdersScreen(),
        ),
      ],
    ),
  ],
);
