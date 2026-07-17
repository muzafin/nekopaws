import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nekopaws/core/theme/app_colors.dart';
import 'package:nekopaws/core/theme/app_text_styles.dart';

// ============================================================
// AdoptionScreen — Daftar kucing yang bisa diadopsi
// Data lokal (simulasi); siap diganti API jika tersedia
// ============================================================

class AdoptionCat {
  final String id;
  final String name;
  final String breed;
  final String age;
  final String gender;
  final String description;
  final Color color;
  final String emoji;
  final List<String> traits;
  final bool isVaccinated;
  final bool isNeutered;

  const AdoptionCat({
    required this.id,
    required this.name,
    required this.breed,
    required this.age,
    required this.gender,
    required this.description,
    required this.color,
    required this.emoji,
    required this.traits,
    required this.isVaccinated,
    required this.isNeutered,
  });
}

final _adoptionCats = [
  const AdoptionCat(
    id: '1',
    name: 'Mochi',
    breed: 'Domestic Shorthair',
    age: '8 Bulan',
    gender: 'Betina',
    description: 'Mochi adalah kucing muda yang sangat aktif dan penyayang. Ia suka bermain dengan bola dan tidur di pangkuan. Cocok untuk keluarga dengan anak-anak.',
    color: Color(0xFFFF8C69),
    emoji: '🧡',
    traits: ['Penyayang', 'Aktif', 'Suka Bermain'],
    isVaccinated: true,
    isNeutered: false,
  ),
  const AdoptionCat(
    id: '2',
    name: 'Biscuit',
    breed: 'Maine Coon Mix',
    age: '2 Tahun',
    gender: 'Jantan',
    description: 'Biscuit adalah kucing besar berbulu lebat dengan kepribadian yang tenang dan karismatik. Ia sangat sabar dan cocok untuk apartemen.',
    color: Color(0xFF8D6E63),
    emoji: '🤎',
    traits: ['Tenang', 'Lembut', 'Cocok di Apartemen'],
    isVaccinated: true,
    isNeutered: true,
  ),
  const AdoptionCat(
    id: '3',
    name: 'Kopi',
    breed: 'Kampung Mix',
    age: '1 Tahun',
    gender: 'Betina',
    description: 'Kopi diselamatkan dari jalanan dan sekarang sudah pulih sepenuhnya. Ia pemalu di awal tapi akan sangat setia jika sudah percaya.',
    color: Color(0xFF4E342E),
    emoji: '☕',
    traits: ['Setia', 'Pemalu', 'Butuh Kesabaran'],
    isVaccinated: true,
    isNeutered: true,
  ),
  const AdoptionCat(
    id: '4',
    name: 'Salju',
    breed: 'Anggora Mix',
    age: '3 Tahun',
    gender: 'Jantan',
    description: 'Salju adalah kucing putih bersih dengan mata biru yang memukau. Ia sangat elegan, suka dimanja, dan mudah beradaptasi.',
    color: Color(0xFF90CAF9),
    emoji: '❄️',
    traits: ['Elegan', 'Suka Dimanja', 'Mudah Adaptasi'],
    isVaccinated: true,
    isNeutered: true,
  ),
  const AdoptionCat(
    id: '5',
    name: 'Taro',
    breed: 'Scottish Fold Mix',
    age: '6 Bulan',
    gender: 'Jantan',
    description: 'Taro adalah anak kucing dengan telinga melipat yang menggemaskan. Ia sangat ingin tahu dan suka mengikuti pemiliknya ke mana pun.',
    color: Color(0xFFCE93D8),
    emoji: '💜',
    traits: ['Ingin Tahu', 'Setia Kawan', 'Menggemaskan'],
    isVaccinated: false,
    isNeutered: false,
  ),
  const AdoptionCat(
    id: '6',
    name: 'Jahe',
    breed: 'Domestic Longhair',
    age: '4 Tahun',
    gender: 'Betina',
    description: 'Jahe adalah kucing dewasa berpengalaman yang sudah terlatih dan mandiri. Sangat ideal untuk pemilik pertama kali yang sibuk.',
    color: Color(0xFFFFCC02),
    emoji: '🌟',
    traits: ['Mandiri', 'Terlatih', 'Ideal Pemula'],
    isVaccinated: true,
    isNeutered: true,
  ),
];

class AdoptionScreen extends ConsumerStatefulWidget {
  const AdoptionScreen({super.key});

  @override
  ConsumerState<AdoptionScreen> createState() => _AdoptionScreenState();
}

class _AdoptionScreenState extends ConsumerState<AdoptionScreen> {
  String _searchQuery = '';
  String _filterGender = 'Semua';

