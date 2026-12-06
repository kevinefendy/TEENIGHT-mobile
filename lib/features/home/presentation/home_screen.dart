import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/data/catalog_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/product_card.dart';
import '../../../services/auth_service.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = AuthService.instance.userNotifier.value;
    final collectionsAsync = ref.watch(collectionsProvider);
    final productsAsync = ref.watch(productsProvider);
    final name = (user?.name ?? 'there').split(' ').first;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(collectionsProvider);
            ref.invalidate(productsProvider);
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Halo, $name', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        const Text('Temukan gaya streetwear terbaru.', style: TextStyle(color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  IconButton(onPressed: () => context.push('/catalog'), icon: const Icon(Icons.search)),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: AppColors.black, borderRadius: BorderRadius.circular(20)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: AppColors.lime, borderRadius: BorderRadius.circular(20)),
                      child: const Text('NEW DROP', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.black)),
                    ),
                    const SizedBox(height: 12),
                    const Text('TEENIGHT\nStreetwear Collection', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800, height: 1.2)),
                    const SizedBox(height: 8),
                    Text('Essentials hitam dengan aksen lime khas TEENIGHT.', style: TextStyle(color: Colors.white.withValues(alpha: 0.75))),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => context.push('/catalog'),
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.lime, foregroundColor: AppColors.black),
                      child: const Text('Belanja Sekarang'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _sectionHeader('Koleksi', onTap: () => context.go('/collections')),
              const SizedBox(height: 12),
              collectionsAsync.when(
                loading: () => const SizedBox(height: 90, child: Center(child: CircularProgressIndicator())),
                error: (e, _) => Text(e.toString(), style: const TextStyle(color: AppColors.textSecondary)),
                data: (collections) => SizedBox(
                  height: 90,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: collections.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (_, i) {
                      final c = collections[i];
                      return InkWell(
                        onTap: () => context.push('/collections/${c.id}'),
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          width: 160,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
                              const SizedBox(height: 4),
                              Text('${c.productCount} produk', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 24),
              _sectionHeader('Produk Pilihan', onTap: () => context.push('/catalog')),
              const SizedBox(height: 12),
              productsAsync.when(
                loading: () => const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator())),
                error: (e, _) => Text(e.toString(), style: const TextStyle(color: AppColors.textSecondary)),
                data: (products) {
                  final items = products.take(4).toList();
                  if (items.isEmpty) return const Text('Belum ada produk.', style: TextStyle(color: AppColors.textSecondary));
                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: items.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.68, crossAxisSpacing: 12, mainAxisSpacing: 16),
                    itemBuilder: (_, i) => ProductCard(product: items[i], onTap: () => context.push('/product/${items[i].id}')),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionHeader(String title, {VoidCallback? onTap}) {
    return Row(
      children: [
        Expanded(child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700))),
        if (onTap != null) TextButton(onPressed: onTap, child: const Text('Lihat Semua')),
      ],
    );
  }
}
