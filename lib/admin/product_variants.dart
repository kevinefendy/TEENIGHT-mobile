import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/widgets/centered_scroll_state.dart';
import '../core/widgets/empty_state.dart';
import '../core/widgets/error_state.dart';
import '../core/widgets/list_skeleton.dart';
import '../core/widgets/section_card.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';

/// Ukuran yang diizinkan backend (lihat `variant.validation.ts`).
const kVariantSizes = ['S', 'M', 'L', 'XL'];

class _Variant {
  final int id;
  final String size;
  final int stock;

  const _Variant({required this.id, required this.size, required this.stock});

  factory _Variant.fromJson(Map<String, dynamic> json) => _Variant(
        id: int.tryParse('${json['id'] ?? ''}') ?? 0,
        size: '${json['size'] ?? ''}',
        stock: int.tryParse('${json['stock'] ?? 0}') ?? 0,
      );
}

/// Layar admin untuk mengelola varian ukuran & stok sebuah produk.
///
/// Endpoint backend:
/// - `GET    /products/:id/variants`
/// - `POST   /products/:id/variants`        `{size, stock}`
/// - `PATCH  /products/:id/variants/:vid`   `{size?, stock?}`
/// - `DELETE /products/:id/variants/:vid`
class ProductVariantsScreen extends StatefulWidget {
  final int productId;
  final String productName;

  const ProductVariantsScreen({super.key, required this.productId, required this.productName});

  @override
  State<ProductVariantsScreen> createState() => _ProductVariantsScreenState();
}

class _ProductVariantsScreenState extends State<ProductVariantsScreen> {
  List<_Variant> _variants = [];
  bool _loading = true;
  String? _error;
  bool _mutating = false;

