import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';
import '../../../data/providers/admin_provider.dart';
import '../../../data/providers/seminar_provider.dart';
import '../../widgets/common/status_badge.dart';
import 'package:cached_network_image/cached_network_image.dart';

class AdminSeminarsScreen extends StatefulWidget {
  const AdminSeminarsScreen({super.key});
  @override
  State<AdminSeminarsScreen> createState() => _AdminSeminarsScreenState();
}

class _AdminSeminarsScreenState extends State<AdminSeminarsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SeminarProvider>().fetchSeminars(refresh: true);
    });
  }

  Future<void> _deleteAdmin(int id, String title) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Hapus Seminar',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        content: Text('Hapus "$title" beserta semua data pendaftarannya?',
            style: GoogleFonts.poppins(fontSize: 13)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal')),
          ElevatedButton(
              style:
                  ElevatedButton.styleFrom(backgroundColor: AppColors.error),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Hapus')),
        ],
      ),
    );
    if (ok == true && mounted) {
      final prov = context.read<AdminProvider>();
      try {
        await prov.deleteUser(id); // using admin delete
        if (mounted) AppUtils.showSuccess(context, 'Seminar dihapus');
      } catch (_) {
        if (mounted) AppUtils.showError(context, 'Gagal menghapus seminar');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Semua Seminar'),
        automaticallyImplyLeading: false,
      ),
      body: Consumer<SeminarProvider>(
        builder: (_, prov, __) {
          if (prov.isLoading && prov.seminars.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (prov.seminars.isEmpty) {
            return Center(
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.event_busy_rounded,
                        size: 64, color: AppColors.textHint),
                    const SizedBox(height: 12),
                    Text('Tidak ada seminar',
                        style: GoogleFonts.poppins(
                            color: AppColors.textSecondary, fontSize: 14)),
                  ]),
            );
          }
          return RefreshIndicator(
            onRefresh: () => prov.fetchSeminars(refresh: true),
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
              itemCount: prov.seminars.length,
              itemBuilder: (_, i) {
                final s = prov.seminars[i];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withOpacity(0.06),
                          blurRadius: 10)
                    ],
                  ),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (s.posterUrl != null)
                              Container(
                                margin: const EdgeInsets.only(right: 12),
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  color: AppColors.divider,
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: CachedNetworkImage(
                                    imageUrl: s.posterUrl!,
                                    fit: BoxFit.cover,
                                    placeholder: (context, url) => const Padding(
                                      padding: EdgeInsets.all(16.0),
                                      child: CircularProgressIndicator(strokeWidth: 2),
                                    ),
                                    errorWidget: (context, url, error) => Icon(Icons.broken_image, color: AppColors.textHint),
                                  ),
                                ),
                              )
                            else
                              Container(
                                margin: const EdgeInsets.only(right: 12),
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  color: AppColors.primary.withOpacity(0.1),
                                ),
                                child: Icon(AppUtils.categoryIcon(s.category), color: AppColors.primary),
                              ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(s.title,
                                            style: GoogleFonts.poppins(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w700),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis),
                                      ),
                                      StatusBadge(status: s.status, small: true),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Row(children: [
                                    Icon(Icons.person_outline,
                                        size: 13, color: AppColors.textSecondary),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(s.speaker,
                                          style: GoogleFonts.poppins(
                                              fontSize: 12,
                                              color: AppColors.textSecondary),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis),
                                    ),
                                  ]),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(children: [
                          Icon(Icons.calendar_today_outlined,
                              size: 13, color: AppColors.textSecondary),
                          const SizedBox(width: 4),
                          Text(AppUtils.formatDate(s.date),
                              style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: AppColors.textSecondary)),
                          const SizedBox(width: 12),
                          Icon(Icons.people_outline,
                              size: 13, color: AppColors.textSecondary),
                          const SizedBox(width: 4),
                          Text('${s.registeredCount}/${s.quota}',
                              style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary)),
                        ]),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: s.quota > 0
                                ? (s.registeredCount / s.quota)
                                    .clamp(0.0, 1.0)
                                : 0,
                            minHeight: 5,
                            backgroundColor: AppColors.divider,
                            valueColor: AlwaysStoppedAnimation<Color>(
                                AppColors.primary),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              GestureDetector(
                                onTap: () => _deleteAdmin(s.id, s.title),
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                      color: AppColors.errorLight,
                                      borderRadius:
                                          BorderRadius.circular(8)),
                                  child: const Icon(Icons.delete_rounded,
                                      size: 18, color: AppColors.error),
                                ),
                              ),
                            ]),
                      ]),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
