import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../core/theme/app_colors.dart';
import '../core/utils/currency.dart';
import '../core/widgets/centered_scroll_state.dart';
import '../core/widgets/empty_state.dart';
import '../core/widgets/error_state.dart';
import '../core/widgets/list_skeleton.dart';
import '../core/widgets/section_card.dart';
import '../core/widgets/status_badge.dart';
import '../models/product_model.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../services/product_service.dart';
import 'product_variants.dart';

class ManageProductsScreen extends StatefulWidget {
  const ManageProductsScreen({super.key});

  @override
  State<ManageProductsScreen> createState() => _ManageProductsScreenState();
}

class _ManageProductsScreenState extends State<ManageProductsScreen> {
  final ProductService _productService = ProductService();
  List<ProductModel> products = [];
  bool loading = true;
  String? error;
  String _query = '';

  List<ProductModel> get _filtered {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return products;
    return products.where((p) => p.name.toLowerCase().contains(q)).toList();
  }

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final data = await _productService.getProducts();
      if (!mounted) return;
      setState(() {
        products = data;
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
        error = 'Gagal memuat produk. Periksa koneksi Anda.';
        loading = false;
      });
    }
  }

  /// Membuka form produk; jika produk baru berhasil dibuat, langsung
  /// lanjut ke layar pengaturan ukuran & stok.
  Future<void> _openForm({ProductModel? product}) async {
    final result = await Navigator.push<(int, String)>(
      context,
      MaterialPageRoute(builder: (_) => ProductFormScreen(product: product)),
    );
    if (!mounted) return;
    await _loadProducts();
    if (result == null) return;
    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ProductVariantsScreen(productId: result.$1, productName: result.$2)),
    );
    if (!mounted) return;
    await _loadProducts();
  }

  Future<void> _openVariants(ProductModel p) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ProductVariantsScreen(productId: p.id, productName: p.name)),
    );
    if (!mounted) return;
    await _loadProducts();
  }

  Future<void> _deleteProduct(ProductModel p) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Produk'),
        content: Text('Produk "${p.name}" akan dihapus permanen dari katalog.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus', style: TextStyle(color: AppColors.red)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      final api = ApiService();
      final token = await AuthService.instance.getToken();
      if (token != null) api.setToken(token);
      await api.delete('/products/${p.id}');
      messenger.showSnackBar(SnackBar(content: Text('Produk "${p.name}" dihapus')));
    } on ApiException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      messenger.showSnackBar(const SnackBar(content: Text('Gagal menghapus produk')));
    }

    await _loadProducts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Produk'),
        actions: [
          IconButton(
            onPressed: _loadProducts,
            tooltip: 'Muat ulang',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        backgroundColor: AppColors.black,
        foregroundColor: AppColors.white,
        elevation: 0,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Produk'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: const InputDecoration(
                hintText: 'Cari nama produk...',
                prefixIcon: Icon(Icons.search, color: AppColors.textMuted),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: [
                Text(
                  loading ? 'Memuat produk…' : '${_filtered.length} produk ditampilkan',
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
        onRefresh: _loadProducts,
        child: ErrorState(subtitle: error!, onPrimary: _loadProducts),
      );
    }

    if (products.isEmpty) {
      return CenteredScrollState(
        onRefresh: _loadProducts,
        child: EmptyState(
          icon: Icons.inventory_2_outlined,
          title: 'Belum ada produk',
          subtitle: 'Tambahkan produk pertama agar bisa dilihat pelanggan.',
          primaryLabel: 'Tambah Produk',
          onPrimary: () => _openForm(),
        ),
      );
    }

    final items = _filtered;
    if (items.isEmpty) {
      return CenteredScrollState(
        onRefresh: _loadProducts,
        child: EmptyState(
          icon: Icons.search_off,
          title: 'Tidak ditemukan',
          subtitle: 'Tidak ada produk yang cocok dengan "$_query".',
          secondaryLabel: 'Hapus pencarian',
          onSecondary: () => setState(() => _query = ''),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadProducts,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, i) => _ProductCard(
          product: items[i],
          onEdit: () => _openForm(product: items[i]),
          onVariants: () => _openVariants(items[i]),
          onDelete: () => _deleteProduct(items[i]),
        ),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final ProductModel product;
  final VoidCallback onEdit;
  final VoidCallback onVariants;
  final VoidCallback onDelete;

  const _ProductCard({
    required this.product,
    required this.onEdit,
    required this.onVariants,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: onEdit,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              _Thumb(imageUrl: product.imageUrl),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      Currency.format(product.price),
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        StatusBadge(
                          type: product.isReadyStock ? BadgeType.readyStock : BadgeType.preOrder,
                        ),
                        if (product.collectionName != null) ...[
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              product.collectionName!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              PopupMenuButton<_ProductAction>(
                tooltip: 'Aksi produk',
                onSelected: (action) {
                  switch (action) {
                    case _ProductAction.edit:
                      onEdit();
                    case _ProductAction.variants:
                      onVariants();
                    case _ProductAction.delete:
                      onDelete();
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: _ProductAction.edit,
                    child: Row(children: [Icon(Icons.edit_outlined, size: 18), SizedBox(width: 10), Text('Ubah produk')]),
                  ),
                  PopupMenuItem(
                    value: _ProductAction.variants,
                    child: Row(children: [Icon(Icons.straighten_outlined, size: 18), SizedBox(width: 10), Text('Ukuran & Stok')]),
                  ),
                  PopupMenuItem(
                    value: _ProductAction.delete,
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline, size: 18, color: AppColors.red),
                        SizedBox(width: 10),
                        Text('Hapus produk', style: TextStyle(color: AppColors.red)),
                      ],
                    ),
                  ),
                ],
                child: const Padding(
                  padding: EdgeInsets.all(8),
                  child: Icon(Icons.more_vert, size: 20, color: AppColors.textSecondary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _ProductAction { edit, variants, delete }

class _Thumb extends StatelessWidget {
  final String? imageUrl;
  const _Thumb({this.imageUrl});

  @override
  Widget build(BuildContext context) {
    const box = BoxDecoration(
      color: AppColors.bg,
      borderRadius: BorderRadius.all(Radius.circular(12)),
    );
    if (imageUrl == null || imageUrl!.isEmpty) {
      return Container(
        width: 56,
        height: 56,
        decoration: box,
        child: const Icon(Icons.checkroom_outlined, color: AppColors.textMuted),
      );
    }
    return Container(
      width: 56,
      height: 56,
      decoration: box,
      clipBehavior: Clip.antiAlias,
      child: Image.network(
        imageUrl!,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const Icon(Icons.checkroom_outlined, color: AppColors.textMuted),
      ),
    );
  }
}

class ProductFormScreen extends StatefulWidget {
  final ProductModel? product;

  const ProductFormScreen({super.key, this.product});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _collectionIdCtrl = TextEditingController();
  final _poDaysCtrl = TextEditingController();
  String _orderType = 'ready_stock';
  bool _loading = false;
  String? _error;

  /// Gambar baru yang dipilih dari galeri (belum diunggah).
  XFile? _pickedImage;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    if (p != null) {
      _nameCtrl.text = p.name;
      _descCtrl.text = p.description ?? '';
      _priceCtrl.text = p.price.toStringAsFixed(0);
      _collectionIdCtrl.text = p.collectionId?.toString() ?? '';
      _poDaysCtrl.text = p.poDurationDays?.toString() ?? '';
      _orderType = p.orderType;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _priceCtrl.dispose();
    _collectionIdCtrl.dispose();
    _poDaysCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final picked = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 85);
      if (picked == null) return;
      if (!mounted) return;
      setState(() => _pickedImage = picked);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal membuka galeri. Periksa izin aplikasi.')),
      );
    }
  }

  /// Field form → String, karena backend menerima multipart maupun JSON
  /// dan mengonversi angkanya sendiri (`z.coerce.number()`).
  Map<String, String> get _fields => {
        'name': _nameCtrl.text.trim(),
        'description': _descCtrl.text.trim(),
        'price': _priceCtrl.text.trim(),
        'collection_id': _collectionIdCtrl.text.trim(),
        'order_type': _orderType,
        if (_orderType == 'pre_order') 'po_duration_days': _poDaysCtrl.text.trim(),
      };

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final api = ApiService();
      final token = await AuthService.instance.getToken();
      if (token != null) api.setToken(token);

      final isEdit = widget.product != null;
      late final Map<String, dynamic> response;

      if (_pickedImage != null) {
        final bytes = await _pickedImage!.readAsBytes();
        final file = http.MultipartFile.fromBytes(
          'image',
          bytes,
          filename: _pickedImage!.name,
        );
        response = isEdit
            ? await api.patchMultipart('/products/${widget.product!.id}', fields: _fields, files: [file])
            : await api.postMultipart('/products', fields: _fields, files: [file]);
      } else if (isEdit) {
        response = await api.patch('/products/${widget.product!.id}', body: _fields);
      } else {
        response = await api.post('/products', body: _fields);
      }

      if (!mounted) return;

      if (isEdit) {
        Navigator.pop(context);
        return;
      }

      final data = response['data'];
      final newId = data is Map ? int.tryParse('${data['id'] ?? ''}') : null;
      final newName = data is Map ? '${data['name'] ?? _nameCtrl.text.trim()}' : _nameCtrl.text.trim();
      // Pop dengan (id, nama) agar layar daftar langsung membuka
      // pengaturan ukuran & stok untuk produk baru.
      Navigator.pop(context, (newId ?? 0, newName));
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } catch (_) {
      setState(() => _error = 'Gagal menyimpan produk. Periksa koneksi Anda.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.product != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Ubah Produk' : 'Tambah Produk')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                Text(
                  isEdit ? 'Perbarui detail produk di bawah ini.' : 'Isi detail produk yang ingin dijual.',
                  style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 16),
                const _FieldLabel('Gambar Produk'),
                const SizedBox(height: 8),
                _ImagePickerField(
                  pickedImage: _pickedImage,
                  currentImageUrl: widget.product?.imageUrl,
                  onPick: _pickImage,
                  onRemove: () => setState(() => _pickedImage = null),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(labelText: 'Nama Produk'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descCtrl,
                  decoration: const InputDecoration(labelText: 'Deskripsi'),
                  maxLines: 3,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _priceCtrl,
                  decoration: const InputDecoration(labelText: 'Harga (Rp)'),
                  keyboardType: TextInputType.number,
                  validator: (v) => (v == null || double.tryParse(v) == null) ? 'Masukkan harga yang valid' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _collectionIdCtrl,
                  decoration: const InputDecoration(labelText: 'ID Koleksi'),
                  keyboardType: TextInputType.number,
                  validator: (v) => (v == null || int.tryParse(v) == null) ? 'Masukkan ID koleksi yang valid' : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _orderType,
                  items: const [
                    DropdownMenuItem(value: 'ready_stock', child: Text('Ready Stock')),
                    DropdownMenuItem(value: 'pre_order', child: Text('Pre-Order')),
                  ],
                  onChanged: (v) => setState(() => _orderType = v ?? 'ready_stock'),
                  decoration: const InputDecoration(labelText: 'Jenis Pesanan'),
                ),
                if (_orderType == 'pre_order') ...[
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _poDaysCtrl,
                    decoration: const InputDecoration(labelText: 'Durasi Pre-Order (hari)'),
                    keyboardType: TextInputType.number,
                  ),
                ],
                if (isEdit) ...[
                  const SizedBox(height: 16),
                  SectionCard(
                    onTap: () async {
                      final p = widget.product!;
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ProductVariantsScreen(productId: p.id, productName: p.name),
                        ),
                      );
                    },
                    padding: const EdgeInsets.all(14),
                    child: const Row(
                      children: [
                        Icon(Icons.straighten_outlined, color: AppColors.textPrimary),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Kelola Ukuran & Stok', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                              SizedBox(height: 2),
                              Text(
                                'Atur varian ukuran (S/M/L/XL) dan jumlah stoknya',
                                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.chevron_right, color: AppColors.textMuted),
                      ],
                    ),
                  ),
                ],
                if (_error != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.redSoft,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(_error!, style: const TextStyle(color: AppColors.red, fontSize: 13)),
                  ),
                ],
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _loading ? null : _save,
                    child: _loading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : Text(isEdit ? 'Simpan Perubahan' : 'Buat Produk'),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(text, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700));
  }
}

