import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_providers.dart';
import '../theme/app_theme.dart';
import '../models/reminder_model.dart';
import 'package:intl/intl.dart';
import '../services/notification_service.dart';

class ReminderTab extends StatelessWidget {
  const ReminderTab({super.key});

  static const _filters = ['All', 'Vitamins', 'Medical', 'Hydration', 'Nutrition'];

  @override
  Widget build(BuildContext context) {
    return Consumer<ReminderProvider>(
      builder: (context, provider, _) {
        return Scaffold(
          backgroundColor: AppColors.background,
          body: Column(
            children: [
              // ── Header gradient (sesuai Figma: #6ecfb3 → #7b6cf6) ────
              _ReminderHeader(context: context),

              // ── Filter Chips ─────────────────────────────────────────
              _FilterRow(
                filters: _filters,
                selected: provider.selectedFilter,
                onSelect: provider.setFilter,
              ),

              // ── Tanggal Hari Ini ─────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 14, 24, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Hari ini, ${DateFormat('d MMMM yyyy', 'id_ID').format(DateTime.now())}',
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontWeight: FontWeight.w600, fontSize: 14,
                    ),
                  ),
                ),
              ),

              // ── List Pengingat ────────────────────────────────────────
              Expanded(
                child: provider.isLoading
                  ? const Center(child: CircularProgressIndicator(
                      color: AppColors.primary))
                  : provider.reminders.isEmpty
                    ? _EmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                        itemCount: provider.reminders.length,
                        itemBuilder: (ctx, i) {
                          final r = provider.reminders[i];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Dismissible(
                              key: Key(r.id),
                              direction: DismissDirection.endToStart,
                              background: Container(
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 20),
                                decoration: BoxDecoration(
                                  color: Colors.red.shade400,
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: const Icon(Icons.delete_outline, color: Colors.white, size: 28),
                              ),
                              onDismissed: (_) {
                                provider.deleteReminder(r.id);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: const Text('Pengingat dihapus'),
                                    backgroundColor: AppColors.primary,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              },
                              child: _ReminderDetailCard(
                                reminder: r,
                                onToggle: () => provider.toggleDone(r.id),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),

          // FAB: Tambah Pengingat
          floatingActionButton: FloatingActionButton(
            heroTag: 'reminder_fab',
            onPressed: () => _showAddDialog(context),
            backgroundColor: AppColors.primary,
            child: const Icon(Icons.add, color: Colors.white),
          ),
        );
      },
    );
  }

  void _showAddDialog(BuildContext context) {
    final titleController = TextEditingController();
    final timeController = TextEditingController(text: '08:00');
    ReminderCategory selectedCategory = ReminderCategory.vitamin;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Tambah Pengingat Baru'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Judul (cth: Minum Obat)'),
                ),
                TextField(
                  controller: timeController,
                  decoration: const InputDecoration(labelText: 'Waktu (cth: 08:00)'),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<ReminderCategory>(
                  value: selectedCategory,
                  items: ReminderCategory.values.map((cat) {
                    final label = cat.toString().split('.').last;
                    return DropdownMenuItem(
                      value: cat,
                      child: Text(label.replaceFirst(label[0], label[0].toUpperCase())),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => selectedCategory = val);
                  },
                  decoration: const InputDecoration(labelText: 'Kategori'),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                onPressed: () {
                  if (titleController.text.isNotEmpty) {
                    final newReminder = ReminderModel(
                      id: DateTime.now().millisecondsSinceEpoch.toString(), // ID sementara
                      title: titleController.text,
                      time: timeController.text,
                      category: selectedCategory,
                    );
                    context.read<ReminderProvider>().addReminder(newReminder);
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text('Pengingat berhasil ditambahkan!'),
                        backgroundColor: AppColors.primary,
                      ),
                    );
                  }
                },
                child: const Text('Simpan'),
              ),
            ],
          );
        }
      ),
    );
  }
}

