import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nekopaws/core/services/cat_fact_service.dart';
import 'package:nekopaws/core/services/providers.dart';
import 'package:nekopaws/core/theme/app_colors.dart';
import 'package:nekopaws/core/theme/app_text_styles.dart';
import 'package:nekopaws/features/cats/data/models/cat_models.dart';
import 'package:nekopaws/shared/widgets/neko_button.dart';

// ============================================================
// CatsDashboardScreen — Kucingku Tab (Dashboard 1)
// Displays horizontal list of cats, feeding & health summaries
// ============================================================

class CatsDashboardScreen extends ConsumerWidget {
  const CatsDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catsAsync = ref.watch(catsProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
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
      body: catsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
        data: (cats) {
          if (cats.isEmpty) {
            return _buildEmptyState(context);
          }
          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(catsProvider);
              ref.invalidate(pendingFeedingsProvider);
              ref.invalidate(upcomingVaccinesProvider);
              ref.invalidate(catFactProvider);
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  _buildCatFactCard(ref),
                  const SizedBox(height: 8),
                  _buildCatsHorizontalList(context, cats),
                  const SizedBox(height: 32),
                  _buildTodayFeedingSection(ref),
                  const SizedBox(height: 32),
                  _buildUpcomingHealthSection(ref),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          );
        },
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
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainer,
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
              style: AppTextStyles.bodyMd.copyWith(color: context.onSurfaceVariantColor),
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

  Widget _buildCatFactCard(WidgetRef ref) {
    final factAsync = ref.watch(catFactProvider);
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
        child: factAsync.when(
          loading: () => Row(
            children: [
              const Icon(Icons.auto_awesome, color: Colors.white, size: 24),
              const SizedBox(width: 12),
              Text('Memuat fakta kucing...', style: AppTextStyles.bodyMd.copyWith(color: Colors.white70)),
            ],
          ),
          error: (_, __) => Row(
            children: [
              const Icon(Icons.info_outline, color: Colors.white, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Text('Gagal memuat fakta. Tarik ke bawah untuk refresh!', style: AppTextStyles.bodyMd.copyWith(color: Colors.white70)),
              ),
            ],
          ),
          data: (fact) => Column(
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
                fact.fact,
                style: AppTextStyles.bodyMd.copyWith(color: Colors.white, height: 1.5),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCatsHorizontalList(BuildContext context, List<CatModel> cats) {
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
            itemCount: cats.length,
            itemBuilder: (context, index) {
              final cat = cats[index];
              return _buildCatCard(context, cat, index == cats.length - 1);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCatCard(BuildContext context, CatModel cat, bool isLast) {
    return GestureDetector(
      onTap: () => context.push('/cat/${cat.id}'),
      child: Container(
        width: 110,
        margin: EdgeInsets.only(right: isLast ? 0 : 16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.outlineVariant, width: 1),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 32,
              backgroundColor: AppColors.primaryContainer.withValues(alpha: 0.2),
              backgroundImage: cat.photoPath != null ? NetworkImage(cat.photoPath!) : null,
              child: cat.photoPath == null
                  ? const Icon(Icons.pets, color: AppColors.primary)
                  : null,
            ),
            const SizedBox(height: 12),
            Text(
              cat.name,
              style: AppTextStyles.labelMd.copyWith(
                fontWeight: FontWeight.bold,
                color: context.onSurfaceColor,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (cat.breed != null)
              Text(
                cat.breed!,
                style: AppTextStyles.labelSm.copyWith(
                  color: context.onSurfaceVariantColor,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTodayFeedingSection(WidgetRef ref) {
    final pendingAsync = ref.watch(pendingFeedingsProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Jadwal Makan Terdekat', style: AppTextStyles.titleMd),
          const SizedBox(height: 12),
          pendingAsync.when(
            loading: () => const CircularProgressIndicator(),
            error: (err, _) => Text('Error: $err'),
            data: (feedings) {
              if (feedings.isEmpty) {
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Tidak ada jadwal makan terdekat.',
                    style: AppTextStyles.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
                    textAlign: TextAlign.center,
                  ),
                );
              }

              // Hanya tampilkan 2 teratas
              final displayList = feedings.take(2).toList();
              return Column(
                children: displayList.map((f) {
                  // Format jam sederhana dari ISO
                  final timeObj = DateTime.tryParse(f.scheduledTime ?? '');
                  final timeStr = timeObj != null
                      ? '${timeObj.hour.toString().padLeft(2, '0')}:${timeObj.minute.toString().padLeft(2, '0')}'
                      : '--:--';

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
                      title: Text(timeStr, style: AppTextStyles.labelMd),
                      subtitle: Text(
                        f.notes ?? 'Makanan kering',
                        style: AppTextStyles.bodyMd.copyWith(fontSize: 12),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.check_circle_outline, color: AppColors.primary),
                        onPressed: () {
                          // Catat pemberian makan (belum diimplementasikan)
                        },
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildUpcomingHealthSection(WidgetRef ref) {
    final healthAsync = ref.watch(upcomingVaccinesProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Pengingat Medis (30 Hari)', style: AppTextStyles.titleMd),
          const SizedBox(height: 12),
          healthAsync.when(
            loading: () => const CircularProgressIndicator(),
            error: (err, _) => Text('Error: $err'),
            data: (records) {
              if (records.isEmpty) {
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Tidak ada pengingat medis dalam waktu dekat.',
                    style: AppTextStyles.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
                    textAlign: TextAlign.center,
                  ),
                );
              }

              return Column(
                children: records.map((r) {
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
                      title: Text(r.type.label, style: AppTextStyles.labelMd),
                      subtitle: Text(
                        'Jatuh tempo: ${r.nextDueDate?.split('T').first ?? '-'}',
                        style: AppTextStyles.bodyMd.copyWith(fontSize: 12),
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}
