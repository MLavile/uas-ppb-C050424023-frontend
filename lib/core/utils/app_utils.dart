import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';

class AppUtils {
  // Format tanggal Indonesia
  static String formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '-';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('d MMMM yyyy', 'id_ID').format(date);
    } catch (_) {
      return dateStr;
    }
  }

  static String formatDateTime(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '-';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('d MMM yyyy, HH:mm', 'id_ID').format(date);
    } catch (_) {
      return dateStr;
    }
  }

  static String formatTime(String? timeStr) {
    if (timeStr == null) return '-';
    // "08:00:00" → "08:00"
    if (timeStr.length >= 5) return timeStr.substring(0, 5);
    return timeStr;
  }

  static String formatTimeRange(String? start, String? end) {
    return '${formatTime(start)} – ${formatTime(end)} WIB';
  }

  // Snackbar helpers
  static void showSuccess(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(children: [
        const Icon(Icons.check_circle, color: Colors.white, size: 20),
        const SizedBox(width: 8),
        Expanded(child: Text(msg, style: const TextStyle(color: Colors.white))),
      ]),
      backgroundColor: AppColors.success,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      margin: const EdgeInsets.all(12),
    ));
  }

  static void showError(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(children: [
        const Icon(Icons.error_outline, color: Colors.white, size: 20),
        const SizedBox(width: 8),
        Expanded(child: Text(msg, style: const TextStyle(color: Colors.white))),
      ]),
      backgroundColor: AppColors.error,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      margin: const EdgeInsets.all(12),
    ));
  }

  // Icon kategori seminar
  static IconData categoryIcon(String? category) {
    switch (category?.toLowerCase()) {
      case 'teknologi': return Icons.computer_rounded;
      case 'bisnis':    return Icons.business_center_rounded;
      case 'kesehatan': return Icons.local_hospital_rounded;
      case 'pendidikan':return Icons.school_rounded;
      case 'seni':      return Icons.palette_rounded;
      case 'hukum':     return Icons.gavel_rounded;
      case 'lingkungan':return Icons.eco_rounded;
      default:          return Icons.event_rounded;
    }
  }

  // Warna kategori
  static Color categoryColor(String? category) {
    switch (category?.toLowerCase()) {
      case 'teknologi': return const Color(0xFF1A237E);
      case 'bisnis':    return const Color(0xFF4A148C);
      case 'kesehatan': return const Color(0xFF1B5E20);
      case 'pendidikan':return const Color(0xFF0D47A1);
      case 'seni':      return const Color(0xFF880E4F);
      case 'hukum':     return const Color(0xFFBF360C);
      case 'lingkungan':return const Color(0xFF2E7D32);
      default:          return const Color(0xFF37474F);
    }
  }

  // Kuota badge
  static String quotaText(int registered, int quota) {
    final percent = quota > 0 ? (registered / quota * 100).round() : 0;
    return '$registered/$quota ($percent%)';
  }
}
