import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class QuantityStepper extends StatelessWidget {
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  const QuantityStepper({super.key, required this.value, this.min = 1, this.max = 99, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _btn(Icons.remove, value > min ? () => onChanged(value - 1) : null),
          SizedBox(width: 40, child: Center(child: Text('$value', style: const TextStyle(fontWeight: FontWeight.w600)))),
          _btn(Icons.add, value < max ? () => onChanged(value + 1) : null),
        ],
      ),
    );
  }

  Widget _btn(IconData icon, VoidCallback? onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(width: 40, height: 40, child: Icon(icon, size: 18, color: onTap == null ? AppColors.textMuted : AppColors.textPrimary)),
    );
  }
}
