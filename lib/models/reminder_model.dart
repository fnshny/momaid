import 'package:flutter/material.dart';

enum ReminderStatus { pending, done, urgent }

enum ReminderCategory { vitamin, medical, hydration, nutrition, rest }

class ReminderModel {
  final String id;
  final String title;
  final String time;
  final ReminderCategory category;
  ReminderStatus status;

  ReminderModel({
    required this.id,
    required this.title,
    required this.time,
    required this.category,
    this.status = ReminderStatus.pending,
  });

  String get categoryLabel {
    switch (category) {
      case ReminderCategory.vitamin: return 'Vitamin';
      case ReminderCategory.medical: return 'Medical';
      case ReminderCategory.hydration: return 'Hydration';
      case ReminderCategory.nutrition: return 'Nutrition';
      case ReminderCategory.rest: return 'Rest';
    }
  }

  Color get accentColor {
    switch (status) {
      case ReminderStatus.done: return const Color(0xFF1A994D);
      case ReminderStatus.urgent: return const Color(0xFFFF7043);
      case ReminderStatus.pending:
        switch (category) {
          case ReminderCategory.hydration: return const Color(0xFF1A9999);
          case ReminderCategory.rest: return const Color(0xFF8033CC);
          default: return const Color(0xFF7B6CF6);
        }
    }
  }

  Color get tagBgColor {
    switch (status) {
      case ReminderStatus.done: return const Color(0xFFE0FAE5);
      case ReminderStatus.urgent: return const Color(0xFFFFF0EC);
      case ReminderStatus.pending:
        switch (category) {
          case ReminderCategory.hydration: return const Color(0xFFE0F7F7);
          case ReminderCategory.rest: return const Color(0xFFFAF0FF);
          default: return const Color(0xFFEEF0FE);
        }
    }
  }

  Color get tagTextColor {
    switch (status) {
      case ReminderStatus.done: return const Color(0xFF1A994D);
      case ReminderStatus.urgent: return const Color(0xFFFF7043);
      case ReminderStatus.pending:
        switch (category) {
          case ReminderCategory.hydration: return const Color(0xFF1A9999);
          case ReminderCategory.rest: return const Color(0xFF8033CC);
          default: return const Color(0xFF7B6CF6);
        }
    }
  }

  IconData get icon {
    switch (category) {
      case ReminderCategory.vitamin: return Icons.medication_rounded;
      case ReminderCategory.medical: return Icons.medical_services_rounded;
      case ReminderCategory.hydration: return Icons.water_drop_rounded;
      case ReminderCategory.nutrition: return Icons.coffee_rounded;
      case ReminderCategory.rest: return Icons.bed_rounded;
    }
  }
}