  List<AdoptionCat> get _filteredCats {
    return _adoptionCats.where((cat) {
      final matchSearch = cat.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          cat.breed.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchGender = _filterGender == 'Semua' || cat.gender == _filterGender;
      return matchSearch && matchGender;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverAppBar(
            expandedHeight: 160,
            floating: false,
            pinned: true,
            backgroundColor: Theme.of(context).colorScheme.surface,
            elevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                'Adopsi Kucing',
                style: AppTextStyles.headlineLgMobile.copyWith(
                  color: context.scaffoldColor,
                  fontSize: 20,
                ),
              ),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.primaryFixed, AppColors.surface],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: const Center(
                  child: Text('🐱 🐾 🐱 🐾 🐱', style: TextStyle(fontSize: 32)),
                ),
              ),
            ),
          ),
        ],
        body: Column(
          children: [
            // Search & Filter Bar
            Container(
              color: Theme.of(context).colorScheme.surface,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Column(
                children: [
                  // Search Field
                  Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TextField(
                      onChanged: (v) => setState(() => _searchQuery = v),
                      decoration: InputDecoration(
                        hintText: 'Cari nama atau ras kucing...',
                        hintStyle: AppTextStyles.bodyMd.copyWith(color: context.onSurfaceVariantColor),
                        prefixIcon: Icon(Icons.search, color: context.onSurfaceVariantColor),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Gender Filter Chips
                  Row(
                    children: ['Semua', 'Jantan', 'Betina'].map((g) {
                      final isSelected = _filterGender == g;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(g),
                          selected: isSelected,
                          onSelected: (_) => setState(() => _filterGender = g),
                          backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
                          selectedColor: AppColors.primary.withValues(alpha: 0.15),
                          checkmarkColor: AppColors.primary,
                          labelStyle: TextStyle(
                            color: isSelected ? AppColors.primary : context.onSurfaceVariantColor,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                          side: BorderSide(
                            color: isSelected ? AppColors.primary : Colors.transparent,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            // Cat Grid
            Expanded(
              child: _filteredCats.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('😿', style: TextStyle(fontSize: 56)),
                          const SizedBox(height: 16),
                          Text('Tidak ada kucing ditemukan', style: AppTextStyles.titleMd),
                        ],
                      ),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.75,
                      ),
                      itemCount: _filteredCats.length,
                      itemBuilder: (context, index) {
                        return _CatCard(
                          cat: _filteredCats[index],
                          onTap: () => _showAdoptionDetail(context, _filteredCats[index]),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAdoptionDetail(BuildContext context, AdoptionCat cat) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _AdoptionDetailSheet(cat: cat),
    );
  }
}

class _CatCard extends StatelessWidget {
  final AdoptionCat cat;
  final VoidCallback onTap;

  const _CatCard({required this.cat, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.outlineVariant),
          boxShadow: const [
            BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Avatar Area
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: cat.color.withValues(alpha: 0.15),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(cat.emoji, style: const TextStyle(fontSize: 56)),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: cat.color.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        cat.gender,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: cat.color.withValues(alpha: 2),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Info Area
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(cat.name, style: AppTextStyles.titleMd.copyWith(fontSize: 15)),
                  Text(
                    cat.breed,
                    style: AppTextStyles.bodyMd.copyWith(
                      fontSize: 11,
                      color: context.onSurfaceVariantColor,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.access_time, size: 12, color: context.onSurfaceVariantColor),
                      const SizedBox(width: 4),
                      Text(cat.age, style: AppTextStyles.labelSm),
                      const Spacer(),
                      if (cat.isVaccinated)
                        const Icon(Icons.verified, size: 14, color: AppColors.statusHealthy),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdoptionDetailSheet extends StatelessWidget {
  final AdoptionCat cat;

  const _AdoptionDetailSheet({required this.cat});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: ListView(
            controller: scrollController,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            children: [
              const SizedBox(height: 12),
              Center(
                child: Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.outlineVariant,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // Hero Avatar
              Center(
                child: Container(
                  width: 120, height: 120,
                  decoration: BoxDecoration(
                    color: cat.color.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                    border: Border.all(color: cat.color.withValues(alpha: 0.4), width: 3),
                  ),
                  child: Center(
                    child: Text(cat.emoji, style: const TextStyle(fontSize: 64)),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Name & Breed
              Center(child: Text(cat.name, style: AppTextStyles.headlineLgMobile)),
              Center(
                child: Text(
                  '${cat.breed} · ${cat.age} · ${cat.gender}',
                  style: AppTextStyles.bodyMd.copyWith(color: context.onSurfaceVariantColor),
                ),
              ),
              const SizedBox(height: 20),
              // Badges
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _badge(
                    icon: Icons.vaccines,
                    label: cat.isVaccinated ? 'Sudah Vaksin' : 'Belum Vaksin',
                    color: cat.isVaccinated ? AppColors.statusHealthy : AppColors.statusWarning,
                  ),
                  const SizedBox(width: 10),
                  _badge(
                    icon: Icons.medical_services,
                    label: cat.isNeutered ? 'Sudah Steril' : 'Belum Steril',
                    color: cat.isNeutered ? AppColors.statusHealthy : Colors.grey,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              // Personality Traits
              Text('Kepribadian', style: AppTextStyles.titleMd),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: cat.traits.map((t) => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primaryFixed,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(t, style: AppTextStyles.labelMd.copyWith(color: AppColors.primary)),
                )).toList(),
              ),
              const SizedBox(height: 24),
              // Description
              Text('Tentang ${cat.name}', style: AppTextStyles.titleMd),
              const SizedBox(height: 8),
              Text(cat.description, style: AppTextStyles.bodyMd.copyWith(height: 1.6)),
              const SizedBox(height: 32),
              // Adopt Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Permintaan adopsi ${cat.name} terkirim! Tim kami akan menghubungimu.'),
                        backgroundColor: AppColors.statusHealthy,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  icon: const Icon(Icons.favorite, color: Colors.white),
                  label: Text(
                    'Adopsi ${cat.name} Sekarang',
                    style: AppTextStyles.buttonPrimary.copyWith(color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Foster ditambahkan ke daftar minatmu!'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  icon: const Icon(Icons.home, color: AppColors.primary),
                  label: Text('Foster Sementara', style: AppTextStyles.buttonPrimary.copyWith(color: AppColors.primary)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.primary),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        );
      },
    );
  }

  Widget _badge({required IconData icon, required String label, required Color color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
        ],
      ),
    );
  }
}
