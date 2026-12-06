import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Label pil kecil (chip teks) untuk role, kategori, atau penanda singkat.
class PillLabel extends StatelessWidget {
  final String text;
  final Color background;
  final Color foreground;
  final double fontSize;
  final double letterSpacing;
  final FontWeight fontWeight;

  const PillLabel({
    super.key,
    required this.text,
    this.background = AppColors.black,
    this.foreground = AppColors.lime,
    this.fontSize = 10,
    this.letterSpacing = 0.8,
    this.fontWeight = FontWeight.w800,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(20)),
      child: Text(
        text,
        style: TextStyle(
          color: foreground,
          fontSize: fontSize,
          fontWeight: fontWeight,
          letterSpacing: letterSpacing,
        ),
      ),
    );
  }
}
