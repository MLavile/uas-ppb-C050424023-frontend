import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';
import '../../../data/models/seminar_model.dart';
import '../../../data/providers/seminar_provider.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/status_badge.dart';

class SeminarDetailScreen extends StatefulWidget {
  final int seminarId;
  const SeminarDetailScreen({super.key, required this.seminarId});
  @override
  State<SeminarDetailScreen> createState() => _SeminarDetailScreenState();
}

class _SeminarDetailScreenState extends State<SeminarDetailScreen> {
  SeminarModel? _seminar;
  bool _loading = true;
  final _notesCtrl = TextEditingController();
  bool _registering = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final s = await context.read<SeminarProvider>().fetchSeminarDetail(widget.seminarId);
    if (mounted) setState(() { _seminar = s; _loading = false; });
  }

  Future<void> _register() async {
    if (_seminar == null) return;
    setState(() => _registering = true);
    final result = await context.read<SeminarProvider>()
        .registerSeminar(_seminar!.id, _notesCtrl.text.trim());
    if (!mounted) return;
    setState(() => _registering = false);
    if (result['success'] == true) {
      AppUtils.showSuccess(context, result['message'] ?? 'Berhasil mendaftar!');
      _load(); // refresh detail
    } else {
      AppUtils.showError(context, result['message'] ?? 'Gagal mendaftar');
    }
  }

  void _showRegisterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
            24, 24, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(width: 40, height: 4,
                  decoration: BoxDecoration(
                      color: AppColors.divider,
                      borderRadius: BorderRadius.circular(2))),
            ),
            const SizedBox(height: 20),
            Text('Daftar Seminar',
                style: GoogleFonts.poppins(
                    fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(_seminar?.title ?? '',
                style: GoogleFonts.poppins(
                    fontSize: 13, color: AppColors.textSecondary)),
            const SizedBox(height: 20),
            Text('Catatan / Motivasi (opsional)',
                style: GoogleFonts.poppins(
                    fontSize: 13, fontWeight: FontWeight.w500)),
            const SizedBox(height: 8),
            TextFormField(
              controller: _notesCtrl,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Tuliskan alasan atau motivasi Anda mengikuti seminar ini...',
                hintStyle: GoogleFonts.poppins(
                    fontSize: 13, color: AppColors.textHint),
                filled: true,
                fillColor: AppColors.background,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 20),
            AppButton(
              text: 'Kirim Pendaftaran',
              width: double.infinity,
              isLoading: _registering,
              icon: Icons.send_rounded,
              onPressed: () {
                Navigator.pop(ctx);
                _register();
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_seminar == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Seminar')),
        body: const Center(child: Text('Seminar tidak ditemukan')),
      );
    }

    final s = _seminar!;
    final catColor = AppUtils.categoryColor(s.category);
    final fillPct = s.quota > 0 ? (s.registeredCount / s.quota).clamp(0.0, 1.0) : 0.0;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: catColor,
            leading: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.arrow_back_ios_new,
                    color: Colors.white, size: 18),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: s.posterUrl != null
                  ? CachedNetworkImage(
                      imageUrl: s.posterUrl!,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        color: catColor.withOpacity(0.5),
                        child: const Center(child: CircularProgressIndicator(color: Colors.white)),
                      ),
                      errorWidget: (context, url, error) => _posterPlaceholder(s, catColor),
                    )
                  : _posterPlaceholder(s, catColor),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status + Category
                  Row(children: [
                    StatusBadge(status: s.status),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        color: catColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20)),
                      child: Row(children: [
                        Icon(AppUtils.categoryIcon(s.category),
                            size: 13, color: catColor),
                        const SizedBox(width: 4),
                        Text(s.category,
                            style: GoogleFonts.poppins(
                                fontSize: 12, color: catColor,
                                fontWeight: FontWeight.w600)),
                      ]),
                    ),
                  ]),
                  const SizedBox(height: 14),

                  // Title
                  Text(s.title,
                      style: GoogleFonts.poppins(
                          fontSize: 20, fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary)),
                  const SizedBox(height: 20),

                  // Info cards
                  _infoGrid(s),
                  const SizedBox(height: 20),

                  // Quota bar
                  _quotaSection(s, fillPct),
                  const SizedBox(height: 24),

                  // Deskripsi
                  Text('Tentang Seminar',
                      style: GoogleFonts.poppins(
                          fontSize: 16, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  Text(s.description,
                      style: GoogleFonts.poppins(
                          fontSize: 14, color: AppColors.textSecondary,
                          height: 1.7)),

                  // Jika sudah daftar
                  if (s.isRegistered == true) ...[
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: s.registrationStatus == 'approved'
                            ? AppColors.successLight
                            : s.registrationStatus == 'rejected'
                                ? AppColors.errorLight
                                : AppColors.warningLight,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: s.registrationStatus == 'approved'
                              ? AppColors.success
                              : s.registrationStatus == 'rejected'
                                  ? AppColors.error
                                  : AppColors.warning,
                          width: 1),
                      ),
                      child: Row(children: [
                        Icon(
                          s.registrationStatus == 'approved'
                              ? Icons.check_circle_rounded
                              : s.registrationStatus == 'rejected'
                                  ? Icons.cancel_rounded
                                  : Icons.schedule_rounded,
                          color: s.registrationStatus == 'approved'
                              ? AppColors.success
                              : s.registrationStatus == 'rejected'
                                  ? AppColors.error
                                  : AppColors.warning,
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Status Pendaftaran',
                                  style: GoogleFonts.poppins(
                                      fontSize: 12, fontWeight: FontWeight.w600,
                                      color: AppColors.textSecondary)),
                              Text((s.registrationStatus ?? '').statusLabel,
                                  style: GoogleFonts.poppins(
                                      fontSize: 14, fontWeight: FontWeight.w700)),
                            ],
                          ),
                        ),
                      ]),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),

      // ── Bottom action bar ──────────────────────────────────────────────
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08),
              blurRadius: 16, offset: const Offset(0, -4))],
        ),
        child: _buildActionButton(s),
      ),
    );
  }

  Widget _buildActionButton(SeminarModel s) {
    if (s.isRegistered == true) {
      return AppButton(
        text: 'Sudah Terdaftar',
        width: double.infinity,
        isOutlined: true,
        onPressed: null,
        icon: Icons.check_rounded,
      );
    }
    if (s.isFull) {
      return AppButton(
        text: 'Kuota Penuh',
        width: double.infinity,
        color: AppColors.textSecondary,
        onPressed: null,
      );
    }
    if (s.status != 'open') {
      return AppButton(
        text: 'Pendaftaran Ditutup',
        width: double.infinity,
        color: AppColors.textSecondary,
        onPressed: null,
      );
    }
    return AppButton(
      text: 'Daftar Sekarang',
      width: double.infinity,
      isLoading: _registering,
      icon: Icons.how_to_reg_rounded,
      onPressed: _showRegisterSheet,
    );
  }

  Widget _infoGrid(SeminarModel s) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          _infoRow(Icons.person_rounded, 'Pemateri', s.speaker),
          const Divider(height: 16),
          _infoRow(Icons.location_on_rounded, 'Lokasi', s.location),
          const Divider(height: 16),
          _infoRow(Icons.calendar_today_rounded, 'Tanggal',
              AppUtils.formatDate(s.date)),
          const Divider(height: 16),
          _infoRow(Icons.access_time_rounded, 'Waktu',
              AppUtils.formatTimeRange(s.startTime, s.endTime)),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(children: [
      Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.primary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, size: 18, color: AppColors.primary),
      ),
      const SizedBox(width: 12),
      Expanded(child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: GoogleFonts.poppins(
              fontSize: 11, color: AppColors.textSecondary)),
          Text(value, style: GoogleFonts.poppins(
              fontSize: 13, fontWeight: FontWeight.w600,
              color: AppColors.textPrimary)),
        ],
      )),
    ]);
  }

  Widget _quotaSection(SeminarModel s, double fillPct) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary.withOpacity(0.05),
              AppColors.primaryLight.withOpacity(0.08)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withOpacity(0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('Kuota Peserta',
                style: GoogleFonts.poppins(
                    fontSize: 13, fontWeight: FontWeight.w600)),
            Text('${s.registeredCount}/${s.quota} peserta',
                style: GoogleFonts.poppins(
                    fontSize: 13, fontWeight: FontWeight.w700,
                    color: s.isFull ? AppColors.error : AppColors.primary)),
          ]),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: fillPct,
              minHeight: 8,
              backgroundColor: AppColors.divider,
              valueColor: AlwaysStoppedAnimation<Color>(
                fillPct >= 0.9 ? AppColors.error
                    : fillPct >= 0.7 ? AppColors.warning : AppColors.success),
            ),
          ),
          const SizedBox(height: 8),
          Text('Sisa: ${s.availableQuota} kursi tersedia',
              style: GoogleFonts.poppins(
                  fontSize: 12, color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _posterPlaceholder(SeminarModel s, Color catColor) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [catColor, catColor.withOpacity(0.7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(AppUtils.categoryIcon(s.category),
              size: 56, color: Colors.white.withOpacity(0.8)),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(s.title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                    color: Colors.white, fontSize: 16,
                    fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() { _notesCtrl.dispose(); super.dispose(); }
}
