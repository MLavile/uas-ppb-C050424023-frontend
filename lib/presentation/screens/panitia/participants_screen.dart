import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_utils.dart';
import '../../../data/models/registration_model.dart';
import '../../../data/providers/seminar_provider.dart';
import '../../widgets/common/status_badge.dart';

class ParticipantsScreen extends StatefulWidget {
  final int seminarId;
  final String title;
  const ParticipantsScreen(
      {super.key, required this.seminarId, required this.title});

  @override
  State<ParticipantsScreen> createState() => _ParticipantsScreenState();
}

class _ParticipantsScreenState extends State<ParticipantsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  final _statusList = ['', 'pending', 'approved', 'rejected'];

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 4, vsync: this);
    _tabs.addListener(() {
      if (_tabs.indexIsChanging) _load(_statusList[_tabs.index]);
    });
    _load('');
  }

  void _load(String status) {
    context
        .read<SeminarProvider>()
        .fetchSeminarParticipants(widget.seminarId, status: status);
  }

  Future<void> _approve(RegistrationModel reg) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Setujui Pendaftaran',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        content: Text('Setujui pendaftaran ${reg.user?.name ?? ''}?',
            style: GoogleFonts.poppins(fontSize: 13)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal')),
          ElevatedButton(
              style:
                  ElevatedButton.styleFrom(backgroundColor: AppColors.success),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Setujui')),
        ],
      ),
    );
    if (ok == true && mounted) {
      final res =
          await context.read<SeminarProvider>().approveRegistration(reg.id);
      if (!mounted) return;
      if (res['success'] == true) {
        AppUtils.showSuccess(context, 'Pendaftaran disetujui');
        _load(_statusList[_tabs.index]);
      } else {
        AppUtils.showError(context, res['message'] ?? 'Gagal menyetujui');
      }
    }
  }

  Future<void> _reject(RegistrationModel reg) async {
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
          const SizedBox(height: 14),
          TextField(
            controller: reasonCtrl,
            maxLines: 2,
            decoration: InputDecoration(
              hintText: 'Alasan penolakan (opsional)',
              hintStyle:
                  GoogleFonts.poppins(fontSize: 12, color: AppColors.textHint),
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
              style:
                  ElevatedButton.styleFrom(backgroundColor: AppColors.error),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Tolak')),
        ],
      ),
    );
    if (ok == true && mounted) {
      final res = await context
          .read<SeminarProvider>()
          .rejectRegistration(reg.id, reasonCtrl.text.trim());
      if (!mounted) return;
      if (res['success'] == true) {
        AppUtils.showSuccess(context, 'Pendaftaran ditolak');
        _load(_statusList[_tabs.index]);
      } else {
        AppUtils.showError(context, res['message'] ?? 'Gagal menolak');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Daftar Peserta'),
          Text(widget.title,
              style: GoogleFonts.poppins(fontSize: 11, color: Colors.white70),
              overflow: TextOverflow.ellipsis),
        ]),
        backgroundColor: AppColors.secondary,
        bottom: TabBar(
          controller: _tabs,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white54,
          indicatorColor: AppColors.accent,
          indicatorWeight: 3,
          labelStyle:
              GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600),
          tabs: const [
            Tab(text: 'Semua'),
            Tab(text: 'Pending'),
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
          final list = prov.seminarParticipants;
          if (list.isEmpty) {
            return Center(
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.people_outline,
                        size: 64, color: AppColors.textHint),
                    const SizedBox(height: 12),
                    Text('Belum ada peserta',
                        style: GoogleFonts.poppins(
                            color: AppColors.textSecondary, fontSize: 14)),
                  ]),
            );
          }
          return RefreshIndicator(
            onRefresh: () async => _load(_statusList[_tabs.index]),
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
              itemCount: list.length,
              itemBuilder: (_, i) =>
                  _ParticipantCard(reg: list[i], onApprove: () => _approve(list[i]), onReject: () => _reject(list[i])),
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }
}

class _ParticipantCard extends StatelessWidget {
  final RegistrationModel reg;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  const _ParticipantCard(
      {required this.reg, required this.onApprove, required this.onReject});

  @override
  Widget build(BuildContext context) {
    final u = reg.user;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, 3))
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: AppColors.secondary.withValues(alpha: 0.15),
              child: Text(
                u?.name.isNotEmpty == true ? u!.name[0].toUpperCase() : '?',
                style: GoogleFonts.poppins(
                    color: AppColors.secondary,
                    fontWeight: FontWeight.w700,
                    fontSize: 16),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(u?.name ?? '-',
                      style: GoogleFonts.poppins(
                          fontSize: 14, fontWeight: FontWeight.w700)),
                  Text('NIM: ${u?.nim ?? '-'}  •  ${u?.email ?? '-'}',
                      style: GoogleFonts.poppins(
                          fontSize: 11, color: AppColors.textSecondary),
                      overflow: TextOverflow.ellipsis),
                ])),
            StatusBadge(status: reg.status, small: true),
          ]),
          if (reg.notes != null && reg.notes!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(10)),
              child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.notes_rounded,
                        size: 14, color: AppColors.textSecondary),
                    const SizedBox(width: 6),
                    Expanded(
                        child: Text(reg.notes!,
                            style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: AppColors.textSecondary))),
                  ]),
            ),
          ],
          const SizedBox(height: 8),
          Text(
              'Mendaftar: ${AppUtils.formatDateTime(reg.createdAt)}',
              style: GoogleFonts.poppins(
                  fontSize: 10, color: AppColors.textHint)),
          if (reg.isPending) ...[
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: GestureDetector(
                  onTap: onApprove,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                        color: AppColors.successLight,
                        borderRadius: BorderRadius.circular(10)),
                    child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.check_circle_outline,
                              size: 16, color: AppColors.success),
                          const SizedBox(width: 6),
                          Text('Setujui',
                              style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  color: AppColors.success,
                                  fontWeight: FontWeight.w700)),
                        ]),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  onTap: onReject,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                        color: AppColors.errorLight,
                        borderRadius: BorderRadius.circular(10)),
                    child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.cancel_outlined,
                              size: 16, color: AppColors.error),
                          const SizedBox(width: 6),
                          Text('Tolak',
                              style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  color: AppColors.error,
                                  fontWeight: FontWeight.w700)),
                        ]),
                  ),
                ),
              ),
            ]),
          ],
        ]),
      ),
    );
  }
}