// ─── Header ───────────────────────────────────────────────────────────────────
class _ReminderHeader extends StatelessWidget {
  const _ReminderHeader({required this.context});
  // ignore: unused_field
  final BuildContext context;

  @override
  Widget build(BuildContext ctx) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: MediaQuery.of(ctx).padding.top + 20,
        left: 24, right: 24, bottom: 24,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF6ECFB3), Color(0xFF7B6CF6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pengingat Pintar',
                style: AppTextStyles.heading2.copyWith(color: Colors.white),
              ),
              const SizedBox(height: 4),
              Text(
                'Tetaplah konsisten setiap hari',
                style: AppTextStyles.body.copyWith(
                  color: Colors.white.withOpacity(0.85),
                ),
              ),
            ],
          ),
          GestureDetector(
            onTap: () {
              NotificationService().showImmediateNotification(
                "Pengingat Pintar",
                "Halo! Waktunya mengecek jadwal harian Anda.",
              );
            },
            child: Container(
              width: 44, height: 44,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Icon(Icons.notifications_active_rounded,
                color: Colors.white, size: 22),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Filter Chips Row ────────────────────────────────────────────────────────
class _FilterRow extends StatelessWidget {
  const _FilterRow({
    required this.filters,
    required this.selected,
    required this.onSelect,
  });
  final List<String> filters;
  final String selected;
  final void Function(String) onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      height: 44,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        itemCount: filters.length,
        itemBuilder: (ctx, i) {
          final f = filters[i];
          final isSelected = f == selected;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => onSelect(f),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Center(
                  child: Text(
                    f,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                      color: isSelected ? Colors.white : AppColors.primary,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ─── Reminder Detail Card (sesuai frame 07 Figma) ────────────────────────────
class _ReminderDetailCard extends StatelessWidget {
  const _ReminderDetailCard({required this.reminder, required this.onToggle});
  final ReminderModel reminder;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final isDone = reminder.status == ReminderStatus.done;
    final isUrgent = reminder.status == ReminderStatus.urgent;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: cardShadow,
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            // ── Accent strip kiri (sesuai Figma) ────────────────────────
            Container(
              width: 4,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: reminder.accentColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            const SizedBox(width: 12),

            // ── Ikon ────────────────────────────────────────────────────
            Container(
              width: 44, height: 44,
              margin: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: reminder.accentColor.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(reminder.icon, color: reminder.accentColor, size: 22),
            ),

            const SizedBox(width: 12),

            // ── Teks + tag ───────────────────────────────────────────────
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      reminder.title,
                      style: AppTextStyles.cardTitle.copyWith(
                        decoration: isDone ? TextDecoration.lineThrough : null,
                        color: isDone ? AppColors.textSecondary : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(reminder.time, style: AppTextStyles.cardSubtitle),
                    const SizedBox(height: 6),
                    // Tag kategori / status
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: isUrgent ? AppColors.urgentBg : reminder.tagBgColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        isUrgent ? '⚠ Mendesak' : reminder.categoryLabel,
                        style: AppTextStyles.label.copyWith(
                          color: isUrgent ? AppColors.urgent : reminder.tagTextColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Tombol done / lingkaran ──────────────────────────────────
            Padding(
              padding: const EdgeInsets.all(16),
              child: GestureDetector(
                onTap: onToggle,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 28, height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isDone ? AppColors.done : Colors.transparent,
                    border: Border.all(
                      color: isDone ? AppColors.done : const Color(0xFFDDDDEE),
                      width: 2,
                    ),
                  ),
                  child: isDone
                    ? const Icon(Icons.check, color: Colors.white, size: 16)
                    : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Empty State ─────────────────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.alarm_off_rounded,
            size: 64, color: AppColors.textMuted.withOpacity(0.4)),
          const SizedBox(height: 16),
          Text('Tidak ada pengingat',
            style: AppTextStyles.body.copyWith(color: AppColors.textMuted)),
          const SizedBox(height: 6),
          Text('Ketuk + untuk menambah pengingat baru',
            style: AppTextStyles.caption),
        ],
      ),
    );
  }
}
