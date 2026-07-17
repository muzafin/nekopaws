import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nekopaws/core/services/prefs_service.dart';
import 'package:nekopaws/core/theme/app_colors.dart';
import 'package:nekopaws/core/theme/app_text_styles.dart';

// ============================================================
// ProfileScreen — Halaman Profil Pengguna
// Tahap 1: Data statis tanpa CatFactService & NotificationService
// Menampilkan info user, statistik, dan pengaturan aplikasi
// ============================================================

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _notificationsEnabled = true;
  bool _darkMode = false;

  @override
  void initState() {
    super.initState();
    final prefs = PrefsService.instance;
    _notificationsEnabled = prefs.notificationsEnabled;
    _darkMode = prefs.isDarkMode;
  }

  Future<void> _logout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Keluar dari Aplikasi?'),
        content: const Text('Kamu akan keluar dari akunmu. Data kucing tetap tersimpan di cloud.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Keluar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      await PrefsService.instance.clearAuth();
      if (context.mounted) context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final prefs = PrefsService.instance;
    final name = prefs.userName ?? 'Pengguna NekoPaws';
    final email = prefs.userEmail ?? '-';
    // Data statis: 3 kucing (Mochi, Boba, Oreo)
    const catCount = 3;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ─── Header Hero ───────────────────────────────
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryContainer],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
                  child: Column(
                    children: [
                      // Avatar
                      Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                        ),
                        child: const Center(
                          child: Text('🐱', style: TextStyle(fontSize: 44)),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        name,
                        style: AppTextStyles.headlineLgMobile.copyWith(color: Colors.white),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        email,
                        style: AppTextStyles.bodyMd.copyWith(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // ─── Stats Cards ─────────────────────────────
            Transform.translate(
              offset: const Offset(0, -24),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    _StatCard(
                      icon: '🐱',
                      label: 'Kucing',
                      value: catCount.toString(),
                    ),
                    const SizedBox(width: 12),
                    const _StatCard(
                      icon: '📍',
                      label: 'Laporan',
                      value: '-',
                    ),
                    const SizedBox(width: 12),
                    const _StatCard(
                      icon: '❤️',
                      label: 'Adopsi',
                      value: '0',
                    ),
                  ],
                ),
              ),
            ),

            // ─── Settings Sections ────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Pengaturan Notifikasi & Tema
                  _SectionCard(
                    title: 'Preferensi',
                    children: [
                      _ToggleTile(
                        icon: Icons.notifications_outlined,
                        iconColor: AppColors.primary,
                        label: 'Notifikasi',
                        subtitle: 'Pengingat jadwal makan & medis',
                        value: _notificationsEnabled,
                        onChanged: (v) async {
                          setState(() => _notificationsEnabled = v);
                          await PrefsService.instance.setNotificationsEnabled(v);
                        },
                      ),
                      _ToggleTile(
                        icon: Icons.dark_mode_outlined,
                        iconColor: Colors.indigo,
                        label: 'Mode Gelap',
                        subtitle: 'Aktifkan tema gelap (segera hadir)',
                        value: _darkMode,
                        onChanged: (v) async {
                          setState(() => _darkMode = v);
                          await PrefsService.instance.setDarkMode(v);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Menu Umum
                  _SectionCard(
                    title: 'Umum',
                    children: [
                      _MenuTile(
                        icon: Icons.info_outline,
                        iconColor: Colors.blue,
                        label: 'Tentang Aplikasi',
                        onTap: () => _showAboutDialog(context),
                      ),
                      _MenuTile(
                        icon: Icons.bookmark_outline,
                        iconColor: AppColors.primary,
                        label: 'Laporan Tersimpan (Bookmark)',
                        onTap: () => context.push('/community/bookmarks'),
                      ),
                      _MenuTile(
                        icon: Icons.privacy_tip_outlined,
                        iconColor: Colors.teal,
                        label: 'Kebijakan Privasi',
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Segera hadir!')),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Logout
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _logout(context),
                      icon: const Icon(Icons.logout, color: AppColors.error),
                      label: Text(
                        'Keluar',
                        style: AppTextStyles.buttonPrimary.copyWith(color: AppColors.error),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.error),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: Text(
                      'NekoPaws v1.0.0 · Dibuat dengan ❤️',
                      style: AppTextStyles.labelSm.copyWith(color: AppColors.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Text('🐱', style: TextStyle(fontSize: 28)),
            const SizedBox(width: 8),
            Text('NekoPaws', style: AppTextStyles.headlineLgMobile),
          ],
        ),
        content: Text(
          'Aplikasi manajemen kucing peliharaan dan komunitas peduli kucing liar.\n\nVersi: 1.0.0\nDibuat sebagai proyek tugas akhir Pemrograman Mobile.',
          style: AppTextStyles.bodyMd,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }
}

// ─── Komponen Kecil ────────────────────────────────────────

class _StatCard extends StatelessWidget {
  final String icon;
  final String label;
  final String value;

  const _StatCard({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 3)),
          ],
        ),
        child: Column(
          children: [
            Text(icon, style: const TextStyle(fontSize: 24)),
            const SizedBox(height: 4),
            Text(value, style: AppTextStyles.titleMd.copyWith(fontSize: 20)),
            Text(
              label,
              style: AppTextStyles.labelSm.copyWith(color: AppColors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SectionCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(title, style: AppTextStyles.labelMd.copyWith(color: AppColors.onSurfaceVariant)),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.outlineVariant),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }
}

class _ToggleTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleTile({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 36, height: 36,
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(label, style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.w500)),
      subtitle: Text(subtitle, style: AppTextStyles.labelSm),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeThumbColor: AppColors.primary,
        activeTrackColor: AppColors.primary.withValues(alpha: 0.4),
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final VoidCallback onTap;

  const _MenuTile({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 36, height: 36,
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(label, style: AppTextStyles.bodyMd.copyWith(fontWeight: FontWeight.w500)),
      trailing: const Icon(Icons.chevron_right, color: AppColors.onSurfaceVariant),
      onTap: onTap,
    );
  }
}
