import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_providers.dart';
import '../theme/app_theme.dart';
import '../models/reminder_model.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<UserProvider, ReminderProvider>(
      builder: (context, user, reminders, _) {
        return Scaffold(
          backgroundColor: AppColors.background,
          // FAB Tambah Pasien/Reminder
          floatingActionButton: FloatingActionButton(
            onPressed: () => _showAddReminderSheet(context),
            backgroundColor: AppColors.primary,
            child: const Icon(Icons.add, color: Colors.white, size: 28),
          ),
          body: CustomScrollView(
            slivers: [
              // Menggabungkan Header dan Card ke dalam satu Stack agar urutannya benar
              SliverToBoxAdapter(
                child: Stack(
                  children: [
                    // Layer Bawah: Header Ungu
                    _HomeHeader(user: user),
                    
                    // Layer Atas: Card Progress Kehamilan
                    // Menggunakan Positioned/Padding agar pas di bawah teks header
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 220, 20, 16), // Sesuaikan angka 140 ini agar posisinya pas
                      child: _PregnancyProgressCard(user: user),
                    ),
                  ],
                ),
              ),

              // ── Stat cards (Vitamins / Hydration / Next Visit) ────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  child: _StatCardsRow(reminders: reminders),
                ),
              ),

              // ── Section: Pengingat Hari Ini ───────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Pengingat Hari Ini', style: AppTextStyles.heading3),
                      TextButton(
                        onPressed: () {
                          // TODO: navigasi ke tab Pengingat langsung
                        },
                        child: Text(
                          'Lihat Semua',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.primary, fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ── List Pengingat Hari Ini (3 item pertama) ─────────────
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, i) {
                    final item = reminders.todayReminders[i];
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                      child: _ReminderCard(
                        reminder: item,
                        onToggle: () => reminders.toggleDone(item.id),
                      ),
                    );
                  },
                  childCount: reminders.todayReminders.length,
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 90)),
            ],
          ),
        );
      },
    );
  }

  void _showAddReminderSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _AddReminderSheet(),
    );
  }
}

// ─── Header Gradient ─────────────────────────────────────────────────────────
class _HomeHeader extends StatelessWidget {
  const _HomeHeader({required this.user});
  final UserProvider user;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 16,
        left: 24, right: 24, bottom: 80,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF7B6CF6), Color(0xFF9980FA)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Selamat Pagi, ${user.name.split(' ').first}! 👋',
                  style: const TextStyle(
                    fontFamily: 'Inter', fontSize: 14, fontWeight: FontWeight.w500,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Kehamilan Sudah\nMinggu ke ${user.weekPregnancy}',
                  style: const TextStyle(
                    fontFamily: 'Inter', fontSize: 24, fontWeight: FontWeight.w700,
                    color: Colors.white, height: 1.2,
                  ),
                ),
              ],
            ),
          ),
          // Avatar lingkaran dengan inisial
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.25),
            ),
            child: Center(
              child: Text(
                user.initials,
                style: const TextStyle(
                  fontFamily: 'Inter', fontSize: 20, fontWeight: FontWeight.w700,
                  color: Color(0xFF7B6CF6),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Pregnancy Progress Card ─────────────────────────────────────────────────
class _PregnancyProgressCard extends StatelessWidget {
  const _PregnancyProgressCard({required this.user});
  final UserProvider user;

  @override
  Widget build(BuildContext context) {
    final progress = user.weekPregnancy / 40.0;
    return Transform.translate(
      offset: const Offset(0, -44),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: cardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Umur Kehamilan',
              style: AppTextStyles.caption.copyWith(color: AppColors.textMuted)),
            const SizedBox(height: 4),
            Text('Minggu ${user.weekPregnancy}/40',
              style: AppTextStyles.heading2),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Trimester 2', style: AppTextStyles.caption),
                Text(
                  '${(progress * 100).round()}%',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.primary, fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            // Progress bar dengan gradient
            ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 10,
                backgroundColor: const Color(0xFFE5E5F2),
                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${user.daysLeft} Hari Tersisa',
              style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Stat Cards Row (3 kartu kecil) ─────────────────────────────────────────
class _StatCardsRow extends StatelessWidget {
  const _StatCardsRow({required this.reminders});
  final ReminderProvider reminders;

  @override
  Widget build(BuildContext context) {
    final doneVitamins = reminders.reminders
        .where((r) => r.category == ReminderCategory.vitamin && r.status == ReminderStatus.done)
        .length;
    final totalVitamins = reminders.reminders
        .where((r) => r.category == ReminderCategory.vitamin).length;

    return Transform.translate(
      offset: const Offset(0, -28),
      child: Row(
        children: [
          Expanded(
            child: _StatCard(
              icon: Icons.medication_rounded,
              iconColor: const Color(0xFF52C97A),
              value: '$doneVitamins/${totalVitamins == 0 ? 3 : totalVitamins}',
              label: 'Vitamins',
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _StatCard(
              icon: Icons.water_drop_rounded,
              iconColor: const Color(0xFF6ECFB3),
              value: '6/8',
              label: 'Hydration',
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _StatCard(
              icon: Icons.calendar_today_rounded,
              iconColor: AppColors.primary,
              value: '3 hari',
              label: 'Next Visit',
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: cardShadow,
      ),
      child: Column(
        children: [
          Icon(icon, color: iconColor, size: 28),
          const SizedBox(height: 6),
          Text(value,
            style: AppTextStyles.heading3.copyWith(
              color: iconColor, fontSize: 15,
            )),
          const SizedBox(height: 2),
          Text(label,
            style: AppTextStyles.label.copyWith(fontSize: 11),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// ─── Reminder Card ──────────────────────────────────────────────────────────
class _ReminderCard extends StatelessWidget {
  const _ReminderCard({required this.reminder, required this.onToggle});
  final ReminderModel reminder;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final isDone = reminder.status == ReminderStatus.done;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: cardShadow,
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Container(
          width: 40, height: 40,
          decoration: BoxDecoration(
            color: reminder.accentColor.withOpacity(0.15),
            shape: BoxShape.circle,
          ),
          child: Icon(reminder.icon, color: reminder.accentColor, size: 20),
        ),
        title: Text(reminder.title, style: AppTextStyles.cardTitle),
        subtitle: Text(reminder.time, style: AppTextStyles.cardSubtitle),
        trailing: isDone
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.doneBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Selesai ✓',
                style: AppTextStyles.label.copyWith(
                  color: AppColors.done, fontWeight: FontWeight.w600,
                ),
              ),
            )
          : GestureDetector(
              onTap: onToggle,
              child: Container(
                width: 28, height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFDDDDEE), width: 2),
                ),
              ),
            ),
      ),
    );
  }
}

// ─── Bottom Sheet: Tambah Reminder ───────────────────────────────────────────
class _AddReminderSheet extends StatefulWidget {
  const _AddReminderSheet();

  @override
  State<_AddReminderSheet> createState() => _AddReminderSheetState();
}

class _AddReminderSheetState extends State<_AddReminderSheet> {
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
          _buildTextField('Waktu (cth: 08:00 AM)', _timeCtrl, Icons.schedule_rounded),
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
        time: _timeCtrl.text.trim().isEmpty ? 'Tidak diatur' : _timeCtrl.text.trim(),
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
