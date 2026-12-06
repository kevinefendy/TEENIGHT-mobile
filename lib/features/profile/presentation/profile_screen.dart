import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/section_card.dart';
import '../../../services/auth_service.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = AuthService.instance.userNotifier.value;
    final name = user?.name ?? 'Pengguna';
    final email = user?.email ?? '-';
    final initials = name.trim().isEmpty
        ? 'TN'
        : name.trim().split(RegExp(r'\s+')).take(2).map((e) => e.isNotEmpty ? e[0].toUpperCase() : '').join();

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SizedBox(height: 8),
            const Text('Profil', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
            const SizedBox(height: 20),
            SectionCard(
              child: Row(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: const BoxDecoration(color: AppColors.black, shape: BoxShape.circle),
                    child: Center(child: Text(initials, style: const TextStyle(color: AppColors.lime, fontWeight: FontWeight.w800, fontSize: 20))),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Text(email, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                      const SizedBox(height: 2),
                      Text(user?.role ?? 'customer', style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                    ]),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _menuSection('Akun', const [
              _MenuItem(Icons.location_on_outlined, 'Alamat Saya'),
              _MenuItem(Icons.confirmation_number_outlined, 'Voucher Saya'),
              _MenuItem(Icons.favorite_border, 'Favorit'),
            ]),
            const SizedBox(height: 12),
            _menuSection('Lainnya', const [
              _MenuItem(Icons.help_outline, 'Bantuan'),
              _MenuItem(Icons.settings_outlined, 'Pengaturan'),
              _MenuItem(Icons.info_outline, 'Tentang TEENIGHT'),
            ]),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () async {
                await AuthService.instance.logout();
              },
              icon: const Icon(Icons.logout, color: AppColors.red),
              label: const Text('Keluar', style: TextStyle(color: AppColors.red)),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                side: const BorderSide(color: AppColors.red),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _menuSection(String title, List<_MenuItem> items) {
    return SectionCard(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary, letterSpacing: 0.5)),
          ),
          ...items.map((item) => ListTile(
                leading: Icon(item.icon, color: AppColors.textPrimary),
                title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.w500)),
                trailing: const Icon(Icons.chevron_right, color: AppColors.textMuted),
                onTap: () {},
                dense: true,
                visualDensity: VisualDensity.compact,
              )),
        ],
      ),
    );
  }
}

class _MenuItem {
  final IconData icon;
  final String title;
  const _MenuItem(this.icon, this.title);
}
