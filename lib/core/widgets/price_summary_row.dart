import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../utils/currency.dart';

class PriceSummaryRow extends StatelessWidget {
  final String label;
  final num value;
  final bool isDiscount;
  final bool isTotal;

  const PriceSummaryRow({super.key, required this.label, required this.value, this.isDiscount = false, this.isTotal = false});

  @override
  Widget build(BuildContext context) {
    final color = isDiscount ? AppColors.green : AppColors.textPrimary;
    final style = TextStyle(
      fontSize: isTotal ? 16 : 14,
      fontWeight: isTotal ? FontWeight.w700 : FontWeight.w500,
      color: isTotal ? AppColors.textPrimary : color,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: TextStyle(fontSize: isTotal ? 16 : 14, color: isTotal ? AppColors.textPrimary : AppColors.textSecondary, fontWeight: isTotal ? FontWeight.w700 : FontWeight.w400))),
          Text('${isDiscount ? "- " : ""}${Currency.format(value.abs())}', style: style),
        ],
      ),
    );
  }
}
