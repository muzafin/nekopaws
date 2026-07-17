import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nekopaws/core/services/notification_service.dart';
import 'package:nekopaws/core/services/providers.dart';
import 'package:nekopaws/core/theme/app_colors.dart';
import 'package:nekopaws/core/theme/app_text_styles.dart';
import 'package:nekopaws/shared/widgets/neko_button.dart';
import 'package:nekopaws/shared/widgets/neko_text_field.dart';

// ============================================================
// AddFeedingScreen — Form to add a feeding schedule
// ============================================================

class AddFeedingScreen extends ConsumerStatefulWidget {
  final String catId;

  const AddFeedingScreen({super.key, required this.catId});

  @override
  ConsumerState<AddFeedingScreen> createState() => _AddFeedingScreenState();
}

class _AddFeedingScreenState extends ConsumerState<AddFeedingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  
  TimeOfDay? _selectedTime;
  bool _isLoading = false;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: AppColors.surface,
              onSurface: context.onSurfaceColor,
            ),
          ),
          child: child!,
        );
      },
    );
    if (time != null) {
      setState(() {
        _selectedTime = time;
      });
    }
  }

  void _onSave() async {
    if (_selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih waktu makan terlebih dahulu')),
      );
      return;
    }

    if (_formKey.currentState?.validate() ?? false) {
      setState(() => _isLoading = true);

      final repo = ref.read(feedingLogRepositoryProvider);

      try {
        // Buat jadwal untuk HARI INI dengan jam yang dipilih
        final now = DateTime.now();
        var scheduledDateTime = DateTime(
          now.year,
          now.month,
          now.day,
          _selectedTime!.hour,
          _selectedTime!.minute,
        );

        // Jika waktu sudah lewat untuk hari ini, jadwalkan untuk besok
        if (scheduledDateTime.isBefore(now)) {
          scheduledDateTime = scheduledDateTime.add(const Duration(days: 1));
        }

        final log = await repo.addFeedingLog(
          catId: widget.catId,
          scheduledTime: scheduledDateTime,
          notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
        );

        // Jadwalkan notifikasi lokal
        await NotificationService.instance.scheduleNotification(
          id: log.id.hashCode, // Gunakan hashcode ID sebagai identifier notifikasi
          title: 'Waktunya Makan!',
          body: 'Jangan lupa beri makan kucingmu sekarang.',
          scheduledDate: scheduledDateTime,
        );

        // Refresh provider
        ref.invalidate(feedingLogsProvider(widget.catId));
        ref.invalidate(pendingFeedingsProvider);

        if (mounted) {
          context.pop();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal menyimpan: $e')),
          );
        }
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Jadwal Makan'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Waktu Makan', style: AppTextStyles.labelMd),
              const SizedBox(height: 8),
              InkWell(
                onTap: _pickTime,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCream,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.outlineVariant),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _selectedTime == null
                            ? 'Pilih Jam'
                            : '${_selectedTime!.hour.toString().padLeft(2, '0')}:${_selectedTime!.minute.toString().padLeft(2, '0')}',
                        style: AppTextStyles.bodyMd.copyWith(
                          color: _selectedTime == null
                              ? context.onSurfaceVariantColor
                              : context.onSurfaceColor,
                        ),
                      ),
                      const Icon(Icons.access_time, color: AppColors.primary),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              NekoTextField(
                controller: _notesController,
                label: 'Catatan (Opsional)',
                hint: 'Misal: Makanan kering + vitamin',
                maxLines: 3,
              ),
              const SizedBox(height: 48),

              NekoButton(
                label: 'Simpan Jadwal',
                isLoading: _isLoading,
                onPressed: _onSave,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
