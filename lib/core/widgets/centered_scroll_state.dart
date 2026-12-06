import 'package:flutter/material.dart';

/// Membungkus layar state (kosong / error / kosong-filter) agar tetap
/// bisa ditarik untuk refresh sekaligus terpusat secara vertikal.
class CenteredScrollState extends StatelessWidget {
  final Future<void> Function()? onRefresh;
  final Widget child;

  const CenteredScrollState({super.key, this.onRefresh, required this.child});

  @override
  Widget build(BuildContext context) {
    final content = LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(child: child),
        ),
      ),
    );
    if (onRefresh == null) return content;
    return RefreshIndicator(onRefresh: onRefresh!, child: content);
  }
}
