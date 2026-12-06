import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/data/catalog_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/collection_card.dart';

class CollectionListScreen extends ConsumerStatefulWidget {
  const CollectionListScreen({super.key});

  @override
  ConsumerState<CollectionListScreen> createState() => _CollectionListScreenState();
}

class _CollectionListScreenState extends ConsumerState<CollectionListScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final collectionsAsync = ref.watch(collectionsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Koleksi'),
        actions: [IconButton(onPressed: () {}, icon: const Icon(Icons.tune))],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _searchCtrl,
            onChanged: (v) => setState(() => _query = v),
            decoration: const InputDecoration(hintText: 'Cari koleksi...', prefixIcon: Icon(Icons.search)),
          ),
          const SizedBox(height: 20),
          collectionsAsync.when(
            loading: () => const Padding(padding: EdgeInsets.only(top: 48), child: Center(child: CircularProgressIndicator())),
            error: (e, _) => Padding(
              padding: const EdgeInsets.only(top: 48),
              child: Center(
                child: Column(children: [
                  Text(e.toString(), textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textSecondary)),
                  const SizedBox(height: 12),
                  OutlinedButton(onPressed: () => ref.invalidate(collectionsProvider), child: const Text('Coba lagi')),
                ]),
              ),
            ),
            data: (collections) {
              final items = collections.where((c) {
                final q = _query.toLowerCase();
                return c.name.toLowerCase().contains(q) || c.subtitle.toLowerCase().contains(q);
              }).toList();
              if (items.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.only(top: 48),
                  child: Center(child: Text('Koleksi tidak ditemukan', style: TextStyle(color: AppColors.textSecondary))),
                );
              }
              return Column(
                children: items
                    .map((c) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: CollectionCard(collection: c, onTap: () => context.push('/collections/${c.id}')),
                        ))
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}
