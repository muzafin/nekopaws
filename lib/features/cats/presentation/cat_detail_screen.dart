import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nekopaws/core/theme/app_colors.dart';
import 'package:nekopaws/core/theme/app_text_styles.dart';

// ============================================================
// CatDetailScreen — Health Log Style Detail Page
// Tahap 1: Data statis (demonstrasi UI & Intent)
// Tabs: Info, Feeding, Health
// ============================================================

// ---- Dummy Data Models ----

class _CatDummy {
  final String id;
  final String name;
  final String breed;
  final String gender;
  final String birthDate;
  final String emoji;
  final String? notes;

  const _CatDummy({
    required this.id,
    required this.name,
    required this.breed,
    required this.gender,
    required this.birthDate,
    required this.emoji,
    this.notes,
  });
}

class _FeedingDummy {
  final String scheduledTime;
  final String? notes;
  final bool isFed;

  const _FeedingDummy({
    required this.scheduledTime,
    this.notes,
    required this.isFed,
  });
}

class _HealthDummy {
  final String typeLabel;
  final String recordDate;
  final String? vetName;
  final String? nextDueDate;

  const _HealthDummy({
    required this.typeLabel,
    required this.recordDate,
    this.vetName,
    this.nextDueDate,
  });
}

// ---- Static dummy data (ID 1=Mochi, 2=Boba, 3=Oreo) ----

const _dummyCats = <String, _CatDummy>{
  '1': _CatDummy(
    id: '1',
    name: 'Mochi',
    breed: 'Persia',
    gender: 'Betina',
    birthDate: '2023-03-15',
    emoji: '🐱',
    notes: 'Suka tidur di sofa dan makan Royal Canin',
  ),
  '2': _CatDummy(
    id: '2',
    name: 'Boba',
    breed: 'Domestik',
    gender: 'Jantan',
    birthDate: '2024-11-01',
    emoji: '🐈',
    notes: 'Aktif dan suka bermain bola',
  ),
  '3': _CatDummy(
    id: '3',
    name: 'Oreo',
    breed: 'Anggora',
    gender: 'Betina',
    birthDate: '2024-01-20',
    emoji: '🐈‍⬛',
    notes: 'Pemalu tapi manja kalau sudah kenal',
  ),
};

const _dummyFeedings = <String, List<_FeedingDummy>>{
  '1': [
    _FeedingDummy(scheduledTime: '07:00', notes: 'Royal Canin Adult', isFed: true),
    _FeedingDummy(scheduledTime: '12:30', notes: 'Makanan basah tuna', isFed: true),
    _FeedingDummy(scheduledTime: '18:00', notes: 'Royal Canin Adult', isFed: false),
  ],
  '2': [
    _FeedingDummy(scheduledTime: '08:00', notes: 'Whiskas Junior', isFed: true),
    _FeedingDummy(scheduledTime: '19:00', notes: 'Whiskas Junior + vitamin', isFed: false),
  ],
  '3': [
    _FeedingDummy(scheduledTime: '07:30', notes: 'Pro Plan Kitten', isFed: true),
    _FeedingDummy(scheduledTime: '13:00', notes: 'Makanan basah ayam', isFed: false),
    _FeedingDummy(scheduledTime: '19:30', notes: 'Pro Plan Kitten', isFed: false),
  ],
};

const _dummyHealthRecords = <String, List<_HealthDummy>>{
  '1': [
    _HealthDummy(
      typeLabel: 'Vaksinasi',
      recordDate: '2025-01-10',
      vetName: 'Klinik Hewan Sehat',
      nextDueDate: '2026-01-10',
    ),
    _HealthDummy(
      typeLabel: 'Obat Cacing',
      recordDate: '2025-04-15',
      vetName: 'drh. Budi Santoso',
      nextDueDate: '2025-07-15',
    ),
  ],
  '2': [
    _HealthDummy(
      typeLabel: 'Pemeriksaan Rutin',
      recordDate: '2025-06-01',
      vetName: 'Klinik PetCare',
    ),
  ],
  '3': [
    _HealthDummy(
      typeLabel: 'Sterilisasi',
      recordDate: '2024-06-20',
      vetName: 'drh. Rina Wijaya',
    ),
    _HealthDummy(
      typeLabel: 'Vaksinasi',
      recordDate: '2025-03-05',
      vetName: 'Klinik Hewan Sehat',
      nextDueDate: '2026-03-05',
    ),
  ],
};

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
    final cat = _dummyCats[widget.catId];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: cat == null
          ? const Center(child: Text('Kucing tidak ditemukan'))
          : NestedScrollView(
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
                          Container(
                            color: AppColors.primaryContainer,
                            child: Center(
                              child: Text(cat.emoji, style: const TextStyle(fontSize: 80)),
                            ),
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
                        unselectedLabelColor: AppColors.onSurfaceVariant,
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

  Widget _buildInfoTab(_CatDummy cat) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildInfoCard('Nama', cat.name),
        _buildInfoCard('Ras', cat.breed),
        _buildInfoCard('Jenis Kelamin', cat.gender),
        _buildInfoCard('Tanggal Lahir', cat.birthDate),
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
            Text(label, style: AppTextStyles.labelSm.copyWith(color: AppColors.onSurfaceVariant)),
            const SizedBox(height: 4),
            Text(value, style: AppTextStyles.bodyMd),
          ],
        ),
      ),
    );
  }

  Widget _buildFeedingTab(_CatDummy cat) {
    final feedings = _dummyFeedings[cat.id] ?? [];

    if (feedings.isEmpty) {
      return const Center(child: Text('Belum ada jadwal makan.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: feedings.length,
      itemBuilder: (context, index) {
        final f = feedings[index];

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
            title: Text(f.scheduledTime, style: AppTextStyles.labelMd),
            subtitle: Text(f.notes ?? '-'),
            trailing: f.isFed
                ? const Icon(Icons.check_circle, color: AppColors.statusHealthy)
                : const Icon(Icons.radio_button_unchecked, color: AppColors.onSurfaceVariant),
          ),
        );
      },
    );
  }

  Widget _buildHealthTab(_CatDummy cat) {
    final records = _dummyHealthRecords[cat.id] ?? [];

    if (records.isEmpty) {
      return const Center(child: Text('Belum ada rekam medis.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: records.length,
      itemBuilder: (context, index) {
        final r = records[index];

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
                    Text(r.typeLabel, style: AppTextStyles.titleMd),
                  ],
                ),
                const SizedBox(height: 12),
                Text('Tanggal: ${r.recordDate}', style: AppTextStyles.bodyMd),
                Text('Klinik/Dokter: ${r.vetName ?? '-'}', style: AppTextStyles.bodyMd),
                if (r.nextDueDate != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'Jadwal Berikutnya: ${r.nextDueDate}',
                      style: AppTextStyles.labelMd.copyWith(color: AppColors.statusWarning),
                    ),
                  ),
              ],
            ),
          ),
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
      color: AppColors.surface,
      child: _tabBar,
    );
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return false;
  }
}
