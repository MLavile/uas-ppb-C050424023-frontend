import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';
import '../../../data/models/registration_model.dart';
import '../../../data/providers/seminar_provider.dart';
import '../../widgets/common/status_badge.dart';

class MyRegistrationsScreen extends StatefulWidget {
  const MyRegistrationsScreen({super.key});
  @override
  State<MyRegistrationsScreen> createState() => _MyRegistrationsScreenState();
}

class _MyRegistrationsScreenState extends State<MyRegistrationsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  final _tabStatus = ['', 'pending', 'approved', 'rejected'];

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 4, vsync: this);
    _tabs.addListener(() {
      if (_tabs.indexIsChanging) {
        context.read<SeminarProvider>()
            .fetchMyRegistrations(status: _tabStatus[_tabs.index]);
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SeminarProvider>().fetchMyRegistrations();
    });
  }

  Future<void> _cancel(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Batalkan Pendaftaran',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        content: Text('Yakin ingin membatalkan pendaftaran ini?',
            style: GoogleFonts.poppins(fontSize: 13)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
              child: const Text('Tidak')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Batalkan'),
          ),
        ],
      ),
    );
    if (confirm == true && mounted) {
      final res = await context.read<SeminarProvider>().cancelRegistration(id);
      if (!mounted) return;
      if (res['success'] == true) {
        AppUtils.showSuccess(context, 'Pendaftaran dibatalkan');
        context.read<SeminarProvider>().fetchMyRegistrations();
      } else {
        AppUtils.showError(context, res['message'] ?? 'Gagal membatalkan');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Pendaftaran Saya'),
        automaticallyImplyLeading: false,
        bottom: TabBar(
          controller: _tabs,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white54,
          indicatorColor: AppColors.accent,
          indicatorWeight: 3,
          labelStyle: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600),
          tabs: const [
            Tab(text: 'Semua'),
            Tab(text: 'Menunggu'),
            Tab(text: 'Disetujui'),
            Tab(text: 'Ditolak'),
          ],
        ),
      ),
      body: Consumer<SeminarProvider>(
        builder: (_, prov, __) {
          if (prov.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          final regs = prov.myRegistrations;
          if (regs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.assignment_outlined,
                      size: 72, color: AppColors.textHint),
                  const SizedBox(height: 16),
                  Text('Belum ada pendaftaran',
                      style: GoogleFonts.poppins(
                          fontSize: 16, fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary)),
                  const SizedBox(height: 8),
                  Text('Daftar seminar dari halaman Beranda',
                      style: GoogleFonts.poppins(
                          fontSize: 13, color: AppColors.textHint)),
                ],
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () => prov.fetchMyRegistrations(
                status: _tabStatus[_tabs.index]),
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
              itemCount: regs.length,
              itemBuilder: (_, i) => _RegCard(
                reg: regs[i],
                onCancel: regs[i].isPending ? () => _cancel(regs[i].id) : null,
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() { _tabs.dispose(); super.dispose(); }
}

class _RegCard extends StatelessWidget {
  final RegistrationModel reg;
  final VoidCallback? onCancel;
  const _RegCard({required this.reg, this.onCancel});

  @override
  Widget build(BuildContext context) {
    final s = reg.seminar;
    if (s == null) return const SizedBox.shrink();
    final catColor = AppUtils.categoryColor(s.category);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06),
            blurRadius: 12, offset: const Offset(0, 3))],
      ),
      child: Column(
        children: [
          // Color top strip
          Container(
            height: 6,
            decoration: BoxDecoration(
              color: catColor,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(s.title,
                          style: GoogleFonts.poppins(
                              fontSize: 14, fontWeight: FontWeight.w700)),
                    ),
                    const SizedBox(width: 8),
                    StatusBadge(status: reg.status, small: true),
                  ],
                ),
                const SizedBox(height: 10),
                _row(Icons.person_outline, s.speaker),
                const SizedBox(height: 4),
                _row(Icons.calendar_today_outlined, AppUtils.formatDate(s.date)),
                const SizedBox(height: 4),
                _row(Icons.location_on_outlined, s.location),
                const SizedBox(height: 4),
                _row(Icons.access_time_outlined,
                    AppUtils.formatTimeRange(s.startTime, s.endTime)),

                if (reg.notes != null && reg.notes!.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      const Icon(Icons.notes_rounded,
                          size: 14, color: AppColors.textSecondary),
                      const SizedBox(width: 6),
                      Expanded(child: Text(reg.notes!,
                          style: GoogleFonts.poppins(
                              fontSize: 12, color: AppColors.textSecondary))),
                    ]),
                  ),
                ],

                if (reg.isRejected && reg.rejectionReason != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.errorLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      const Icon(Icons.info_outline,
                          size: 14, color: AppColors.error),
                      const SizedBox(width: 6),
                      Expanded(child: Text(reg.rejectionReason!,
                          style: GoogleFonts.poppins(
                              fontSize: 12, color: AppColors.error))),
                    ]),
                  ),
                ],

                if (onCancel != null) ...[
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: onCancel,
                      icon: const Icon(Icons.cancel_outlined,
                          size: 16, color: AppColors.error),
                      label: Text('Batalkan',
                          style: GoogleFonts.poppins(
                              fontSize: 12, color: AppColors.error,
                              fontWeight: FontWeight.w600)),
                      style: TextButton.styleFrom(
                        backgroundColor: AppColors.errorLight,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 6),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(IconData icon, String text) => Row(children: [
    Icon(icon, size: 13, color: AppColors.textSecondary),
    const SizedBox(width: 6),
    Expanded(child: Text(text,
        style: GoogleFonts.poppins(
            fontSize: 12, color: AppColors.textSecondary),
        overflow: TextOverflow.ellipsis)),
  ]);
}
