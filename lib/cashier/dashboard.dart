import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/app_colors.dart';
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

class CashierDashboard extends StatefulWidget {
  const CashierDashboard({super.key});

  @override
  State<CashierDashboard> createState() => _CashierDashboardState();
}

class _CashierDashboardState extends State<CashierDashboard> {
  final ApiService _api = ApiService();
  bool loading = true;
  String? error;
  int totalOrders = 0;
  int pendingOrders = 0;
  int paidOrders = 0;
  int shippedOrders = 0;
  int completedOrders = 0;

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
      if (data == null || data is! List) throw ApiException('Invalid data');

      int total = data.length;
      int pending = 0, paid = 0, shipped = 0, completed = 0;
      for (final raw in data) {
        final o = raw as Map<String, dynamic>;
        final status = o['status']?.toString() ?? '';
        if (status == 'pending') pending++;
        if (status == 'paid') paid++;
        if (status == 'shipped') shipped++;
        if (status == 'completed') completed++;
      }

      if (!mounted) return;
      setState(() {
        totalOrders = total;
        pendingOrders = pending;
        paidOrders = paid;
        shippedOrders = shipped;
        completedOrders = completed;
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
    if (name.isEmpty) return 'Kasir';
    return name.split(RegExp(r'\s+')).first;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadStats,
          child: loading
              ? const DashboardSkeleton(tileCount: 4)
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
                      const PillLabel(text: 'KASIR'),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Proses pesanan pelanggan dengan cepat',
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
          icon: Icons.pending_actions_outlined,
          label: 'Perlu Diproses',
          value: '$pendingOrders',
          subtitle: pendingOrders == 0
              ? 'Tidak ada pesanan yang tertunda, bagus!'
              : 'pesanan menunggu tindakan kasir',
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
          ],
        ),
        const SizedBox(height: 24),
        const SectionHeader(title: 'Pekerjaan Hari Ini'),
        const SizedBox(height: 12),
        ActionTile(
          icon: Icons.receipt_long_outlined,
          title: 'Kelola Pesanan',
          subtitle: 'Ubah status pesanan & isi nomor resi',
          background: AppColors.limeSoft,
          foreground: AppColors.black,
          onTap: () => context.push('/cashier/orders'),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
