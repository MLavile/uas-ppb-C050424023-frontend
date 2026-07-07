import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';
import '../../../data/providers/admin_provider.dart';
import '../../../data/providers/auth_provider.dart';
import 'admin_report_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});
  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminProvider>().fetchDashboard();
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = context.read<AuthProvider>().user;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        onRefresh: () => context.read<AdminProvider>().fetchDashboard(),
        child: CustomScrollView(
          slivers: [
            // ── Header ────────────────────────────────────────────────
            SliverAppBar(
              expandedHeight: 180,
              pinned: true,
              automaticallyImplyLeading: false,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF0D1B5E), Color(0xFF1A237E)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.accent.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Icon(Icons.admin_panel_settings_rounded,
                                  color: AppColors.accent, size: 28),
                            ),
                            const SizedBox(width: 14),
                            Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Administrator',
                                      style: GoogleFonts.poppins(
                                          fontSize: 12, color: Colors.white60)),
                                  Text(user?.name ?? 'Admin',
                                      style: GoogleFonts.poppins(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white)),
                                ]),
                          ]),
                          const SizedBox(height: 16),
                          Text('Dashboard Sistem Seminar Kampus',
                              style: GoogleFonts.poppins(
                                  fontSize: 13, color: Colors.white54)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // ── Stats ─────────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Consumer<AdminProvider>(
                builder: (_, prov, __) {
                  if (prov.isLoading) {
                    return const Padding(
                      padding: EdgeInsets.all(40),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  final stats = prov.dashboardStats['stats'] ?? {};
                  final recentSeminars = List.from(
                      prov.dashboardStats['recent_seminars'] ?? []);
                  final byCategory = List.from(
                      prov.dashboardStats['seminars_by_category'] ?? []);

                  return Padding(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Stats grid ──────────────────────────────
                        GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 1.45,
                          children: [
                            _statCard('Total Mahasiswa',
                                '${stats['total_mahasiswa'] ?? 0}',
                                Icons.school_rounded,
                                AppColors.primary),
                            _statCard('Total Panitia',
                                '${stats['total_panitia'] ?? 0}',
                                Icons.manage_accounts_rounded,
                                AppColors.secondary),
                            _statCard('Total Seminar',
                                '${stats['total_seminars'] ?? 0}',
                                Icons.event_rounded,
                                AppColors.accentDark),
                            _statCard('Seminar Aktif',
                                '${stats['open_seminars'] ?? 0}',
                                Icons.event_available_rounded,
                                AppColors.success),
                            _statCard('Total Pendaftaran',
                                '${stats['total_registrations'] ?? 0}',
                                Icons.assignment_rounded,
                                AppColors.info),
                            _statCard('Menunggu Validasi',
                                '${stats['pending_registrations'] ?? 0}',
                                Icons.pending_actions_rounded,
                                AppColors.warning),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // ── Registration summary ─────────────────────
                        Text('Ringkasan Pendaftaran',
                            style: GoogleFonts.poppins(
                                fontSize: 16, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 12),
                        Row(children: [
                          _miniStat('Disetujui',
                              '${stats['approved_registrations'] ?? 0}',
                              AppColors.success, AppColors.successLight),
                          const SizedBox(width: 10),
                          _miniStat('Ditolak',
                              '${stats['rejected_registrations'] ?? 0}',
                              AppColors.error, AppColors.errorLight),
                          const SizedBox(width: 10),
                          _miniStat('Pending',
                              '${stats['pending_registrations'] ?? 0}',
                              AppColors.warning, AppColors.warningLight),
                        ]),
                        const SizedBox(height: 24),

                        // ── Seminar by category ──────────────────────
                        if (byCategory.isNotEmpty) ...[
                          Text('Seminar per Kategori',
                              style: GoogleFonts.poppins(
                                  fontSize: 16, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 10)
                              ],
                            ),
                            child: Column(
                              children: byCategory.map<Widget>((item) {
                                final cat = item['category'] ?? '';
                                final total = item['total'] ?? 0;
                                final catColor =
                                    AppUtils.categoryColor(cat);
                                return Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 6),
                                  child: Row(children: [
                                    Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        color: catColor.withOpacity(0.12),
                                        borderRadius:
                                            BorderRadius.circular(8),
                                      ),
                                      child: Icon(
                                          AppUtils.categoryIcon(cat),
                                          size: 16,
                                          color: catColor),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                        child: Text(
                                            cat.isNotEmpty
                                                ? cat[0].toUpperCase() +
                                                    cat.substring(1)
                                                : cat,
                                            style: GoogleFonts.poppins(
                                                fontSize: 13))),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: catColor.withOpacity(0.1),
                                        borderRadius:
                                            BorderRadius.circular(20),
                                      ),
                                      child: Text('$total seminar',
                                          style: GoogleFonts.poppins(
                                              fontSize: 12,
                                              color: catColor,
                                              fontWeight: FontWeight.w700)),
                                    ),
                                  ]),
                                );
                              }).toList(),
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],

                        // ── Aksi Administratif ───────────────────────
                        Text('Aksi Administratif',
                            style: GoogleFonts.poppins(
                                fontSize: 16, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 12),
                        GestureDetector(
                          onTap: () => Navigator.push(context,
                              MaterialPageRoute(builder: (_) => const AdminReportScreen())),
                          child: Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF0D1B5E), Color(0xFF1565C0)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                    color: const Color(0xFF0D1B5E).withOpacity(0.35),
                                    blurRadius: 14,
                                    offset: const Offset(0, 6))
                              ],
                            ),
                            child: Row(children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.18),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(Icons.bar_chart_rounded,
                                    size: 28, color: Colors.white),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                  Text('Laporan & Rekapitulasi',
                                      style: GoogleFonts.poppins(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white)),
                                  const SizedBox(height: 2),
                                  Text('Lihat & ekspor data seminar dan pendaftaran',
                                      style: GoogleFonts.poppins(
                                          fontSize: 11,
                                          color: Colors.white70)),
                                ]),
                              ),
                              const Icon(Icons.arrow_forward_ios_rounded,
                                  color: Colors.white54, size: 16),
                            ]),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // ── Recent seminars ──────────────────────────
                        if (recentSeminars.isNotEmpty) ...[
                          Text('Seminar Terkini',
                              style: GoogleFonts.poppins(
                                  fontSize: 16, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 12),
                          ...recentSeminars.take(5).map((s) => Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                  boxShadow: [
                                    BoxShadow(
                                        color: Colors.black.withOpacity(0.05),
                                        blurRadius: 8)
                                  ],
                                ),
                                child: Row(children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Icon(Icons.event_rounded,
                                        size: 20, color: AppColors.primary),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                      child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                        Text(s['title'] ?? '',
                                            style: GoogleFonts.poppins(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w600),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis),
                                        Text(
                                            AppUtils.formatDate(s['date']),
                                            style: GoogleFonts.poppins(
                                                fontSize: 11,
                                                color:
                                                    AppColors.textSecondary)),
                                      ])),
                                  Text(
                                      '${s['registrations_count'] ?? 0} peserta',
                                      style: GoogleFonts.poppins(
                                          fontSize: 11,
                                          color: AppColors.primary,
                                          fontWeight: FontWeight.w600)),
                                ]),
                              )),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statCard(
      String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.06), blurRadius: 12)
        ],
      ),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: color, size: 20),
            ),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(value,
                  style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: color)),
              Text(label,
                  style: GoogleFonts.poppins(
                      fontSize: 11, color: AppColors.textSecondary)),
            ]),
          ]),
    );
  }

  Widget _miniStat(
      String label, String value, Color color, Color bgColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
            color: bgColor, borderRadius: BorderRadius.circular(14)),
        child: Column(children: [
          Text(value,
              style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: color)),
          const SizedBox(height: 2),
          Text(label,
              style: GoogleFonts.poppins(
                  fontSize: 11, color: color.withOpacity(0.8))),
        ]),
      ),
    );
  }
}
