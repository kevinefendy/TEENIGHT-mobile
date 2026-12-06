import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'skeleton_box.dart';

/// Kerangka loading daftar: baris kartu dengan thumbnail + dua baris teks,
/// menyerupai tata letak daftar final.
class ListSkeleton extends StatelessWidget {
  final int rowCount;

  const ListSkeleton({super.key, this.rowCount = 6});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: rowCount,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, _) => const _SkeletonRow(),
    );
  }
}

class _SkeletonRow extends StatelessWidget {
  const _SkeletonRow();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: const Row(
        children: [
          SkeletonBox(width: 48, height: 48, radius: 12),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(width: double.infinity, height: 14, radius: 7),
                SizedBox(height: 10),
                SkeletonBox(width: 130, height: 12, radius: 6),
                SizedBox(height: 10),
                SkeletonBox(width: 84, height: 12, radius: 6),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
