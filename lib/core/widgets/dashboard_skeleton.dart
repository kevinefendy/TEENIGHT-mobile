import 'package:flutter/material.dart';
import 'skeleton_box.dart';
import 'stat_grid.dart';

/// Kerangka loading dashboard: menyerupai bentuk konten final
/// (header + kartu sorotan + grid metrik) agar tidak ada lompatan layout.
class DashboardSkeleton extends StatelessWidget {
  final int tileCount;

  const DashboardSkeleton({super.key, this.tileCount = 4});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonBox(width: 170, height: 26, radius: 8),
                  SizedBox(height: 8),
                  SkeletonBox(width: 210, height: 14, radius: 7),
                ],
              ),
            ),
            SizedBox(width: 12),
            SkeletonBox(width: 40, height: 40, radius: 20),
          ],
        ),
        const SizedBox(height: 20),
        const SkeletonBox(width: double.infinity, height: 124, radius: 18),
        const SizedBox(height: 24),
        const SkeletonBox(width: 150, height: 18, radius: 8),
        const SizedBox(height: 12),
        StatGrid(
          children: List.generate(
            tileCount,
            (_) => const SkeletonBox(width: double.infinity, height: 114, radius: 14),
          ),
        ),
      ],
    );
  }
}
