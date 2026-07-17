import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nekopaws/core/theme/app_colors.dart';
import 'package:nekopaws/core/theme/app_text_styles.dart';
import 'package:nekopaws/shared/widgets/neko_button.dart';
import 'package:nekopaws/shared/widgets/neko_text_field.dart';

// ============================================================
// AddHealthRecordScreen — Form to add a health record
// Tahap 1: UI & Intent tanpa database/notifikasi
// ============================================================

// Enum HealthRecordType inline (tanpa DB dependency)
enum HealthRecordType {
  vaksin('Vaksinasi'),
  obatCacing('Obat Cacing'),
  sterilisasi('Sterilisasi'),
  pemeriksaan('Pemeriksaan Rutin'),
  lainnya('Lainnya');

  final String label;
  const HealthRecordType(this.label);
}

class AddHealthRecordScreen extends ConsumerStatefulWidget {
  final String catId;

  const AddHealthRecordScreen({super.key, required this.catId});

  @override
  ConsumerState<AddHealthRecordScreen> createState() => _AddHealthRecordScreenState();
}

class _AddHealthRecordScreenState extends ConsumerState<AddHealthRecordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _vetController = TextEditingController();
  final _notesController = TextEditingController();
  
  HealthRecordType _selectedType = HealthRecordType.vaksin;
  DateTime? _recordDate = DateTime.now();
  DateTime? _nextDueDate;
  bool _isLoading = false;

  @override
  void dispose() {
    _vetController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isRecordDate}) async {
    final initialDate = isRecordDate
        ? (_recordDate ?? DateTime.now())
        : (_nextDueDate ?? DateTime.now().add(const Duration(days: 30)));

    final date = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2000),
      lastDate: isRecordDate ? DateTime.now() : DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: AppColors.surface,
              onSurface: AppColors.onSurface,
            ),
          ),
          child: child!,
        );
      },
    );

    if (date != null) {
      setState(() {
        if (isRecordDate) {
          _recordDate = date;
        } else {
          _nextDueDate = date;
        }
      });
    }
  }

  void _onSave() async {
    if (_recordDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tanggal rekam medis harus diisi')),
      );
      return;
    }

    if (_formKey.currentState?.validate() ?? false) {
      setState(() => _isLoading = true);

      // Simulasi loading sebentar
      await Future.delayed(const Duration(milliseconds: 800));

      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Rekam medis berhasil disimpan!'),
            backgroundColor: AppColors.statusHealthy,
            behavior: SnackBarBehavior.floating,
          ),
        );
        context.pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Rekam Medis'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Tipe', style: AppTextStyles.labelMd),
              const SizedBox(height: 8),
              DropdownButtonFormField<HealthRecordType>(
                initialValue: _selectedType,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: AppColors.surfaceCream,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppColors.outlineVariant),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppColors.outlineVariant),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppColors.primary, width: 2),
                  ),
                ),
                items: HealthRecordType.values.map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Text(type.label, style: AppTextStyles.bodyMd),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedType = val);
                },
              ),
              const SizedBox(height: 16),

              Text('Tanggal', style: AppTextStyles.labelMd),
              const SizedBox(height: 8),
              _buildDateSelector(
                date: _recordDate,
                hint: 'Pilih Tanggal',
                onTap: () => _pickDate(isRecordDate: true),
              ),
              const SizedBox(height: 16),

              NekoTextField(
                controller: _vetController,
                label: 'Nama Klinik / Dokter',
                hint: 'Misal: Klinik Hewan Sehat',
              ),
              const SizedBox(height: 16),

              Text('Jadwal Berikutnya (Opsional)', style: AppTextStyles.labelMd),
              const SizedBox(height: 8),
              _buildDateSelector(
                date: _nextDueDate,
                hint: 'Pilih Tanggal Berikutnya',
                onTap: () => _pickDate(isRecordDate: false),
                isOptional: true,
              ),
              const SizedBox(height: 16),

              NekoTextField(
                controller: _notesController,
                label: 'Catatan',
                hint: 'Misal: Obat cacing drontal',
                maxLines: 3,
              ),
              const SizedBox(height: 48),

              NekoButton(
                label: 'Simpan Rekam Medis',
                isLoading: _isLoading,
                onPressed: _onSave,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDateSelector({
    required DateTime? date,
    required String hint,
    required VoidCallback onTap,
    bool isOptional = false,
  }) {
    return InkWell(
      onTap: onTap,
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
              date == null ? hint : '${date.day}/${date.month}/${date.year}',
              style: AppTextStyles.bodyMd.copyWith(
                color: date == null ? AppColors.onSurfaceVariant : AppColors.onSurface,
              ),
            ),
            if (isOptional && date != null)
              GestureDetector(
                onTap: () => setState(() => _nextDueDate = null),
                child: const Icon(Icons.close, color: AppColors.onSurfaceVariant),
              )
            else
              const Icon(Icons.calendar_today, color: AppColors.primary),
          ],
        ),
      ),
    );
  }
}
