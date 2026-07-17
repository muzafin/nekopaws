import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nekopaws/core/theme/app_colors.dart';
import 'package:nekopaws/core/theme/app_text_styles.dart';
import 'package:nekopaws/shared/widgets/neko_button.dart';

// ============================================================
// CatsDashboardScreen — Kucingku Tab (Dashboard 1)
// Tahap 1: Data statis (demonstrasi Activity & Intent)
// ============================================================

// Model data statis
class _CatStatic {
  final String id;
  final String name;
  final String breed;
  final String age;
  final String emoji;

  const _CatStatic({
    required this.id,
    required this.name,
    required this.breed,
    required this.age,
    required this.emoji,
  });
}

// Data statis kucing sebagai demonstrasi UI
const List<_CatStatic> _dummyCats = [
  _CatStatic(id: '1', name: 'Mochi', breed: 'Persia', age: '2 Tahun', emoji: '🐱'),
  _CatStatic(id: '2', name: 'Boba', breed: 'Domestik', age: '8 Bulan', emoji: '🐈'),
  _CatStatic(id: '3', name: 'Oreo', breed: 'Anggora', age: '1.5 Tahun', emoji: '🐈‍⬛'),
];

const _dummyFact = 'Kucing memiliki lebih dari 20 otot yang mengontrol telinga mereka, sehingga bisa memutar telinga hingga 180 derajat!';

const List<Map<String, String>> _dummyFeedings = [
  {'time': '07:00', 'note': 'Royal Canin Adult', 'cat': 'Mochi'},
  {'time': '12:30', 'note': 'Makanan basah tuna', 'cat': 'Boba'},
];

const List<Map<String, String>> _dummyHealth = [
  {'type': 'Vaksinasi Rabies', 'due': '2025-08-15'},
  {'type': 'Pemeriksaan Rutin', 'due': '2025-07-28'},
];

class CatsDashboardScreen extends ConsumerWidget {
  const CatsDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Kucingku'),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none),
            onPressed: () {},
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _dummyCats.isEmpty
          ? _buildEmptyState(context)
          : RefreshIndicator(
              onRefresh: () async {},
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    _buildCatFactCard(),
                    const SizedBox(height: 8),
                    _buildCatsHorizontalList(context),
                    const SizedBox(height: 32),
                    _buildTodayFeedingSection(),
                    const SizedBox(height: 32),
                    _buildUpcomingHealthSection(),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: AppColors.surfaceContainer,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.pets,
                size: 64,
                color: AppColors.primaryContainer,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Belum Ada Kucing',
              style: AppTextStyles.titleMd,
            ),
            const SizedBox(height: 8),
            Text(
              'Tambahkan profil kucing pertamamu untuk mulai mencatat jadwal makan dan rekam medisnya.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
            ),
            const SizedBox(height: 32),
            NekoButton(
              label: 'Tambah Kucing',
              onPressed: () => context.push('/add-cat'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCatFactCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.primary, AppColors.primaryContainer],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.4),
              blurRadius: 12,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.auto_awesome, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                Text('Tahukah Kamu? 🐱', style: AppTextStyles.labelMd.copyWith(color: Colors.white70)),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              _dummyFact,
              style: AppTextStyles.bodyMd.copyWith(color: Colors.white, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCatsHorizontalList(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Peliharaanku', style: AppTextStyles.titleMd),
              TextButton(
                onPressed: () => context.push('/add-cat'),
                child: const Text('Tambah'),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 140,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _dummyCats.length,
            itemBuilder: (context, index) {
              final cat = _dummyCats[index];
              return _buildCatCard(context, cat, index == _dummyCats.length - 1);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCatCard(BuildContext context, _CatStatic cat, bool isLast) {
    return GestureDetector(
      onTap: () => context.push('/cat/${cat.id}'),
      child: Container(
        width: 110,
        margin: EdgeInsets.only(right: isLast ? 0 : 16),
        decoration: BoxDecoration(
          color: AppColors.surfaceWarm,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.outlineVariant, width: 1),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 32,
              backgroundColor: AppColors.primaryContainer.withValues(alpha: 0.2),
              child: Text(cat.emoji, style: const TextStyle(fontSize: 32)),
            ),
            const SizedBox(height: 12),
            Text(
              cat.name,
              style: AppTextStyles.labelMd.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.onSurface,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              cat.breed,
              style: AppTextStyles.labelSm.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTodayFeedingSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Jadwal Makan Terdekat', style: AppTextStyles.titleMd),
          const SizedBox(height: 12),
          ..._dummyFeedings.map((f) {
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              elevation: 0,
              color: AppColors.surfaceCream,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: AppColors.outlineVariant),
              ),
              child: ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.restaurant, color: AppColors.primary),
                ),
                title: Text(f['time']!, style: AppTextStyles.labelMd),
                subtitle: Text(
                  f['note']!,
                  style: AppTextStyles.bodyMd.copyWith(fontSize: 12),
                ),
                trailing: const Icon(Icons.check_circle_outline, color: AppColors.primary),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildUpcomingHealthSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Pengingat Medis (30 Hari)', style: AppTextStyles.titleMd),
          const SizedBox(height: 12),
          ..._dummyHealth.map((r) {
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              elevation: 0,
              color: AppColors.errorContainer.withValues(alpha: 0.3),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: AppColors.statusWarning.withValues(alpha: 0.3)),
              ),
              child: ListTile(
                leading: const Icon(Icons.medical_services, color: AppColors.statusWarning),
                title: Text(r['type']!, style: AppTextStyles.labelMd),
                subtitle: Text(
                  'Jatuh tempo: ${r['due']}',
                  style: AppTextStyles.bodyMd.copyWith(fontSize: 12),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
