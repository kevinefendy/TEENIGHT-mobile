import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/app_colors.dart';
import '../core/utils/currency.dart';
import '../core/widgets/action_tile.dart';
import '../core/widgets/dashboard_skeleton.dart';
import '../core/widgets/error_state.dart';
import '../core/widgets/highlight_card.dart';
import '../core/widgets/pill_label.dart';
import '../core/widgets/round_icon_button.dart';
import '../core/widgets/section_header.dart';
import '../core/widgets/stat_grid.dart';
import '../core/widgets/stat_tile.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final ApiService _api = ApiService();
  bool loading = true;
  String? error;
  int totalOrders = 0;
  int pendingOrders = 0;
  int paidOrders = 0;
  int shippedOrders = 0;
  int completedOrders = 0;
  int cancelledOrders = 0;
  double totalSales = 0;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      final token = await AuthService.instance.getToken();
      if (token != null) _api.setToken(token);
      final response = await _api.get('/orders');
      final data = response['data'];
      if (data == null || data is! List) {
        throw ApiException('Invalid dashboard data');
      }

      int total = data.length;
      int pending = 0;
      int paid = 0;
      int shipped = 0;
      int completed = 0;
      int cancelled = 0;
      double sales = 0;

      for (final raw in data) {
        final o = raw as Map<String, dynamic>;
        final status = o['status']?.toString() ?? '';
        final paymentStatus = o['payment_status']?.toString() ?? '';
        final price = (o['total_price'] is num)
            ? (o['total_price'] as num).toDouble()
            : double.tryParse('${o['total_price']}') ?? 0;

        if (status == 'pending') pending++;
        if (status == 'paid' || paymentStatus == 'paid') paid++;
        if (status == 'shipped') shipped++;
        if (status == 'completed') completed++;
        if (status == 'cancelled') cancelled++;
        if (paymentStatus == 'paid' || status == 'paid' || status == 'shipped' || status == 'completed') {
          sales += price;
        }
      }

      if (!mounted) return;
      setState(() {
        totalOrders = total;
        pendingOrders = pending;
        paidOrders = paid;
        shippedOrders = shipped;
        completedOrders = completed;
        cancelledOrders = cancelled;
        totalSales = sales;
        loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        error = e.message;
        loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        error = 'Gagal memuat data dashboard.';
        loading = false;
      });
    }
  }

  Future<void> _logout() async {
    // Router refreshListenable akan mengarahkan ke /login otomatis.
    await AuthService.instance.logout();
  }

  String get _displayName {
    final name = (AuthService.instance.userNotifier.value?.name ?? '').trim();
    if (name.isEmpty) return 'Admin';
    return name.split(RegExp(r'\s+')).first;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadStats,
          child: loading
              ? const DashboardSkeleton(tileCount: 6)
              : error != null
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        const SizedBox(height: 80),
                        ErrorState(subtitle: error!, onPrimary: _loadStats),
                      ],
                    )
                  : _buildContent(),
        ),
      ),
    );
  }

  Widget _buildContent() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          'Halo, $_displayName',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const PillLabel(text: 'ADMIN'),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Berikut ringkasan toko hari ini',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            RoundIconButton(icon: Icons.logout_outlined, tooltip: 'Keluar', onTap: _logout),
          ],
        ),
        const SizedBox(height: 20),
        HighlightCard(
          icon: Icons.trending_up_rounded,
          label: 'Total Penjualan',
          value: Currency.format(totalSales),
          subtitle: '$totalOrders pesanan tercatat di sistem',
        ),
        const SizedBox(height: 24),
        const SectionHeader(title: 'Ringkasan Pesanan'),
        const SizedBox(height: 12),
        StatGrid(
          children: [
            StatTile(
              icon: Icons.receipt_long_outlined,
              label: 'Total Pesanan',
              value: '$totalOrders',
              background: AppColors.bg,
              foreground: AppColors.black,
            ),
            StatTile(
              icon: Icons.schedule,
              label: 'Menunggu Bayar',
              value: '$pendingOrders',
              background: AppColors.orangeSoft,
              foreground: AppColors.orange,
            ),
            StatTile(
              icon: Icons.payments_outlined,
              label: 'Dibayar',
              value: '$paidOrders',
              background: AppColors.limeSoft,
              foreground: AppColors.green,
            ),
            StatTile(
              icon: Icons.local_shipping_outlined,
              label: 'Dikirim',
              value: '$shippedOrders',
              background: AppColors.blueSoft,
              foreground: AppColors.blue,
            ),
            StatTile(
              icon: Icons.check_circle_outline,
              label: 'Selesai',
              value: '$completedOrders',
              background: AppColors.tealSoft,
              foreground: AppColors.teal,
            ),
            StatTile(
              icon: Icons.cancel_outlined,
              label: 'Dibatalkan',
              value: '$cancelledOrders',
              background: AppColors.redSoft,
              foreground: AppColors.red,
            ),
          ],
        ),
        const SizedBox(height: 24),
        const SectionHeader(title: 'Kelola Toko'),
        const SizedBox(height: 12),
        ActionTile(
          icon: Icons.inventory_2_outlined,
          title: 'Kelola Produk',
          subtitle: 'Tambah, ubah, atau hapus produk',
          background: AppColors.limeSoft,
          foreground: AppColors.black,
          onTap: () => context.push('/admin/products'),
        ),
        const SizedBox(height: 12),
        ActionTile(
          icon: Icons.people_outline,
          title: 'Kelola Akun',
          subtitle: 'Lihat role pengguna yang terdaftar',
          background: AppColors.purpleSoft,
          foreground: AppColors.purple,
          onTap: () => context.push('/admin/accounts'),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
