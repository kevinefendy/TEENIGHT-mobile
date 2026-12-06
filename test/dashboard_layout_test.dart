// Layout test: blok dashboard (header, kartu sorotan, grid metrik, aksi)
// harus muat tanpa overflow di layar sempit 320px.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mobilefe/core/theme/app_colors.dart';
import 'package:mobilefe/core/widgets/action_tile.dart';
import 'package:mobilefe/core/widgets/highlight_card.dart';
import 'package:mobilefe/core/widgets/section_header.dart';
import 'package:mobilefe/core/widgets/stat_grid.dart';
import 'package:mobilefe/core/widgets/stat_tile.dart';

void main() {
  testWidgets('blok dashboard tanpa overflow di layar 320px', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const HighlightCard(
                  icon: Icons.trending_up_rounded,
                  label: 'Total Penjualan',
                  value: 'Rp12.345.678',
                  subtitle: '128 pesanan tercatat di sistem',
                ),
                const SizedBox(height: 24),
                const SectionHeader(title: 'Ringkasan Pesanan'),
                const SizedBox(height: 12),
                StatGrid(
                  children: const [
                    StatTile(
                      icon: Icons.receipt_long_outlined,
                      label: 'Total Pesanan',
                      value: '128',
                      background: AppColors.bg,
                      foreground: AppColors.black,
                    ),
                    StatTile(
                      icon: Icons.schedule,
                      label: 'Menunggu Bayar',
                      value: '12',
                      background: AppColors.orangeSoft,
                      foreground: AppColors.orange,
                    ),
                    StatTile(
                      icon: Icons.payments_outlined,
                      label: 'Dibayar',
                      value: '45',
                      background: AppColors.limeSoft,
                      foreground: AppColors.green,
                    ),
                    StatTile(
                      icon: Icons.local_shipping_outlined,
                      label: 'Dikirim',
                      value: '8',
                      background: AppColors.blueSoft,
                      foreground: AppColors.blue,
                    ),
                    StatTile(
                      icon: Icons.check_circle_outline,
                      label: 'Selesai',
                      value: '60',
                      background: AppColors.tealSoft,
                      foreground: AppColors.teal,
                    ),
                    StatTile(
                      icon: Icons.cancel_outlined,
                      label: 'Dibatalkan',
                      value: '3',
                      background: AppColors.redSoft,
                      foreground: AppColors.red,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                ActionTile(
                  icon: Icons.inventory_2_outlined,
                  title: 'Kelola Produk',
                  subtitle: 'Tambah, ubah, atau hapus produk',
                  background: AppColors.limeSoft,
                  foreground: AppColors.black,
                  onTap: () {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byType(HighlightCard), findsOneWidget);
    expect(find.byType(StatTile), findsNWidgets(6));

    await tester.scrollUntilVisible(find.byType(ActionTile), 300);
    expect(tester.takeException(), isNull);
    expect(find.byType(ActionTile), findsOneWidget);
  });
}
