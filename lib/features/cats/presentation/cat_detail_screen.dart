import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nekopaws/core/services/providers.dart';
import 'package:nekopaws/core/theme/app_colors.dart';
import 'package:nekopaws/core/theme/app_text_styles.dart';
import 'package:nekopaws/features/cats/data/models/cat_models.dart';

// ============================================================
// CatDetailScreen — Health Log Style Detail Page
// Tabs: Info, Feeding, Health
// ============================================================

class CatDetailScreen extends ConsumerStatefulWidget {
  final String catId;

  const CatDetailScreen({super.key, required this.catId});

  @override
  ConsumerState<CatDetailScreen> createState() => _CatDetailScreenState();
}

class _CatDetailScreenState extends ConsumerState<CatDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      setState(() {}); // trigger rebuild to update FAB visibility
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final catAsync = ref.watch(catDetailProvider(widget.catId));

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: catAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
        data: (cat) {
          if (cat == null) {
            return const Center(child: Text('Kucing tidak ditemukan'));
          }
          return NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) {
              return [
                SliverAppBar(
                  expandedHeight: 250,
                  pinned: true,
                  flexibleSpace: FlexibleSpaceBar(
                    title: Text(cat.name, style: AppTextStyles.titleMd.copyWith(color: Colors.white)),
                    background: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (cat.photoPath != null)
                          Image.network(cat.photoPath!, fit: BoxFit.cover)
                        else
                          Container(
                            color: AppColors.primaryContainer,
                            child: const Icon(Icons.pets, size: 80, color: Colors.white54),
                          ),
                        // Gradient overlay for text readability
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.transparent, Colors.black54],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _SliverAppBarDelegate(
                    TabBar(
                      controller: _tabController,
                      labelColor: AppColors.primary,
                      unselectedLabelColor: context.onSurfaceVariantColor,
                      indicatorColor: AppColors.primary,
                      tabs: const [
                        Tab(text: 'Info'),
                        Tab(text: 'Makan'),
                        Tab(text: 'Medis'),
                      ],
                    ),
                  ),
                ),
              ];
            },
            body: TabBarView(
              controller: _tabController,
              children: [
                _buildInfoTab(cat),
                _buildFeedingTab(cat),
                _buildHealthTab(cat),
              ],
            ),
          );
        },
      ),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  Widget? _buildFloatingActionButton() {
    if (_tabController.index == 1) { // Makan tab
      return FloatingActionButton(
        onPressed: () => context.push('/cat/${widget.catId}/add-feeding'),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add_alarm, color: Colors.white),
      );
    } else if (_tabController.index == 2) { // Medis tab
      return FloatingActionButton(
        onPressed: () => context.push('/cat/${widget.catId}/add-health'),
        backgroundColor: AppColors.statusWarning,
        child: const Icon(Icons.medical_services, color: Colors.white),
      );
    }
    return null; // Info tab has no FAB
  }

  Widget _buildInfoTab(CatModel cat) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildInfoCard('Nama', cat.name),
        _buildInfoCard('Ras', cat.breed ?? '-'),
        _buildInfoCard('Jenis Kelamin', cat.gender ?? '-'),
        _buildInfoCard(
          'Tanggal Lahir',
          cat.birthDate != null ? cat.birthDate!.split('T').first : '-',
        ),
        if (cat.notes != null && cat.notes!.isNotEmpty)
          _buildInfoCard('Catatan', cat.notes!),
      ],
    );
  }

  Widget _buildInfoCard(String label, String value) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: AppColors.surfaceCream,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppTextStyles.labelSm.copyWith(color: context.onSurfaceVariantColor)),
            const SizedBox(height: 4),
            Text(value, style: AppTextStyles.bodyMd),
          ],
        ),
      ),
    );
  }

  Widget _buildFeedingTab(CatModel cat) {
    final feedingsAsync = ref.watch(feedingLogsProvider(cat.id));

    return feedingsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(child: Text('Error: $err')),
      data: (feedings) {
        if (feedings.isEmpty) {
          return const Center(child: Text('Belum ada jadwal makan.'));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: feedings.length,
          itemBuilder: (context, index) {
            final f = feedings[index];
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
                leading: const Icon(Icons.restaurant, color: AppColors.primary),
                title: Text(timeStr, style: AppTextStyles.labelMd),
                subtitle: Text(f.notes ?? '-'),
                trailing: f.isFed
                    ? const Icon(Icons.check_circle, color: AppColors.statusHealthy)
                    : Icon(Icons.radio_button_unchecked, color: context.onSurfaceVariantColor),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildHealthTab(CatModel cat) {
    final healthAsync = ref.watch(healthRecordsProvider(cat.id));

    return healthAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) => Center(child: Text('Error: $err')),
      data: (records) {
        if (records.isEmpty) {
          return const Center(child: Text('Belum ada rekam medis.'));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: records.length,
          itemBuilder: (context, index) {
            final r = records[index];
            final dateStr = r.recordDate?.split('T').first ?? '-';
            final nextStr = r.nextDueDate?.split('T').first ?? '-';

            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              elevation: 0,
              color: AppColors.surfaceCream,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: AppColors.outlineVariant),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.medical_services, color: AppColors.primary),
                        const SizedBox(width: 8),
                        Text(r.type.label, style: AppTextStyles.titleMd),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text('Tanggal: $dateStr', style: AppTextStyles.bodyMd),
                    Text('Klinik/Dokter: ${r.vetName ?? '-'}', style: AppTextStyles.bodyMd),
                    if (r.nextDueDate != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          'Jadwal Berikutnya: $nextStr',
                          style: AppTextStyles.labelMd.copyWith(color: AppColors.statusWarning),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  _SliverAppBarDelegate(this._tabBar);

  final TabBar _tabBar;

  @override
  double get minExtent => _tabBar.preferredSize.height;
  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Theme.of(context).colorScheme.surface,
      child: _tabBar,
    );
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return false;
  }
}
