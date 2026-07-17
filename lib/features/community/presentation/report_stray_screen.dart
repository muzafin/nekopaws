import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:geolocator/geolocator.dart';
import 'package:nekopaws/core/services/notification_service.dart';
import 'package:nekopaws/core/services/providers.dart';
import 'package:nekopaws/core/theme/app_colors.dart';
import 'package:nekopaws/core/theme/app_text_styles.dart';
import 'package:nekopaws/features/community/data/repositories/stray_report_repository.dart';
import 'package:nekopaws/shared/widgets/neko_button.dart';
import 'package:nekopaws/shared/widgets/neko_text_field.dart';

class ReportStrayScreen extends ConsumerStatefulWidget {
  const ReportStrayScreen({super.key});

  @override
  ConsumerState<ReportStrayScreen> createState() => _ReportStrayScreenState();
}

class _ReportStrayScreenState extends ConsumerState<ReportStrayScreen> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  
  String _selectedCondition = 'Sehat';
  final List<String> _conditions = ['Sehat', 'Sakit', 'Terluka', 'Butuh Induk'];
  bool _isLoading = false;
  File? _imageFile;
  final ImagePicker _picker = ImagePicker();

  // State GPS
  Position? _currentPosition;
  String _gpsStatus = 'Mendeteksi lokasi GPS...';
  bool _isGpsLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchGPS(); // Mulai baca GPS segera saat layar terbuka
  }

  Future<void> _fetchGPS() async {
    setState(() {
      _isGpsLoading = true;
      _gpsStatus = 'Mendeteksi lokasi GPS...';
      _currentPosition = null;
    });

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _gpsStatus = '⚠️ Layanan GPS tidak aktif. Aktifkan GPS di Pengaturan HP.';
          _isGpsLoading = false;
        });
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever ||
          permission == LocationPermission.denied) {
        setState(() {
          _gpsStatus = '⚠️ Izin lokasi ditolak. Aktifkan di Pengaturan Aplikasi.';
          _isGpsLoading = false;
        });
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );

      if (mounted) {
        setState(() {
          _currentPosition = pos;
          _gpsStatus =
              '✅ Lokasi terkunci: ${pos.latitude.toStringAsFixed(5)}, ${pos.longitude.toStringAsFixed(5)}';
          _isGpsLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _gpsStatus = '⚠️ Gagal membaca GPS. Ketuk untuk coba lagi.';
          _isGpsLoading = false;
        });
      }
    }
  }

  Future<void> _takePicture() async {
    final XFile? photo = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 800,
      imageQuality: 80,
    );
    if (photo != null && mounted) {
      setState(() {
        _imageFile = File(photo.path);
      });
    }
  }

  void _submitReport() async {
    if (_formKey.currentState?.validate() ?? false) {
      // Blokir jika GPS belum terkunci
      if (_currentPosition == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('⚠️ Tunggu hingga lokasi GPS terkunci terlebih dahulu!')),
        );
        return;
      }

      setState(() => _isLoading = true);

      final userId = ref.read(currentUserIdProvider);
      if (userId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Anda harus login terlebih dahulu.')),
        );
        setState(() => _isLoading = false);
        return;
      }

      try {
        final repo = ref.read(strayReportRepositoryProvider);

        await repo.addReport(
          reporterId: userId,
          latitude: _currentPosition!.latitude,
          longitude: _currentPosition!.longitude,
          condition: _selectedCondition,
          notes: _notesController.text,
        );

        // Kirim notifikasi lokal setelah laporan berhasil
        await NotificationService.instance.showNotification(
          id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
          title: '🐱 Laporan Berhasil Dikirim!',
          body: 'Terima kasih! Laporan kucing $_selectedCondition di lokasimu sudah dicatat oleh komunitas NekoPaws.',
        );

        if (mounted) {
          context.pop();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Laporan berhasil ditambahkan!')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal: $e')),
          );
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }


  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Lapor Kucing Liar', style: AppTextStyles.headlineLgMobile.copyWith(color: context.scaffoldColor)),
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.primary),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Area Foto
              GestureDetector(
                onTap: _takePicture,
                child: Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.primary.withValues(alpha: 255 * 0.3)),
                    image: _imageFile != null
                        ? DecorationImage(
                            image: FileImage(_imageFile!),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: _imageFile == null
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.camera_alt, size: 48, color: AppColors.primary.withValues(alpha: 255 * 0.5)),
                            const SizedBox(height: 8),
                            Text('Ketuk untuk Ambil Foto', style: AppTextStyles.bodyMd.copyWith(color: context.onSurfaceVariantColor)),
                          ],
                        )
                      : Align(
                          alignment: Alignment.bottomRight,
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: CircleAvatar(
                              backgroundColor: AppColors.surface.withValues(alpha: 255 * 0.8),
                              child: const Icon(Icons.edit, color: AppColors.primary),
                            ),
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 24),

              Text('Kondisi Kucing', style: AppTextStyles.titleMd),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: _conditions.map((condition) {
                  final isSelected = _selectedCondition == condition;
                  return ChoiceChip(
                    label: Text(condition),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) setState(() => _selectedCondition = condition);
                    },
                    selectedColor: AppColors.primary.withValues(alpha: 255 * 0.2),
                    labelStyle: TextStyle(
                      color: isSelected ? AppColors.primary : context.onSurfaceVariantColor,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              Text('Catatan Tambahan', style: AppTextStyles.titleMd),
              const SizedBox(height: 8),
              NekoTextField(
                controller: _notesController,
                label: 'Misal: Kucing warna oren, pincang kaki kiri depan...',
                maxLines: 4,
                validator: (val) => val == null || val.isEmpty ? 'Harap isi catatan' : null,
              ),
              const SizedBox(height: 24),

              // Status GPS
              GestureDetector(
                onTap: _isGpsLoading ? null : _fetchGPS,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: _currentPosition != null
                        ? Colors.green.withValues(alpha: 0.1)
                        : Colors.orange.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _currentPosition != null ? Colors.green : Colors.orange,
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      if (_isGpsLoading)
                        const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.primary,
                          ),
                        )
                      else
                        Icon(
                          _currentPosition != null
                              ? Icons.location_on
                              : Icons.location_off,
                          color: _currentPosition != null ? Colors.green : Colors.orange,
                          size: 20,
                        ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _gpsStatus,
                          style: AppTextStyles.bodyMd.copyWith(
                            color: _currentPosition != null
                                ? Colors.green.shade800
                                : Colors.orange.shade800,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      if (!_isGpsLoading && _currentPosition == null)
                        const Icon(Icons.refresh, size: 18, color: Colors.orange),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              NekoButton(
                label: _isGpsLoading ? 'Menunggu GPS...' : 'Kirim Laporan',
                isLoading: _isLoading,
                onPressed: _isGpsLoading ? null : _submitReport,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

