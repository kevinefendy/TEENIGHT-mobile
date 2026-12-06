import 'package:flutter/material.dart';

class OrdersPlaceholderScreen extends StatelessWidget {
  const OrdersPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(child: Center(child: Text('Pesanan', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)))),
    );
  }
}
