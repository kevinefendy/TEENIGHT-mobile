import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/widgets/centered_scroll_state.dart';
import '../core/widgets/empty_state.dart';
import '../core/widgets/error_state.dart';
import '../core/widgets/list_skeleton.dart';
import '../core/widgets/section_card.dart';
import '../core/widgets/status_badge.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';

class ManageAccountsScreen extends StatefulWidget {
  const ManageAccountsScreen({super.key});

  @override
  State<ManageAccountsScreen> createState() => _ManageAccountsScreenState();
}

class _ManageAccountsScreenState extends State<ManageAccountsScreen> {
  List<dynamic> users = [];
  bool loading = true;
  String? error;
  String _query = '';

  List<dynamic> get _filtered {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return users;
    return users.where((raw) {
      final u = raw as Map<String, dynamic>;
      final name = (u['name']?.toString() ?? '').toLowerCase();
      final email = (u['email']?.toString() ?? '').toLowerCase();
      return name.contains(q) || email.contains(q);
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final api = ApiService();
      final token = await AuthService.instance.getToken();
      if (token != null) api.setToken(token);
      final response = await api.get('/users');
      final data = response['data'];
      if (data == null || data is! List) throw ApiException('Invalid users data');
      if (!mounted) return;
      setState(() {
        users = data;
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
        error = 'Gagal memuat daftar akun. Periksa koneksi Anda.';
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Akun'),
        actions: [
          IconButton(
            onPressed: _loadUsers,
            tooltip: 'Muat ulang',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: const InputDecoration(
                hintText: 'Cari nama atau email...',
                prefixIcon: Icon(Icons.search, color: AppColors.textMuted),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: [
                Text(
                  loading ? 'Memuat akun…' : '${_filtered.length} akun ditampilkan',
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
                const Spacer(),
                if (_query.isNotEmpty)
                  TextButton(
                    onPressed: () => setState(() => _query = ''),
                    child: const Text('Hapus pencarian', style: TextStyle(fontSize: 12)),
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
        onRefresh: _loadUsers,
        child: ErrorState(subtitle: error!, onPrimary: _loadUsers),
      );
    }

    if (users.isEmpty) {
      return CenteredScrollState(
        onRefresh: _loadUsers,
        child: const EmptyState(
          icon: Icons.people_outline,
          title: 'Belum ada akun',
          subtitle: 'Akun yang terdaftar di sistem akan muncul di sini.',
        ),
      );
    }

    final items = _filtered;
    if (items.isEmpty) {
      return CenteredScrollState(
        onRefresh: _loadUsers,
        child: EmptyState(
          icon: Icons.search_off,
          title: 'Tidak ditemukan',
          subtitle: 'Tidak ada akun yang cocok dengan "$_query".',
          secondaryLabel: 'Hapus pencarian',
          onSecondary: () => setState(() => _query = ''),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadUsers,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, i) => _AccountCard(user: items[i] as Map<String, dynamic>),
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  final Map<String, dynamic> user;
  const _AccountCard({required this.user});

  String get _name => (user['name']?.toString() ?? '').trim();
  String get _email => (user['email']?.toString() ?? '').trim();
  String get _role => (user['role']?.toString() ?? 'customer').trim();

  String get _initials {
    if (_name.isEmpty) return '?';
    return _name
        .split(RegExp(r'\s+'))
        .take(2)
        .map((e) => e.isNotEmpty ? e[0].toUpperCase() : '')
        .join();
  }

  (Color, Color) get _avatarColors => switch (_role) {
        'admin' => (AppColors.black, AppColors.lime),
        'cashier' => (AppColors.purpleSoft, AppColors.purple),
        _ => (AppColors.bg, AppColors.textSecondary),
      };

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = _avatarColors;
    return SectionCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
            child: Center(
              child: Text(
                _initials,
                style: TextStyle(color: fg, fontWeight: FontWeight.w800, fontSize: 15),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _name.isEmpty ? '(tanpa nama)' : _name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 3),
                Text(
                  _email.isEmpty ? '-' : _email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          StatusBadge(type: StatusBadge.forRole(_role)),
        ],
      ),
    );
  }
}
