import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';
import '../../../data/providers/auth_provider.dart';
import '../../../data/providers/seminar_provider.dart';
import '../../../data/models/registration_model.dart';
import '../../widgets/common/status_badge.dart';
import 'participants_screen.dart';

class PanitiaDashboardScreen extends StatefulWidget {
  const PanitiaDashboardScreen({super.key});
  @override
  State<PanitiaDashboardScreen> createState() => _PanitiaDashboardScreenState();
}

class _PanitiaDashboardScreenState extends State<PanitiaDashboardScreen> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final prov = context.read<SeminarProvider>();
      await prov.fetchPanitiaDashboard();
      await prov.fetchPanitiaSeminars();
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.read<AuthProvider>().user;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        onRefresh: _load,
        child: CustomScrollView(
          slivers: [
            // Header
            SliverAppBar(
              expandedHeight: 160,
              pinned: true,
              automaticallyImplyLeading: false,
              backgroundColor: AppColors.secondary,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.secondary, AppColors.secondaryLight],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(children: [
                            CircleAvatar(
                              radius: 22,
                              backgroundColor: Colors.white.withOpacity(0.2),
                              child: Text(
                                user?.name.isNotEmpty == true
                                    ? user!.name[0].toUpperCase() : 'P',
                                style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700, fontSize: 18),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text('Dashboard Panitia',
                                    style: GoogleFonts.poppins(
                                        fontSize: 11, color: Colors.white70)),
                                Text(user?.name ?? '',
                                    style: GoogleFonts.poppins(
                                        fontSize: 18, fontWeight: FontWeight.w700,
                                        color: Colors.white),
                                    maxLines: 1, overflow: TextOverflow.ellipsis),
                              ]),
                            ),
                          ]),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
                child: Consumer<SeminarProvider>(
                  builder: (_, prov, __) {
                    if (_loading && prov.panitiaSeminars.isEmpty) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(60),
                          child: CircularProgressIndicator(),
                        ),
                      );
                    }

                    // Use dashboard stats from API
                    final stats = prov.panitiaDashboardStats;
                    final totalSeminars = stats['total_seminars'] ?? 0;
                    final openSeminars = stats['open_seminars'] ?? 0;
                    final totalRegistrants = stats['total_registrants'] ?? 0;
                    final pendingApprovals = stats['pending_approvals'] ?? 0;
                    final seminars = prov.panitiaSeminars;
                    final pendingRegs = prov.pendingRegistrations;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Stats grid
                        GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 1.15,
                          children: [
                            _statCard('Total Seminar', '$totalSeminars',
                                Icons.event_rounded, AppColors.secondary),
                            _statCard('Seminar Aktif', '$openSeminars',
                                Icons.event_available_rounded, AppColors.success),
                            _statCard('Total Peserta', '$totalRegistrants',
                                Icons.people_rounded, AppColors.primary),
                            _statCard('Menunggu', '$pendingApprovals',
                                Icons.pending_actions_rounded, AppColors.warning),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Pending registrations section
                        if (pendingRegs.isNotEmpty) ...[
                          Text('Pendaftaran Menunggu Persetujuan',
                              style: GoogleFonts.poppins(
                                  fontSize: 16, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 12),
                          ...pendingRegs.take(5).map((reg) => _pendingRegCard(reg)),
                          const SizedBox(height: 24),
                        ],

                        // Recent seminars
                        Text('Seminar Terkini',
                            style: GoogleFonts.poppins(
                                fontSize: 16, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 12),
                        if (prov.isLoading && seminars.isEmpty)
                          const Center(child: CircularProgressIndicator())
                        else if (seminars.isEmpty)
                          _emptyState()
                        else
                          ...seminars.take(5).map((s) => GestureDetector(
                            onTap: () => Navigator.push(context, MaterialPageRoute(
                                builder: (_) => ParticipantsScreen(
                                    seminarId: s.id, title: s.title))),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.06),
                                     blurRadius: 12)],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(children: [
                                    Expanded(
                                      child: Text(s.title,
                                          style: GoogleFonts.poppins(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis),
                                    ),
                                    StatusBadge(status: s.status, small: true),
                                  ]),
                                  const SizedBox(height: 8),
                                  Row(children: [
                                    Icon(Icons.calendar_today_outlined,
                                        size: 13, color: AppColors.textSecondary),
                                    const SizedBox(width: 4),
                                    Text(AppUtils.formatDate(s.date),
                                        style: GoogleFonts.poppins(
                                            fontSize: 12,
                                            color: AppColors.textSecondary)),
                                    const Spacer(),
                                    Icon(Icons.people_outline,
                                        size: 13, color: AppColors.textSecondary),
                                    const SizedBox(width: 4),
                                    Text('${s.registeredCount}/${s.quota}',
                                        style: GoogleFonts.poppins(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.secondary)),
                                  ]),
                                  const SizedBox(height: 8),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: LinearProgressIndicator(
                                      value: s.quota > 0
                                          ? (s.registeredCount / s.quota)
                                              .clamp(0.0, 1.0)
                                          : 0,
                                      minHeight: 4,
                                      backgroundColor: AppColors.divider,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                          AppColors.secondary),
                                    ),
                                  ),
                                  if ((s.pendingCount ?? 0) > 0) ...[
                                    const SizedBox(height: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: AppColors.warningLight,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                          '${s.pendingCount} menunggu persetujuan',
                                          style: GoogleFonts.poppins(
                                              fontSize: 11,
                                              color: AppColors.warning,
                                              fontWeight: FontWeight.w600)),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          )),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(value, style: GoogleFonts.poppins(
                fontSize: 24, fontWeight: FontWeight.w800, color: color)),
            Text(label, style: GoogleFonts.poppins(
                fontSize: 11, color: AppColors.textSecondary)),
          ]),
        ],
      ),
    );
  }

  Future<void> _approveDashboard(RegistrationModel reg) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Setujui Pendaftaran',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        content: Text('Setujui pendaftaran ${reg.user?.name ?? ''} untuk "${reg.seminar?.title ?? ''}"?',
            style: GoogleFonts.poppins(fontSize: 13)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal')),
          ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Setujui')),
        ],
      ),
    );
    if (ok == true && mounted) {
      final res = await context.read<SeminarProvider>().approveRegistration(reg.id);
      if (!mounted) return;
      if (res['success'] == true) {
        AppUtils.showSuccess(context, 'Pendaftaran disetujui!');
        _load();
      } else {
        AppUtils.showError(context, res['message'] ?? 'Gagal menyetujui');
      }
    }
  }

  Future<void> _rejectDashboard(RegistrationModel reg) async {
    final reasonCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Tolak Pendaftaran',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('Tolak pendaftaran ${reg.user?.name ?? ''}?',
              style: GoogleFonts.poppins(fontSize: 13)),
          const SizedBox(height: 12),
          TextField(
            controller: reasonCtrl,
            maxLines: 2,
            decoration: InputDecoration(
              hintText: 'Alasan penolakan (opsional)',
              hintStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.textHint),
              filled: true,
              fillColor: AppColors.background,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none),
            ),
          ),
        ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal')),
          ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Tolak')),
        ],
      ),
    );
    if (ok == true && mounted) {
      final res = await context.read<SeminarProvider>().rejectRegistration(reg.id, reasonCtrl.text.trim());
      if (!mounted) return;
      if (res['success'] == true) {
        AppUtils.showSuccess(context, 'Pendaftaran ditolak');
        _load();
      } else {
        AppUtils.showError(context, res['message'] ?? 'Gagal menolak');
      }
    }
  }

  Widget _pendingRegCard(RegistrationModel reg) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.warningLight, width: 1.5),
        boxShadow: [BoxShadow(
            color: Colors.black.withValues(alpha: 0.05), blurRadius: 10)],
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: AppColors.warning.withValues(alpha: 0.15),
                child: Text(
                  reg.user?.name.isNotEmpty == true
                      ? reg.user!.name[0].toUpperCase() : '?',
                  style: GoogleFonts.poppins(
                      color: AppColors.warning,
                      fontWeight: FontWeight.w700, fontSize: 15),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(reg.user?.name ?? '-',
                        style: GoogleFonts.poppins(
                            fontSize: 13, fontWeight: FontWeight.w700)),
                    Text(reg.seminar?.title ?? '-',
                        style: GoogleFonts.poppins(
                            fontSize: 11, color: AppColors.textSecondary),
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                    if (reg.user?.nim != null)
                      Text('NIM: ${reg.user!.nim}',
                          style: GoogleFonts.poppins(
                              fontSize: 10, color: AppColors.textHint)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.warningLight,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text('Pending',
                    style: GoogleFonts.poppins(
                        fontSize: 10, color: AppColors.warning, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: GestureDetector(
                onTap: () => _approveDashboard(reg),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  decoration: BoxDecoration(
                    color: AppColors.successLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Icon(Icons.check_circle_outline, size: 15, color: AppColors.success),
                    const SizedBox(width: 5),
                    Text('Setujui', style: GoogleFonts.poppins(
                        fontSize: 12, color: AppColors.success, fontWeight: FontWeight.w700)),
                  ]),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: GestureDetector(
                onTap: () => _rejectDashboard(reg),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  decoration: BoxDecoration(
                    color: AppColors.errorLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Icon(Icons.cancel_outlined, size: 15, color: AppColors.error),
                    const SizedBox(width: 5),
                    Text('Tolak', style: GoogleFonts.poppins(
                        fontSize: 12, color: AppColors.error, fontWeight: FontWeight.w700)),
                  ]),
                ),
              ),
            ),
          ]),
        ],
      ),
    );
  }

  Widget _emptyState() => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(children: [
        Icon(Icons.event_note_outlined, size: 64, color: AppColors.textHint),
        const SizedBox(height: 12),
        Text('Belum ada seminar',
            style: GoogleFonts.poppins(
                color: AppColors.textSecondary, fontSize: 14)),
      ]),
    ),
  );
}
