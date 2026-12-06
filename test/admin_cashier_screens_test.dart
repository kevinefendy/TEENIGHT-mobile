// Smoke test: layar admin & kasir harus render tanpa exception
// pada state loading, error, maupun konten.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mobilefe/admin/dashboard.dart';
import 'package:mobilefe/admin/manage_accounts.dart';
import 'package:mobilefe/admin/manage_products.dart';
import 'package:mobilefe/cashier/dashboard.dart';
import 'package:mobilefe/cashier/manage_orders.dart';

void main() {
  Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
    await tester.pumpWidget(MaterialApp(home: screen));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  testWidgets('admin dashboard renders', (tester) async {
    await pumpScreen(tester, const AdminDashboard());
    expect(find.byType(Scaffold), findsOneWidget);
    expect(find.byType(RefreshIndicator), findsOneWidget);
  });

  testWidgets('admin products screen renders with search and add button', (tester) async {
    await pumpScreen(tester, const ManageProductsScreen());
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Tambah Produk'), findsWidgets);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });

  testWidgets('admin accounts screen renders', (tester) async {
    await pumpScreen(tester, const ManageAccountsScreen());
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Kelola Akun'), findsOneWidget);
  });

  testWidgets('cashier dashboard renders', (tester) async {
    await pumpScreen(tester, const CashierDashboard());
    expect(find.byType(Scaffold), findsOneWidget);
    expect(find.byType(RefreshIndicator), findsOneWidget);
  });

  testWidgets('cashier orders screen renders with status filters', (tester) async {
    await pumpScreen(tester, const ManageOrdersScreen());
    expect(find.text('Semua'), findsWidgets);
    expect(find.text('Dikirim'), findsWidgets);
    expect(find.text('Kelola Pesanan'), findsWidgets);
  });
}
