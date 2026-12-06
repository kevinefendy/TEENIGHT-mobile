import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/catalog_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/catalog_filter.dart';

class FilterBottomSheet extends ConsumerStatefulWidget {
  const FilterBottomSheet({super.key});

  @override
  ConsumerState<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends ConsumerState<FilterBottomSheet> {
  late String _orderType;
  late String _collection;
  late Set<String> _sizes;
  late String _priceRange;

  @override
  void initState() {
    super.initState();
    final f = ref.read(catalogFilterProvider);
    _orderType = f.orderType;
    _collection = f.collection;
    _sizes = {...f.sizes};
    _priceRange = f.priceRange;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 16),
            Row(
              children: [
                const Expanded(child: Text('Filter', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700))),
                IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
              ],
            ),
            const SizedBox(height: 8),
            _label('JENIS PESANAN'),
            _chipGroup(['Semua', 'Ready Stock', 'Pre Order'], _orderType, (v) => setState(() => _orderType = v)),
            const SizedBox(height: 16),
            _label('KOLEKSI'),
            _chipGroup(['Semua', ...(ref.watch(collectionsProvider).valueOrNull ?? const []).map((c) => c.name)], _collection, (v) => setState(() => _collection = v)),
            const SizedBox(height: 16),
            _label('UKURAN'),
            Wrap(
              spacing: 8, runSpacing: 8,
              children: ['S', 'M', 'L', 'XL', 'XXL'].map((s) {
                final selected = _sizes.contains(s);
                return ChoiceChip(
                  label: Text(s),
                  selected: selected,
                  onSelected: (_) => setState(() => selected ? _sizes.remove(s) : _sizes.add(s)),
                  selectedColor: AppColors.black,
                  labelStyle: TextStyle(color: selected ? Colors.white : AppColors.textPrimary, fontWeight: FontWeight.w600),
                  backgroundColor: Colors.white,
                  side: BorderSide(color: selected ? AppColors.black : AppColors.border),
                  showCheckmark: false,
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            _label('HARGA'),
            _chipGroup(
              const ['Semua', '< Rp150.000', 'Rp150–300rb', '> Rp300.000'],
              _priceLabel(_priceRange),
              (v) => setState(() => _priceRange = _priceValue(v)),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      setState(() {
                        _orderType = 'Semua'; _collection = 'Semua'; _sizes = {}; _priceRange = 'Semua';
                      });
                    },
                    child: const Text('Reset'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      final current = ref.read(catalogFilterProvider);
                      ref.read(catalogFilterProvider.notifier).apply(current.copyWith(
                        orderType: _orderType, collection: _collection, sizes: _sizes, priceRange: _priceRange,
                      ));
                      Navigator.pop(context);
                    },
                    child: const Text('Terapkan'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(t, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1, color: AppColors.textSecondary)),
      );

  Widget _chipGroup(List<String> options, String selected, ValueChanged<String> onSelect) {
    return Wrap(
      spacing: 8, runSpacing: 8,
      children: options.map((o) {
        final isSel = o == selected;
        return ChoiceChip(
          label: Text(o),
          selected: isSel,
          onSelected: (_) => onSelect(o),
          selectedColor: AppColors.black,
          labelStyle: TextStyle(color: isSel ? Colors.white : AppColors.textPrimary, fontWeight: FontWeight.w600),
          backgroundColor: Colors.white,
          side: BorderSide(color: isSel ? AppColors.black : AppColors.border),
          showCheckmark: false,
        );
      }).toList(),
    );
  }

  String _priceLabel(String v) => switch (v) {
        '<150' => '< Rp150.000',
        '150-300' => 'Rp150–300rb',
        '>300' => '> Rp300.000',
        _ => 'Semua',
      };
  String _priceValue(String label) => switch (label) {
        '< Rp150.000' => '<150',
        'Rp150–300rb' => '150-300',
        '> Rp300.000' => '>300',
        _ => 'Semua',
      };
}
