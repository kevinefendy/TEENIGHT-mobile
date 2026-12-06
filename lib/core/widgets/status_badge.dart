import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

enum BadgeType {
  readyStock,
  preOrder,
  dibayar,
  dikirim,
  selesai,
  dibatalkan,
  menungguBayar,
  admin,
  kasir,
  customer,
}

class StatusBadge extends StatelessWidget {
  final BadgeType type;
  final String? label;

  const StatusBadge({super.key, required this.type, this.label});

  /// Badge untuk status pesanan dari backend (`pending`, `paid`, `shipped`, …).
  static BadgeType forOrder(String status, {String? paymentStatus}) {
    switch (status) {
      case 'paid':
        return BadgeType.dibayar;
      case 'shipped':
        return BadgeType.dikirim;
      case 'completed':
        return BadgeType.selesai;
      case 'cancelled':
        return BadgeType.dibatalkan;
      default:
        return paymentStatus == 'paid' ? BadgeType.dibayar : BadgeType.menungguBayar;
    }
  }

  /// Badge untuk status pembayaran (`paid`, `pending`, …).
  static BadgeType forPayment(String paymentStatus) =>
      paymentStatus == 'paid' ? BadgeType.dibayar : BadgeType.menungguBayar;

  /// Badge untuk role pengguna (`admin`, `cashier`, `customer`).
  static BadgeType forRole(String role) {
    switch (role) {
      case 'admin':
        return BadgeType.admin;
      case 'cashier':
        return BadgeType.kasir;
      default:
        return BadgeType.customer;
    }
  }

  @override
  Widget build(BuildContext context) {
    final (text, bg, fg) = switch (type) {
      BadgeType.readyStock => ('READY STOCK', AppColors.lime, AppColors.black),
      BadgeType.preOrder => ('PRE ORDER', AppColors.black, AppColors.white),
      BadgeType.dibayar => ('Dibayar', AppColors.limeSoft, AppColors.green),
      BadgeType.dikirim => ('Dikirim', AppColors.blueSoft, AppColors.blue),
      BadgeType.selesai => ('Selesai', AppColors.tealSoft, AppColors.teal),
      BadgeType.dibatalkan => ('Dibatalkan', AppColors.redSoft, AppColors.red),
      BadgeType.menungguBayar => ('Menunggu Bayar', AppColors.orangeSoft, AppColors.orange),
      BadgeType.admin => ('Admin', AppColors.black, AppColors.white),
      BadgeType.kasir => ('Kasir', AppColors.purpleSoft, AppColors.purple),
      BadgeType.customer => ('Customer', AppColors.bg, AppColors.textSecondary),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(
        label ?? text,
        style: TextStyle(color: fg, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.4),
      ),
    );
  }
}