  Future<ApiService> _api() async {
    final api = ApiService();
    final token = await AuthService.instance.getToken();
    if (token != null) api.setToken(token);
    return api;
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final api = await _api();
      final response = await api.get('/products/${widget.productId}/variants');
      final data = response['data'];
      if (data is! List) throw ApiException('Data varian tidak valid.');
      final items = data
          .whereType<Map<String, dynamic>>()
          .map(_Variant.fromJson)
          .where((v) => kVariantSizes.contains(v.size))
          .toList()
        ..sort((a, b) => kVariantSizes.indexOf(a.size).compareTo(kVariantSizes.indexOf(b.size)));
      if (!mounted) return;
      setState(() {
        _variants = items;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Gagal memuat varian. Periksa koneksi Anda.';
        _loading = false;
      });
    }
  }

  List<String> get _availableSizes =>
      kVariantSizes.where((s) => !_variants.any((v) => v.size == s)).toList();

  int get _totalStock => _variants.fold<int>(0, (sum, v) => sum + v.stock);

  Future<void> _showEditor({_Variant? variant}) async {
    if (variant == null && _availableSizes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Semua ukuran (S, M, L, XL) sudah ditambahkan.')),
      );
      return;
    }

    final result = await showModalBottomSheet<(String, int)>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _VariantSheet(
        existing: variant,
        excludedSizes: variant == null ? const <String>[] : kVariantSizes.where((s) => s != variant.size).toList(),
      ),
    );
    if (result == null || !mounted) return;

    final (size, stock) = result;
    setState(() => _mutating = true);
    try {
      final api = await _api();
      if (variant == null) {
        await api.post(
          '/products/${widget.productId}/variants',
          body: {'size': size, 'stock': stock},
        );
      } else {
        await api.patch(
          '/products/${widget.productId}/variants/${variant.id}',
          body: {'size': size, 'stock': stock},
        );
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(variant == null ? 'Ukuran $size ditambahkan' : 'Ukuran $size diperbarui')),
      );
      await _load();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal menyimpan varian')));
    } finally {
      if (mounted) setState(() => _mutating = false);
    }
  }

  Future<void> _delete(_Variant variant) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Ukuran'),
        content: Text('Ukuran ${variant.size} (${variant.stock} pcs) akan dihapus dari produk ini.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus', style: TextStyle(color: AppColors.red)),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _mutating = true);
    try {
      final api = await _api();
      await api.delete('/products/${widget.productId}/variants/${variant.id}');
      messenger.showSnackBar(SnackBar(content: Text('Ukuran ${variant.size} dihapus')));
      await _load();
    } on ApiException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      messenger.showSnackBar(const SnackBar(content: Text('Gagal menghapus varian')));
    } finally {
      if (mounted) setState(() => _mutating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ukuran & Stok'),
        actions: [
          IconButton(
            onPressed: _loading ? null : _load,
            tooltip: 'Muat ulang',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _mutating ? null : () => _showEditor(),
        backgroundColor: AppColors.black,
        foregroundColor: AppColors.white,
        elevation: 0,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Ukuran'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: SectionCard(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Total stok', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                        SizedBox(height: 2),
                        Text('Jumlah seluruh ukuran', style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
                      ],
                    ),
                  ),
                  Text(
                    '$_totalStock pcs',
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.productName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                  ),
                ),
                Text(
                  _loading ? 'Memuat…' : '${_variants.length} ukuran',
                  style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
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
    if (_loading) return const ListSkeleton(rowCount: 4);

    if (_error != null) {
      return CenteredScrollState(
        onRefresh: _load,
        child: ErrorState(subtitle: _error!, onPrimary: _load),
      );
    }

    if (_variants.isEmpty) {
      return CenteredScrollState(
        onRefresh: _load,
        child: EmptyState(
          icon: Icons.straighten_outlined,
          title: 'Belum ada ukuran',
          subtitle: 'Tambahkan ukuran S/M/L/XL beserta stoknya agar pelanggan bisa memilih.',
          primaryLabel: 'Tambah Ukuran',
          onPrimary: () => _showEditor(),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
        itemCount: _variants.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, i) {
          final v = _variants[i];
          final out = v.stock <= 0;
          return SectionCard(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: out ? AppColors.redSoft : AppColors.black,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    v.size,
                    style: TextStyle(
                      color: out ? AppColors.red : AppColors.lime,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        out ? 'Stok habis' : 'Stok ${v.stock} pcs',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: out ? AppColors.red : AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        out ? 'Tidak dapat dibeli pelanggan' : 'Tersedia untuk pelanggan',
                        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: _mutating ? null : () => _showEditor(variant: v),
                  tooltip: 'Ubah stok',
                  icon: const Icon(Icons.edit_outlined, size: 20),
                  color: AppColors.textPrimary,
                  visualDensity: VisualDensity.compact,
                ),
                IconButton(
                  onPressed: _mutating ? null : () => _delete(v),
                  tooltip: 'Hapus ukuran',
                  icon: const Icon(Icons.delete_outline, size: 20),
                  color: AppColors.red,
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Bottom sheet untuk menambah/mengubah satu varian (ukuran + stok).
class _VariantSheet extends StatefulWidget {
  final _Variant? existing;
  final List<String> excludedSizes;

  const _VariantSheet({required this.existing, required this.excludedSizes});

  @override
  State<_VariantSheet> createState() => _VariantSheetState();
}

class _VariantSheetState extends State<_VariantSheet> {
  late String _size;
  late final TextEditingController _stockCtrl;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    final allowed = kVariantSizes.where((s) => !widget.excludedSizes.contains(s)).toList();
    _size = existing?.size ?? (allowed.isNotEmpty ? allowed.first : 'S');
    _stockCtrl = TextEditingController(text: existing?.stock.toString() ?? '0');
  }

  @override
  void dispose() {
    _stockCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final stock = int.tryParse(_stockCtrl.text.trim()) ?? 0;
    Navigator.pop(context, (_size, stock));
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    final sizes = widget.existing == null
        ? kVariantSizes.where((s) => !widget.excludedSizes.contains(s)).toList()
        : kVariantSizes;

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    isEdit ? 'Ubah Ukuran ${widget.existing!.size}' : 'Tambah Ukuran',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              'Ukuran yang didukung: S, M, L, XL. Stok maksimal per ukuran bebas.',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            const Text('Ukuran', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: sizes.map((s) {
                final selected = _size == s;
                return InkWell(
                  onTap: () => setState(() => _size = s),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    width: 56,
                    height: 46,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected ? AppColors.black : Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: selected ? AppColors.black : AppColors.border),
                    ),
                    child: Text(
                      s,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: selected ? AppColors.lime : AppColors.textPrimary,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _stockCtrl,
              decoration: const InputDecoration(labelText: 'Jumlah Stok (pcs)'),
              keyboardType: TextInputType.number,
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Stok wajib diisi';
                final n = int.tryParse(v.trim());
                if (n == null) return 'Masukkan angka yang valid';
                if (n < 0) return 'Stok tidak boleh negatif';
                return null;
              },
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _submit,
                child: Text(isEdit ? 'Simpan Perubahan' : 'Tambah Ukuran'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
