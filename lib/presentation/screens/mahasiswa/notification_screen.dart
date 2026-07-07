import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';
import '../../../data/providers/notification_provider.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});
  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotificationProvider>().fetchNotifications();
    });
  }

  IconData _typeIcon(String type) {
    switch (type) {
      case 'registration_approved': return Icons.check_circle_rounded;
      case 'registration_rejected': return Icons.cancel_rounded;
      case 'registration_pending':  return Icons.schedule_rounded;
      case 'seminar_update':        return Icons.event_note_rounded;
      case 'seminar_cancelled':     return Icons.event_busy_rounded;
      default:                      return Icons.notifications_rounded;
    }
  }

  Color _typeColor(String type) {
    switch (type) {
      case 'registration_approved': return AppColors.success;
      case 'registration_rejected': return AppColors.error;
      case 'registration_pending':  return AppColors.warning;
      default:                      return AppColors.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Notifikasi'),
        automaticallyImplyLeading: false,
        actions: [
          Consumer<NotificationProvider>(
            builder: (_, prov, __) => prov.unreadCount > 0
                ? TextButton(
                    onPressed: prov.markAllAsRead,
                    child: Text('Baca Semua',
                        style: GoogleFonts.poppins(
                            color: Colors.white70, fontSize: 12)))
                : const SizedBox.shrink(),
          ),
        ],
      ),
      body: Consumer<NotificationProvider>(
        builder: (_, prov, __) {
          if (prov.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (prov.notifs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.notifications_none_rounded,
                      size: 72, color: AppColors.textHint),
                  const SizedBox(height: 16),
                  Text('Belum ada notifikasi',
                      style: GoogleFonts.poppins(
                          fontSize: 16, color: AppColors.textSecondary)),
                ],
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: prov.fetchNotifications,
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
              itemCount: prov.notifs.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final n = prov.notifs[i];
                final color = _typeColor(n.type);
                return GestureDetector(
                  onTap: () => prov.markAsRead(n.id),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: n.isRead ? Colors.white : color.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: n.isRead ? AppColors.divider : color.withOpacity(0.3),
                        width: n.isRead ? 1 : 1.5,
                      ),
                      boxShadow: [BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 8)],
                    ),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(_typeIcon(n.type), color: color, size: 22),
                      ),
                      const SizedBox(width: 14),
                      Expanded(child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(n.title,
                              style: GoogleFonts.poppins(
                                  fontSize: 14, fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary)),
                          const SizedBox(height: 4),
                          Text(n.message,
                              style: GoogleFonts.poppins(
                                  fontSize: 12, color: AppColors.textSecondary,
                                  height: 1.5)),
                          const SizedBox(height: 6),
                          Text(AppUtils.formatDateTime(n.createdAt),
                              style: GoogleFonts.poppins(
                                  fontSize: 10, color: AppColors.textHint)),
                        ],
                      )),
                      if (!n.isRead)
                        Container(
                          width: 10, height: 10, margin: const EdgeInsets.only(top: 4),
                          decoration: BoxDecoration(
                              color: color, shape: BoxShape.circle),
                        ),
                    ]),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
