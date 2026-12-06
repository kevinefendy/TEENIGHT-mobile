// Smoke test: layar pengaturan ukuran & stok varian produk.
//
// Catatan: tidak memakai pumpAndSettle karena skeleton loading (shimmer)
// beranimasi terus-menerus.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mobilefe/admin/product_variants.dart';

void main() {
  Future<void> pumpScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ProductVariantsScreen(productId: 1, productName: 'Kaos Hitam'),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  /// Memberi waktu animasi bottom sheet selesai tanpa pumpAndSettle.
  Future<void> pumpAnim(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
  }

  testWidgets('varian screen menampilkan header, total stok, dan tombol tambah', (tester) async {
    await pumpScreen(tester);

    expect(find.byType(Scaffold), findsOneWidget);
    expect(find.text('Ukuran & Stok'), findsOneWidget);
    expect(find.text('Total stok'), findsOneWidget);
    expect(find.text('0 pcs'), findsOneWidget);
    expect(find.text('Tambah Ukuran'), findsWidgets);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });

  testWidgets('buka bottom sheet tambah ukuran lalu tutup', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.byType(FloatingActionButton));
    await pumpAnim(tester);

    expect(find.text('Jumlah Stok (pcs)'), findsOneWidget);
    expect(find.text('S'), findsOneWidget);
    expect(find.text('M'), findsOneWidget);
    expect(find.text('L'), findsOneWidget);
    expect(find.text('XL'), findsOneWidget);
    expect(find.text('Tambah Ukuran'), findsWidgets);

    await tester.tap(find.byIcon(Icons.close));
    await pumpAnim(tester);

    expect(find.byIcon(Icons.close), findsNothing);
    expect(find.text('Jumlah Stok (pcs)'), findsNothing);
  });
}
