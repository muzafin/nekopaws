import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:nekopaws/core/database/bookmark_database.dart';
import 'package:nekopaws/core/theme/app_colors.dart';
import 'package:nekopaws/core/theme/app_text_styles.dart';
import 'package:nekopaws/features/community/data/repositories/stray_report_repository.dart';
import 'package:nekopaws/shared/widgets/neko_button.dart';

// ============================================================
// CommunityScreen — Peta Komunitas Laporan Kucing Liar
// ============================================================

class CommunityScreen extends ConsumerStatefulWidget {
  const CommunityScreen({super.key});

  @override
  ConsumerState<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends ConsumerState<CommunityScreen> {
  final MapController _mapController = MapController();

  // Posisi default: Jakarta (contoh)
  static const LatLng _defaultPosition = LatLng(-6.200000, 106.816666);
  LatLng? _myLocation;

  @override
  void initState() {
    super.initState();
    _getLocation();
  }

  Future<void> _getLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return;
    }

    final pos = await Geolocator.getCurrentPosition();
    if (mounted) {
      setState(() {
        _myLocation = LatLng(pos.latitude, pos.longitude);
      });
      _mapController.move(_myLocation!, 15.0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final reportsAsync = ref.watch(strayReportsStreamProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Peta Komunitas',
          style: AppTextStyles.headlineLgMobile.copyWith(color: context.scaffoldColor),
        ),
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmark_border, color: AppColors.primary),
            tooltip: 'Bookmark Saya',
            onPressed: () => context.push('/community/bookmarks'),
          ),
        ],
      ),
      body: reportsAsync.when(
        data: (reports) {
          final markers = reports.map((report) {
            return Marker(
              point: LatLng(report.latitude, report.longitude),
              width: 50,
              height: 50,
              child: GestureDetector(
                onTap: () => _showReportDetails(context, report),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 6,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.pets,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ),
            );
          }).toList();

          if (_myLocation != null) {
            markers.add(
              Marker(
                point: _myLocation!,
                width: 24,
                height: 24,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                    boxShadow: const [
                      BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2)),
                    ],
                  ),
                ),
              ),
            );
          }

          return Stack(
            children: [
              FlutterMap(
                mapController: _mapController,
                options: const MapOptions(
                  initialCenter: _defaultPosition,
                  initialZoom: 12.0,
                ),
                children: [
                  TileLayer(
                    // Menggunakan tema "Voyager" dari CartoDB (Modern, warna-warni hangat)
                    urlTemplate: 'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}.png',
                    subdomains: const ['a', 'b', 'c', 'd'],
                    userAgentPackageName: 'com.nekopaws.nekopaws',
                  ),
                  MarkerLayer(
                    markers: markers,
                  ),
                ],
              ),
              // Floating Action Buttons (My Location & Lapor)
              Positioned(
                right: 16,
                bottom: 180, // Ditinggikan agar tidak tertutup Feed
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    FloatingActionButton.small(
                      heroTag: 'my_location_btn',
                      onPressed: _getLocation,
                      backgroundColor: Theme.of(context).colorScheme.surface,
                      child: const Icon(Icons.my_location, color: AppColors.primary),
                    ),
                    const SizedBox(height: 16),
                    FloatingActionButton(
                      heroTag: 'lapor_btn',
                      onPressed: () {
                        context.push('/community/report');
                      },
                      backgroundColor: AppColors.primary,
                      child: const Icon(Icons.add_location_alt, color: Colors.white),
                    ),
                  ],
                ),
              ),
              // Feed Laporan (Draggable Bottom Sheet)
              DraggableScrollableSheet(
                initialChildSize: 0.25,
                minChildSize: 0.15,
                maxChildSize: 0.6,
                builder: (context, scrollController) {
                  return Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                      boxShadow: const [
                        BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -2)),
                      ],
                    ),
                    child: ListView(
                      controller: scrollController,
                      padding: EdgeInsets.zero,
                      children: [
                        Center(
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 12),
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                              color: Colors.grey[300],
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                        Center(child: Text('Feed Laporan (${reports.length})', style: AppTextStyles.titleMd)),
                        const SizedBox(height: 8),
                        if (reports.isEmpty)
                          Padding(
                            padding: const EdgeInsets.all(24.0),
                            child: Center(child: Text('Belum ada laporan di sekitarmu.', style: AppTextStyles.bodyMd)),
                          )
                        else
                          ...reports.map((report) => ListTile(
                                leading: const CircleAvatar(
                                  backgroundColor: AppColors.primary,
                                  child: Icon(Icons.pets, color: Colors.white, size: 16),
                                ),
                                title: Text(report.condition, style: AppTextStyles.titleMd),
                                subtitle: Text(
                                  '${_formatDate(report.createdAt)}\n${report.notes}',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.bodyMd,
                                ),
                                isThreeLine: true,
                                trailing: IconButton(
                                  icon: const Icon(Icons.location_on, color: AppColors.primary),
                                  onPressed: () {
                                    _mapController.move(LatLng(report.latitude, report.longitude), 16.0);
                                  },
                                ),
                                onTap: () => _showReportDetails(context, report),
                              )),
                      ],
                    ),
                  );
                },
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
        error: (err, stack) => Center(child: Text('Gagal memuat peta: $err')),
      ),
    );
  }

  void _showReportDetails(BuildContext context, StrayReport report) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            bool isBookmarked = false;

            // Cek status bookmark saat sheet terbuka
            Future<void> checkBookmark() async {
              final result = await BookmarkDatabase.instance.isBookmarked(report.id);
              setModalState(() => isBookmarked = result);
            }

            checkBookmark();

            return Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text('Detail Temuan', style: AppTextStyles.headlineLgMobile),
                      const Spacer(),
                      IconButton(
                        icon: Icon(
                          isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                          color: AppColors.primary,
                        ),
                        onPressed: () async {
                          if (isBookmarked) {
                            await BookmarkDatabase.instance.removeBookmark(report.id);
                          } else {
                            await BookmarkDatabase.instance.addBookmark(
                              BookmarkedReport(
                                id: report.id,
                                condition: report.condition,
                                notes: report.notes,
                                latitude: report.latitude,
                                longitude: report.longitude,
                                createdAt: report.createdAt.toIso8601String(),
                              ),
                            );
                          }
                          await checkBookmark();
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildDetailRow(Icons.health_and_safety, 'Kondisi', report.condition),
                  const SizedBox(height: 8),
                  _buildDetailRow(Icons.notes, 'Catatan', report.notes),
                  const SizedBox(height: 8),
                  _buildDetailRow(Icons.access_time, 'Dilaporkan', _formatDate(report.createdAt)),
                  const SizedBox(height: 24),
                  NekoButton(
                    label: 'Saya Ingin Membantu',
                    onPressed: () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Fitur chat/koordinasi segera hadir!')),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTextStyles.labelMd.copyWith(color: context.onSurfaceVariantColor)),
              const SizedBox(height: 2),
              Text(value, style: AppTextStyles.bodyLg),
            ],
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}
