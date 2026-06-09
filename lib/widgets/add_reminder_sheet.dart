import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_providers.dart';
import '../theme/app_theme.dart';
import '../models/reminder_model.dart';
import 'package:intl/intl.dart';

class AddReminderSheet extends StatefulWidget {
  const AddReminderSheet({super.key});

  @override
  State<AddReminderSheet> createState() => _AddReminderSheetState();
}

class _AddReminderSheetState extends State<AddReminderSheet> {
  final _titleCtrl = TextEditingController();
  final _timeCtrl = TextEditingController();
  ReminderCategory _category = ReminderCategory.vitamin;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        top: 20, left: 24, right: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE0E0F0),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text('Tambah Pengingat', style: AppTextStyles.heading3),
          const SizedBox(height: 16),
          _buildTextField('Nama Pengingat', _titleCtrl, Icons.note_alt_rounded),
          const SizedBox(height: 12),
          
          // Field Waktu (menggunakan TimePicker)
          TextField(
            controller: _timeCtrl,
            readOnly: true,
            onTap: () async {
              final TimeOfDay? picked = await showTimePicker(
                context: context,
                initialTime: TimeOfDay.now(),
              );
              if (picked != null) {
                // Konversi 24-jam format
                final String formattedTime = 
                    "${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}";
                setState(() {
                  _timeCtrl.text = formattedTime;
                });
              }
            },
            decoration: InputDecoration(
              hintText: 'Waktu (Pilih Jam)',
              hintStyle: AppTextStyles.caption,
              prefixIcon: const Icon(Icons.schedule_rounded, color: AppColors.textSecondary, size: 20),
              filled: true,
              fillColor: AppColors.background,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
          ),

          const SizedBox(height: 16),
          // Kategori chips
          Text('Kategori', style: AppTextStyles.bodyMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: ReminderCategory.values.map((cat) {
              final selected = cat == _category;
              return ChoiceChip(
                label: Text(cat.name.toUpperCase()),
                selected: selected,
                onSelected: (_) => setState(() => _category = cat),
                selectedColor: AppColors.primarySoft,
                labelStyle: TextStyle(
                  color: selected ? AppColors.primary : AppColors.textSecondary,
                  fontSize: 11, fontWeight: FontWeight.w600,
                ),
                backgroundColor: const Color(0xFFF4F4FA),
                side: BorderSide.none,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text('Simpan Pengingat',
                style: TextStyle(
                  fontFamily: 'Inter', fontSize: 15, fontWeight: FontWeight.w600,
                )),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(String hint, TextEditingController ctrl, IconData icon) {
    return TextField(
      controller: ctrl,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: AppTextStyles.caption,
        prefixIcon: Icon(icon, color: AppColors.textSecondary, size: 20),
        filled: true,
        fillColor: AppColors.background,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }

  void _submit() {
    if (_titleCtrl.text.trim().isEmpty) return;
    context.read<ReminderProvider>().addReminder(
      ReminderModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: _titleCtrl.text.trim(),
        time: _timeCtrl.text.trim().isEmpty ? '08:00' : _timeCtrl.text.trim(),
        category: _category,
      ),
    );
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _timeCtrl.dispose();
    super.dispose();
  }
}
