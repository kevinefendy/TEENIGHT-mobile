import 'package:flutter/material.dart';

/// Judul bagian pada layar dashboard/daftar, opsional dengan aksi di kanan.
class SectionHeader extends StatelessWidget {
  final String title;
  final Widget? action;

  const SectionHeader({super.key, required this.title, this.action});

  @override
  Widget build(BuildContext context) {
    if (action == null) {
      return Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700));
    }
    return Row(
      children: [
        Expanded(
          child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        ),
        action!,
      ],
    );
  }
}
