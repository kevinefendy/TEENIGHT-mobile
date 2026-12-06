import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/utils/currency.dart';
import '../core/widgets/centered_scroll_state.dart';
import '../core/widgets/empty_state.dart';
import '../core/widgets/error_state.dart';
import '../core/widgets/list_skeleton.dart';
import '../core/widgets/section_card.dart';
import '../core/widgets/status_badge.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import 'order_detail.dart';

class ManageOrdersScreen extends StatefulWidget {
  const ManageOrdersScreen({super.key});

  @override
  State<ManageOrdersScreen> createState() => _ManageOrdersScreenState();
}

class _ManageOrdersScreenState extends State<ManageOrdersScreen> {
  final ApiService _api = ApiService();
  List<dynamic> orders = [];
  bool loading = true;
  String? error;
  String _status = 'all';

  static const _filters = <(String, String)>[
    ('all', 'Semua'),
    ('pending', 'Menunggu'),
    ('paid', 'Dibayar'),
    ('shipped', 'Dikirim'),
    ('completed', 'Selesai'),
    ('cancelled', 'Dibatalkan'),
  ];

  List<dynamic> get _filtered {
    if (_status == 'all') return orders;
    return orders.where((raw) {
      final o = raw as Map<String, dynamic>;
      return (o['status']?.toString() ?? '') == _status;
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final token = await AuthService.instance.getToken();
      if (token != null) _api.setToken(token);
      final response = await _api.get('/orders');
      final data = response['data'];
      if (data == null || data is! List) throw ApiException('Invalid orders data');
      if (!mounted) return;
      setState(() {
        orders = data;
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
        error = 'Gagal memuat pesanan. Periksa koneksi Anda.';
        loading = false;
      });
    }
  }

  Future<void> _openDetail(Map<String, dynamic> order) async {
    final id = int.tryParse(order['id'].toString());
    if (id == null) return;
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CashierOrderDetailScreen(orderId: id)),
    );
    if (!mounted) return;
    await _loadOrders();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Pesanan'),
        actions: [
          IconButton(
            onPressed: _loadOrders,
            tooltip: 'Muat ulang',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              itemCount: _filters.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final (value, label) = _filters[i];
                final selected = _status == value;
                return ChoiceChip(
                  label: Text(label),
                  selected: selected,
                  onSelected: (_) => setState(() => _status = value),
                  selectedColor: AppColors.black,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                  backgroundColor: Colors.white,
                  side: BorderSide(color: selected ? AppColors.black : AppColors.border),
                  showCheckmark: false,
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: [
                Text(
                  loading ? 'Memuat pesanan…' : '${_filtered.length} pesanan ditampilkan',
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
                const Spacer(),
                if (_status != 'all')
                  TextButton(
                    onPressed: () => setState(() => _status = 'all'),
                    child: const Text('Tampilkan semua', style: TextStyle(fontSize: 12)),
                  ),
              ],
            ),
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (loading) return const ListSkeleton(rowCount: 5);

    if (error != null) {
      return CenteredScrollState(
        onRefresh: _loadOrders,
        child: ErrorState(subtitle: error!, onPrimary: _loadOrders),
      );
    }

    if (orders.isEmpty) {
      return CenteredScrollState(
        onRefresh: _loadOrders,
        child: const EmptyState(
          icon: Icons.receipt_long_outlined,
          title: 'Belum ada pesanan',
          subtitle: 'Pesanan dari pelanggan akan muncul di sini.',
        ),
      );
    }

    final items = _filtered;
    if (items.isEmpty) {
      return CenteredScrollState(
        onRefresh: _loadOrders,
        child: EmptyState(
          icon: Icons.filter_alt_off_outlined,
          title: 'Tidak ada pesanan',
          subtitle: 'Belum ada pesanan dengan status "${_labelOf(_status)}".',
          secondaryLabel: 'Tampilkan semua',
          onSecondary: () => setState(() => _status = 'all'),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadOrders,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, i) => _OrderCard(
          order: items[i] as Map<String, dynamic>,
          onTap: () => _openDetail(items[i] as Map<String, dynamic>),
        ),
      ),
    );
  }

  String _labelOf(String status) => _filters.firstWhere((f) => f.$1 == status).$2;
}

class _OrderCard extends StatelessWidget {
  final Map<String, dynamic> order;
  final VoidCallback onTap;

  const _OrderCard({required this.order, required this.onTap});

  String get _code => (order['order_code']?.toString() ?? '').isNotEmpty
      ? order['order_code'].toString()
      : '#${order['id']}';
  String get _customer => (order['name']?.toString() ?? '').trim();
  String get _status => order['status']?.toString() ?? '';
  String get _payment => order['payment_status']?.toString() ?? '';

  double get _total {
    final raw = order['total_price'];
    if (raw is num) return raw.toDouble();
    return double.tryParse('${raw ?? 0}') ?? 0;
  }

  String? get _date {
    final raw = order['created_at']?.toString();
    if (raw == null || raw.length < 10) return null;
    return raw.substring(0, 10);
  }

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: const BoxDecoration(
                  color: AppColors.bg,
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
                child: const Icon(Icons.receipt_long_outlined, color: AppColors.textSecondary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            _code,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                          ),
                        ),
                        if (_date != null) ...[
                          const SizedBox(width: 6),
                          Text(
                            _date!,
                            style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _customer.isEmpty ? 'Pelanggan' : _customer,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        StatusBadge(type: StatusBadge.forOrder(_status, paymentStatus: _payment)),
                        if (_payment == 'paid' &&
                            StatusBadge.forOrder(_status, paymentStatus: _payment) != BadgeType.dibayar) ...[
                          const SizedBox(width: 6),
                          const StatusBadge(type: BadgeType.dibayar),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    Currency.format(_total),
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  const Icon(Icons.chevron_right, color: AppColors.textMuted),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
