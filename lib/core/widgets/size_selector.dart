import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class SizeSelector extends StatelessWidget {
  final List<String> sizes;
  final List<String> unavailable;
  final String? selected;
  final ValueChanged<String> onSelected;

  const SizeSelector({
    super.key,
    required this.sizes,
    this.unavailable = const [],
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: sizes.map((s) {
        final isDisabled = unavailable.contains(s);
        final isSelected = selected == s;
        return InkWell(
          onTap: isDisabled ? null : () => onSelected(s),
          borderRadius: BorderRadius.circular(10),
          child: Container(
            width: 52,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isSelected ? AppColors.black : Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: isSelected ? AppColors.black : AppColors.border),
            ),
            child: Text(
              s,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: isDisabled
                    ? AppColors.textMuted
                    : (isSelected ? Colors.white : AppColors.textPrimary),
                decoration: isDisabled ? TextDecoration.lineThrough : null,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