/// Kotak pemilih gambar: pratinjau gambar terpilih / gambar saat ini,
/// tombol "Pilih dari galeri" dan "Hapus".
class _ImagePickerField extends StatelessWidget {
  final XFile? pickedImage;
  final String? currentImageUrl;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  const _ImagePickerField({
    required this.pickedImage,
    required this.currentImageUrl,
    required this.onPick,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final hasPicked = pickedImage != null;
    final hasCurrent = !hasPicked && currentImageUrl != null && currentImageUrl!.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 72,
            height: 72,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: AppColors.bg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: hasPicked
                ? FutureBuilder<Uint8List>(
                    future: pickedImage!.readAsBytes(),
                    builder: (_, snapshot) {
                      if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(strokeWidth: 2));
                      return Image.memory(snapshot.data!, fit: BoxFit.cover);
                    },
                  )
                : hasCurrent
                    ? Image.network(
                        currentImageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const Icon(Icons.image_outlined, color: AppColors.textMuted),
                      )
                    : const Icon(Icons.image_outlined, color: AppColors.textMuted),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hasPicked ? 'Gambar baru dipilih' : (hasCurrent ? 'Gambar saat ini' : 'Belum ada gambar'),
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Format JPG/PNG, diunggah ke Cloudinary.',
                  style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    TextButton.icon(
                      onPressed: onPick,
                      icon: const Icon(Icons.photo_library_outlined, size: 18),
                      label: Text(hasPicked ? 'Ganti' : 'Pilih dari galeri'),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.black,
                        backgroundColor: AppColors.limeSoft,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                    ),
                    if (hasPicked || hasCurrent) ...[
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed: onRemove,
                        tooltip: 'Hapus gambar',
                        icon: const Icon(Icons.close, size: 18),
                        color: AppColors.red,
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
